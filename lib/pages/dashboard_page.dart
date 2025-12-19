import 'dart:ui';
import 'package:flutter/material.dart';
import 'user_management_page.dart';
import 'send_message_page.dart';
import '../services/api_service.dart';

class AdminDashboardPage extends StatefulWidget {
  final String token; // token login admin harus diterima

  const AdminDashboardPage({Key? key, required this.token}) : super(key: key);

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedIndex = 0;

  // Palette mirip client
  final Color deepGreen = const Color(0xFF1B4332);
  final Color forestGreen = const Color(0xFF2D6A4F);
  final Color leafGreen = const Color(0xFF52B788);
  final Color sunlightOrange = const Color(0xFFF48C06);
  final Color bgGradientStart = const Color(0xFFF8FDF9);
  final Color bgGradientEnd = const Color(0xFFE8F4EA);

  // Statistik user
  int totalUsers = 0;
  int activeUsers = 0;
  int inactiveUsers = 0;
  int newUsersLast7Days = 0;
  int newMessages = 5; // dummy dulu

  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadAdminStats();
  }

  Future<void> _loadAdminStats() async {
    setState(() => _loadingStats = true);
    final stats = await ApiService.getAdminStats(widget.token);

    if (stats.containsKey("error")) {
      // error fetching API
      print(stats["error"]);
    } else {
      setState(() {
        totalUsers = stats["total_users"] ?? 0;
        activeUsers = stats["active_users"] ?? 0;
        inactiveUsers = stats["inactive_users"] ?? 0;
        newUsersLast7Days = stats["new_users_last_7_days"] ?? 0;
      });
    }
    setState(() => _loadingStats = false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomePage(),
      UserManagementPage(),
      SendMessagePage(),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgGradientStart, bgGradientEnd],
          ),
        ),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ===== NAVBAR =====
  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        height: 76,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(38),
          boxShadow: [
            BoxShadow(
              color: deepGreen.withOpacity(0.12),
              blurRadius: 40,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(38),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                border: Border.all(
                  color: Colors.white.withOpacity(0.35),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  _navItem(Icons.home_rounded, 0),
                  _navItem(Icons.group_rounded, 1),
                  _navItem(Icons.message_rounded, 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, int index) {
    final selected = index == _selectedIndex;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selectedIndex = index),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(horizontal: selected ? 22 : 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: selected
                  ? LinearGradient(
                      colors: [leafGreen.withOpacity(0.95), forestGreen.withOpacity(0.95)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: selected ? null : Colors.white.withOpacity(0.9),
              boxShadow: selected
                  ? [BoxShadow(color: leafGreen.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 8))]
                  : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Icon(
              icon,
              size: selected ? 28 : 24,
              color: selected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  // ===== HOME PAGE =====
  Widget _buildHomePage() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // HEADER
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [deepGreen, forestGreen],
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
              boxShadow: [
                BoxShadow(
                  color: deepGreen.withOpacity(0.4),
                  blurRadius: 40,
                  spreadRadius: 2,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              "assets/images/logo-putih.png",
                              width: 40,
                              height: 40,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Admin Dashboard",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                              ),
                            ),
                            Text(
                              "Hydro Management System",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Stack(
                        children: [
                          const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                          if (newMessages > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(color: sunlightOrange, shape: BoxShape.circle),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // STATUS CARDS
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _loadingStats
                ? Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(child: CircularProgressIndicator(color: leafGreen)),
                  )
                : Column(
                    children: [
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _animatedInfoCard(
                              icon: Icons.check_circle_rounded,
                              title: "User Aktif",
                              value: "$activeUsers",
                              colorStart: leafGreen.withOpacity(0.9),
                              colorEnd: leafGreen.withOpacity(0.4),
                              onTap: () => setState(() => _selectedIndex = 1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _animatedInfoCard(
                              icon: Icons.cancel_rounded,
                              title: "User Nonaktif",
                              value: "$inactiveUsers",
                              colorStart: Colors.redAccent.withOpacity(0.9),
                              colorEnd: Colors.redAccent.withOpacity(0.4),
                              onTap: () => setState(() => _selectedIndex = 1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _animatedInfoCard(
                              icon: Icons.person_add,
                              title: "User Baru (7 hari)",
                              value: "$newUsersLast7Days",
                              colorStart: sunlightOrange.withOpacity(0.9),
                              colorEnd: sunlightOrange.withOpacity(0.4),
                              onTap: () => setState(() => _selectedIndex = 1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _animatedInfoCard(
                              icon: Icons.group,
                              title: "Total User",
                              value: "$totalUsers",
                              colorStart: forestGreen.withOpacity(0.9),
                              colorEnd: forestGreen.withOpacity(0.4),
                              onTap: () => setState(() => _selectedIndex = 1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _animatedInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color colorStart,
    required Color colorEnd,
    required VoidCallback onTap,
    bool showIndicator = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: 140,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colorStart, colorEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 36),
                  ),
                  if (showIndicator)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: Colors.yellow,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2)),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white70),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
