// GoTrip - lib/ui/screens/main/main_screen.dart
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/support_chat_model.dart';
import '../../../data/models/user_model.dart';
import '../../../services/app_service.dart';
import '../admin/admin_chat_list_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../assistant/assistant_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../my_trip/my_trip_screen.dart';
import '../organizer/organizer_dashboard_screen.dart';
import '../profile/admin_panel_screen.dart';
import '../profile/organizer_panel_screen.dart';
import '../profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  final UserModel? userOverride;

  const MainScreen({super.key, this.userOverride});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  UserModel? get _activeUser => widget.userOverride ?? AppService().currentUser;

  @override
  Widget build(BuildContext context) {
    final user = _activeUser;
    final role = (user?.role ?? AppConstants.roleUser).toUpperCase();

    final List<Widget> screens;
    final List<BottomNavigationBarItem> navItems;
    final bool showAiFab;

    if (role == AppConstants.roleOrganizer) {
      final organizerId = user?.organizerId ?? '';
      final organizerName = user?.name ?? 'Organizer';
      screens = [
        OrganizerDashboardScreen(
          organizerId: organizerId,
          organizerName: organizerName,
        ),
        OrganizerPanelScreen(
          organizerId: organizerId,
          organizerName: organizerName,
        ),
        const ProfileScreen(),
      ];
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard_rounded),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.qr_code_scanner_outlined),
          activeIcon: Icon(Icons.qr_code_scanner_rounded),
          label: 'Peserta & Tiket',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
      showAiFab = false;
    } else if (role == AppConstants.roleAdmin) {
      screens = const [
        AdminDashboardScreen(),
        AdminPanelScreen(),
        AdminChatListScreen(),
        ProfileScreen(),
      ];
      navItems = [
        const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings_outlined),
          activeIcon: Icon(Icons.admin_panel_settings_rounded),
          label: 'Dashboard',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long_rounded),
          label: 'Transaksi',
        ),
        BottomNavigationBarItem(
          icon: _AdminChatBadgeIcon(active: false),
          activeIcon: _AdminChatBadgeIcon(active: true),
          label: 'Chat',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
      showAiFab = false;
    } else {
      screens = const [
        HomeScreen(),
        ExploreScreen(),
        MyTripScreen(),
        ProfileScreen(),
      ];
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.explore_outlined),
          activeIcon: Icon(Icons.explore_rounded),
          label: 'Explore',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.luggage_outlined),
          activeIcon: Icon(Icons.luggage_rounded),
          label: 'My Trip',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
      showAiFab = _currentIndex == 0;
    }

    final safeIndex = _currentIndex >= screens.length ? 0 : _currentIndex;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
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
        child: BottomNavigationBar(
          currentIndex: safeIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: navItems,
        ),
      ),
      floatingActionButton: showAiFab
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssistantScreen()),
                );
              },
              icon: const Text('🤖', style: TextStyle(fontSize: 20)),
              label: const Text('GoTrip AI'),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }
}

class _AdminChatBadgeIcon extends StatelessWidget {
  final bool active;

  const _AdminChatBadgeIcon({required this.active});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SupportChatThread>>(
      stream: AppService().watchAllSupportThreads(),
      builder: (context, snapshot) {
        final unreadTotal = (snapshot.data ?? []).fold<int>(
          0,
          (sum, t) => sum + t.unreadByAdmin,
        );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              active ? Icons.chat_bubble_rounded : Icons.chat_bubble_outline,
            ),
            if (unreadTotal > 0)
              Positioned(
                right: -6,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                  decoration: BoxDecoration(
                    color: AppColors.accentRed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    unreadTotal > 99 ? '99+' : '$unreadTotal',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
