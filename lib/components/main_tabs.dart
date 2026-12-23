import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:soche_fam/screens/favorites_screen.dart';
import 'package:soche_fam/screens/home_screen.dart';
import 'package:soche_fam/screens/info_screen.dart';
import 'package:soche_fam/theme/app_theme.dart';

class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  final List<Widget> _screens = const [
    HomeScreen(),
    FavoritesScreen(),
    InfoScreen(),
  ];

  void _onTap(int index) {
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final activeColor = isDark ? AppTheme.mint : AppTheme.mossDark;
    final indicatorColor = isDark ? AppTheme.sun : AppTheme.moss;
    final unselectedColor =
        Theme.of(context).textTheme.bodySmall?.color ??
        (isDark ? Colors.white60 : AppTheme.ink.withValues(alpha: 0.55));

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (index) {
          setState(() => _selectedIndex = index);
        },
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: scaffoldBg,
          border: Border(
            top: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : AppTheme.ink.withValues(alpha: 0.06),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: scaffoldBg,
          elevation: 0,
          currentIndex: _selectedIndex,
          onTap: _onTap,
          selectedItemColor: activeColor,
          unselectedItemColor: unselectedColor,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          items: [
            _buildNavItem(
              index: 0,
              label: 'Songs',
              activeIcon: CupertinoIcons.music_house_fill,
              inactiveIcon: CupertinoIcons.music_house,
              indicatorColor: indicatorColor,
            ),
            _buildNavItem(
              index: 1,
              label: 'Favorites',
              activeIcon: CupertinoIcons.heart_fill,
              inactiveIcon: CupertinoIcons.heart,
              indicatorColor: indicatorColor,
            ),
            _buildNavItem(
              index: 2,
              label: 'About',
              activeIcon: CupertinoIcons.info_circle_fill,
              inactiveIcon: CupertinoIcons.info_circle,
              indicatorColor: indicatorColor,
            ),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required int index,
    required String label,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required Color indicatorColor,
  }) {
    final isSelected = _selectedIndex == index;
    return BottomNavigationBarItem(
      label: label,
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: isSelected ? 36 : 0,
            margin: const EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
              color: isSelected ? indicatorColor : Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            ),
          ),
          Icon(isSelected ? activeIcon : inactiveIcon),
        ],
      ),
    );
  }
}
