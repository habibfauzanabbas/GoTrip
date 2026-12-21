// GoTrip - lib/ui/screens/chat/support_chat_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/support_chat_model.dart';
import '../../../services/app_service.dart';

/// Ruang chat langsung Traveler <-> Admin melalui Firestore
/// (`chats/{travelerUid}/messages`), terpisah dari chatbot Gemini.
class SupportChatScreen extends StatefulWidget {
  final String travelerUid;
  final String travelerName;
  final String? travelerEmail;
  final String? initialBookingId;
  final Stream<List<SupportChatMessage>>? messagesStream;
  final Future<void> Function(String text)? onSendOverride;

  const SupportChatScreen({
    super.key,
    required this.travelerUid,
    required this.travelerName,
    this.travelerEmail,
    this.initialBookingId,
    this.messagesStream,
    this.onSendOverride,
  });

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  final _appService = AppService();
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;
  late String? _activeBookingRef;

  bool get _isAdminViewer =>
      (_appService.currentUser?.role ?? AppConstants.roleUser).toUpperCase() ==
      AppConstants.roleAdmin;

  @override
  void initState() {
    super.initState();
    _activeBookingRef = widget.initialBookingId;
    if (widget.messagesStream == null) {
      _markReadSilently();
    }
  }

  Future<void> _markReadSilently() async {
    try {
      await _appService.markSupportThreadRead(
        travelerUid: widget.travelerUid,
        byAdmin: _isAdminViewer,
      );
    } catch (_) {
      // Abaikan jika thread belum ada atau sedang offline
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_isSending) return;
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true);
    try {
      if (widget.onSendOverride != null) {
        await widget.onSendOverride!(text);
      } else {
        await _appService.sendSupportMessage(
          travelerUid: widget.travelerUid,
          travelerName: widget.travelerName,
          travelerEmail: widget.travelerEmail,
          text: text,
          bookingId: _activeBookingRef,
        );
      }
      _textController.clear();
      if (_activeBookingRef != null && mounted) {
        setState(() => _activeBookingRef = null);
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = widget.messagesStream ??
        _appService.watchSupportMessages(widget.travelerUid);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isAdminViewer ? widget.travelerName : 'Chat Admin GoTrip',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _isAdminViewer
                  ? 'Percakapan langsung dengan Traveler'
                  : 'Layanan pelanggan langsung (non-AI)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_activeBookingRef != null && _activeBookingRef!.isNotEmpty)
            Container(
              width: double.infinity,
              color: AppColors.primary.withValues(alpha: 0.08),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.confirmation_number_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Terkait booking $_activeBookingRef',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => setState(() => _activeBookingRef = null),
                  ),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<List<SupportChatMessage>>(
              stream: stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat pesan chat: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }

                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.support_agent_rounded,
                            size: 56,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _isAdminViewer
                                ? 'Belum ada pesan dengan traveler ini.'
                                : 'Mulai obrolan dengan Admin GoTrip',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Kirim pesan mengenai pembayaran, jadwal open trip, atau E-Ticket Anda.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  itemCount: messages.length,
                  itemBuilder: (context, idx) => _buildBubble(messages[idx]),
                );
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildBubble(SupportChatMessage msg) {
    final isMine = _isAdminViewer ? msg.isAdmin : !msg.isAdmin;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMine ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMine ? 16 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 16),
          ),
          border: isMine ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  msg.isAdmin
                      ? 'Admin GoTrip'
                      : (msg.senderName.isNotEmpty ? msg.senderName : 'Traveler'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isMine
                        ? Colors.white.withValues(alpha: 0.85)
                        : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  DateFormatter.time(msg.createdAt),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: isMine
                        ? Colors.white.withValues(alpha: 0.7)
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
            if (msg.bookingId != null && msg.bookingId!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isMine
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Booking: ${msg.bookingId}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isMine ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              msg.text,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                height: 1.4,
                color: isMine ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tulis pesan...',
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary,
              child: IconButton(
                onPressed: _isSending ? null : _send,
                icon: _isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
