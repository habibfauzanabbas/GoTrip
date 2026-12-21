// GoTrip - lib/ui/screens/assistant/assistant_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/chat_models.dart';
import '../../../data/models/open_trip_model.dart';
import '../../../data/models/destination_model.dart';
import '../../../services/app_service.dart';
import '../../../services/ai_service.dart';
import '../trip_detail/trip_detail_screen.dart';
import '../destination/destination_detail_screen.dart';
import '../vr_panorama/vr_panorama_screen.dart';
import '../checkout/checkout_screen.dart';

class AssistantScreen extends StatefulWidget {
  final AIService? aiServiceOverride;

  const AssistantScreen({super.key, this.aiServiceOverride});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _appService = AppService();
  late final AIService _aiService;
  final _messages = <ChatMessage>[];
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isTyping = false;
  final String _sessionId = 'session_demo';

  final List<String> _quickSuggestions = [
    '🏔️ Info Open Trip Gunung',
    '🏖️ Harga Trip Pahawang',
    '📅 Jadwal & Kuota Terdekat',
    '🎒 Tips Packing Mendaki',
    '🌤️ Waktu Terbaik Wisata Lampung',
    '❓ Bagaimana cara booking?',
  ];

  @override
  void initState() {
    super.initState();
    _aiService = widget.aiServiceOverride ?? AIService(_appService);

    // Initial Welcome Message
    _messages.add(
      ChatMessage(
        messageId: 'welcome_1',
        sessionId: _sessionId,
        sender: 'assistant',
        message:
            'Halo! 👋 Saya **Asisten GoTrip** 🤖\n\n'
            'Saya siap menjawab pertanyaan umum apa saja (tips perjalanan, pengetahuan umum, dll.) '
            'serta membantu info **Open Trip GoTrip** (harga, jadwal, kuota, dan cara booking) sesuai data terbaru.\n\n'
            'Ada yang bisa saya bantu hari ini?',
        createdAt: DateTime.now(),
        metadata: {
          'actions': [
            'Daftar Open Trip GoTrip',
            'Trip Gunung di Lampung',
            'Trip Pantai di Lampung',
            'Cara Booking & Bayar',
          ],
        },
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String text) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty || _isTyping) return;

    _textController.clear();
    final historySnapshot = List<ChatMessage>.from(_messages);

    final userMsg = ChatMessage(
      messageId: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      sessionId: _sessionId,
      sender: 'user',
      message: cleanText,
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final aiResponse = await _aiService.processMessage(
        cleanText,
        _sessionId,
        history: historySnapshot,
      );
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(aiResponse);
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        final friendlyMsg = e.toString().replaceFirst('Exception: ', '');
        setState(() {
          _isTyping = false;
          _messages.add(
            ChatMessage(
              messageId: 'err_${DateTime.now().millisecondsSinceEpoch}',
              sessionId: _sessionId,
              sender: 'assistant',
              message: friendlyMsg,
              createdAt: DateTime.now(),
              metadata: const {'isError': true},
            ),
          );
        });
        _scrollToBottom();
      }
    }
  }

  void _handleActionTap(String action, Map<String, dynamic>? metadata) {
    if (action.contains('Checkout') || action.contains('Lanjut ke Checkout')) {
      if (metadata != null && metadata['bookingData'] != null) {
        final bData = metadata['bookingData'] as Map<String, dynamic>;
        final tripId = bData['tripId'] as String;
        final trip = _appService.getOpenTripById(tripId);
        final participants = (bData['participants'] as int?) ?? 1;
        if (trip != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutScreen(
                trip: trip,
                participantCount: participants,
                participantNames: List.generate(participants, (i) => 'Peserta ${i + 1}'),
                contactPhone: _appService.currentUser?.phone ?? '08123456789',
                contactEmail: _appService.currentUser?.email ?? 'demo@gotrip.com',
              ),
            ),
          );
          return;
        }
      }
    }

    if (action.contains('Buka VR') || action.contains('VR 360°')) {
      if (metadata != null && metadata['vrDestination'] != null) {
        final destJson = metadata['vrDestination'] as Map<String, dynamic>;
        final dest = DestinationModel.fromJson(destJson);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VRPanoramaScreen(destination: dest),
          ),
        );
        return;
      }
    }

    if (action.contains('Lihat Detail')) {
      if (metadata != null && metadata['tripCard'] != null) {
        final tripJson = metadata['tripCard'] as Map<String, dynamic>;
        final trip = OpenTripModel.fromJson(tripJson);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TripDetailScreen(tripId: trip.id),
          ),
        );
        return;
      }
    }

    _sendMessage(action);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Text('🤖', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Asisten GoTrip',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.accentGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Online • Gemini AI Assistant',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppColors.accentGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset Percakapan',
            onPressed: () {
              _aiService.clearContext();
              setState(() {
                _messages.clear();
                _messages.add(
                  ChatMessage(
                    messageId: 'welcome_reset',
                    sessionId: _sessionId,
                    sender: 'assistant',
                    message:
                        'Percakapan telah direset. Silakan ajukan pertanyaan soal Open Trip GoTrip atau pertanyaan umum apa saja! ✈️',
                    createdAt: DateTime.now(),
                    metadata: {
                      'actions': [
                        'Daftar Open Trip GoTrip',
                        'Trip Gunung di Lampung',
                        'Trip Pantai di Lampung',
                        'Cara Booking & Bayar',
                      ],
                    },
                  ),
                );
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick suggestions horizontal chip bar
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(vertical: 6),
            color: AppColors.white,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _quickSuggestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final text = _quickSuggestions[index];
                return ActionChip(
                  label: Text(
                    text,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  backgroundColor: AppColors.primary.withValues(alpha: 0.06),
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onPressed: () => _sendMessage(text),
                );
              },
            ),
          ),

          const Divider(height: 1),

          // Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg.sender == 'user';
                return _buildChatBubble(msg, isUser);
              },
            ),
          ),

          // Typing / Loading Indicator
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Asisten GoTrip sedang memproses jawaban...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Bottom Input Bar
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              MediaQuery.of(context).padding.bottom + 8,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    enabled: !_isTyping,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: 'Tanya soal Open Trip atau pertanyaan umum...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppColors.textTertiary,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: _isTyping ? AppColors.textTertiary : AppColors.primary,
                  radius: 22,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    onPressed: _isTyping ? null : () => _sendMessage(_textController.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage msg, bool isUser) {
    final metadata = msg.metadata;
    final isError = metadata?['isError'] == true;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * (isUser ? 0.8 : 0.88),
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Bubble box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.primary
                    : (isError ? AppColors.error.withValues(alpha: 0.08) : AppColors.white),
                border: isError
                    ? Border.all(color: AppColors.error.withValues(alpha: 0.4))
                    : null,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isError) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 15, color: AppColors.error),
                        const SizedBox(width: 6),
                        Text(
                          'Gagal Memproses Pesan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (!isUser && !isError)
                    MarkdownBody(
                      data: msg.message,
                      selectable: false,
                      onTapLink: (text, href, title) {
                        if (href != null && href.startsWith('https://')) {
                          launchUrl(
                            Uri.parse(href),
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      styleSheet: MarkdownStyleSheet(
                        p: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.textPrimary,
                        ),
                        strong: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        em: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textPrimary,
                        ),
                        listBullet: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                        h1: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        h2: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        h3: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        code: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.primaryDark,
                          backgroundColor: AppColors.background,
                        ),
                        blockquoteDecoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: const Border(
                            left: BorderSide(
                              color: AppColors.primary,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      msg.message,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        height: 1.5,
                        color: isUser
                            ? Colors.white
                            : (isError
                                ? AppColors.error
                                : AppColors.textPrimary),
                      ),
                    ),
                ],
              ),
            ),

            // Extra Metadata Content for Assistant Messages
            if (!isUser && metadata != null) ...[
              // 1. Single VR Card
              if (metadata['vrDestination'] != null) ...[
                const SizedBox(height: 8),
                _buildVRDestinationCard(metadata['vrDestination'] as Map<String, dynamic>),
              ],

              // 2. Single Trip Card
              if (metadata['tripCard'] != null) ...[
                const SizedBox(height: 8),
                _buildSingleTripCard(metadata['tripCard'] as Map<String, dynamic>, metadata),
              ],

              // 3. Multiple Trip Cards (Horizontal Scroll)
              if (metadata['tripCards'] != null) ...[
                const SizedBox(height: 8),
                _buildTripCardsCarousel(metadata['tripCards'] as List),
              ],

              // 4. Destinations List
              if (metadata['destinations'] != null) ...[
                const SizedBox(height: 8),
                _buildDestinationsList(metadata['destinations'] as List),
              ],

              // 5. Action Suggestion Chips
              if (metadata['actions'] != null && (metadata['actions'] as List).isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: (metadata['actions'] as List).map((action) {
                    final isBooking = action.toString().contains('Checkout') ||
                        action.toString().contains('Booking');
                    final isVR = action.toString().contains('VR');

                    return ActionChip(
                      label: Text(
                        action.toString(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isBooking
                              ? Colors.white
                              : (isVR ? AppColors.secondary : AppColors.primary),
                        ),
                      ),
                      backgroundColor: isBooking
                          ? AppColors.primary
                          : (isVR
                              ? AppColors.secondary.withValues(alpha: 0.15)
                              : AppColors.white),
                      side: BorderSide(
                        color: isBooking
                            ? AppColors.primary
                            : (isVR ? AppColors.secondary : AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      onPressed: () => _handleActionTap(action.toString(), metadata),
                    );
                  }).toList(),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSingleTripCard(Map<String, dynamic> json, Map<String, dynamic> parentMeta) {
    final trip = OpenTripModel.fromJson(json);
    final isBookingReady = parentMeta['bookingData'] != null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image header
          Stack(
            children: [
              CachedNetworkImage(
                imageUrl: trip.imageUrl,
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  height: 110,
                  color: AppColors.primary.withValues(alpha: 0.1),
                  child: const Center(child: Icon(Icons.terrain_rounded, size: 36)),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: AppColors.amber, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '${trip.rating}',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.destinationName,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.people_outline, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Tersedia ${trip.availableSlots} slot',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const Spacer(),
                    Text(
                      CurrencyFormatter.formatPerPerson(trip.price),
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          side: const BorderSide(color: AppColors.primary),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TripDetailScreen(tripId: trip.id),
                            ),
                          );
                        },
                        child: const Text('Detail Trip', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          final count = isBookingReady
                              ? (parentMeta['bookingData']['participants'] as int? ?? 1)
                              : 1;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CheckoutScreen(
                                trip: trip,
                                participantCount: count,
                                participantNames: List.generate(count, (i) => 'Peserta ${i + 1}'),
                                contactPhone: _appService.currentUser?.phone ?? '08123456789',
                                contactEmail: _appService.currentUser?.email ?? 'demo@gotrip.com',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          isBookingReady ? 'Checkout 🚀' : 'Booking',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripCardsCarousel(List tripList) {
    return SizedBox(
      height: 215,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tripList.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, idx) {
          final trip = OpenTripModel.fromJson(tripList[idx] as Map<String, dynamic>);
          return Container(
            width: 175,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CachedNetworkImage(
                  imageUrl: trip.imageUrl,
                  height: 85,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    height: 85,
                    color: const Color(0xFFF1F5F9),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.landscape_rounded,
                      size: 28,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.destinationName,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        CurrencyFormatter.formatPerPerson(trip.price),
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sisa ${trip.availableSlots} slot',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        height: 28,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TripDetailScreen(tripId: trip.id),
                              ),
                            );
                          },
                          child: const Text('Lihat Trip', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVRDestinationCard(Map<String, dynamic> json) {
    final dest = DestinationModel.fromJson(json);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondary.withValues(alpha: 0.15),
            AppColors.primary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(Icons.vrpano_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'GOOGLE MAPS & STREET VIEW',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  dest.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Jelajahi keindahan panorama 360°',
                  style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VRPanoramaScreen(destination: dest),
                ),
              );
            },
            child: const Text('Buka VR 🥽', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationsList(List destList) {
    return Column(
      children: destList.map((dJson) {
        final dest = DestinationModel.fromJson(dJson as Map<String, dynamic>);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: dest.imageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 50,
                    height: 50,
                    color: const Color(0xFFF1F5F9),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.landscape_rounded,
                      size: 22,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dest.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '⭐ ${dest.rating} • ${dest.location}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (dest.hasVR)
                IconButton(
                  icon: const Icon(Icons.vrpano_rounded, color: AppColors.secondary, size: 22),
                  tooltip: 'Buka VR 360°',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VRPanoramaScreen(destination: dest),
                      ),
                    );
                  },
                ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.primary),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DestinationDetailScreen(destination: dest),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
