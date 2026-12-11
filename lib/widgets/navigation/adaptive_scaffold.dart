import 'package:flutter/material.dart';
import 'package:frontend/app.dart';
import 'package:frontend/widgets/common/glass_container.dart';
import 'package:frontend/widgets/common/responsive_layout.dart';

class AdaptiveScaffold extends StatelessWidget {
  final int currentIndex;
  final Widget body;
  final String title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final bool showAppBar;

  const AdaptiveScaffold({
    super.key,
    required this.currentIndex,
    required this.body,
    this.title = '',
    this.actions,
    this.floatingActionButton,
    this.drawer,
    this.scaffoldKey,
    this.showAppBar = false,
  });

  void _onNavigationSelected(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.search);
        break;
      case 2:
        CreateMenuSheet.show(context);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.upload);
        break;
      case 4:
        Navigator.pushReplacementNamed(context, AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopOrTablet = ResponsiveLayout.isMobileOrTablet(context) == false ||
        MediaQuery.sizeOf(context).width >= 600;

    if (!isDesktopOrTablet) {
      // Mobile Layout (< 600px)
      return Scaffold(
        key: scaffoldKey,
        drawer: drawer,
        appBar: showAppBar
            ? AppBar(
                title: Text(title),
                actions: actions,
              )
            : null,
        body: body,
        floatingActionButton: floatingActionButton,
        bottomSheet: const MiniPlayer(),
        bottomNavigationBar: BottomNav(
          currentIndex: currentIndex,
          onTap: (index) => _onNavigationSelected(context, index),
        ),
      );
    }

    // Tablet & Desktop Layout (>= 600px)
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authController = Provider.of<AuthController>(context);
    final themeController = Provider.of<ThemeController>(context);

    return Scaffold(
      key: scaffoldKey,
      drawer: drawer,
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Row(
        children: [
          // Left Sidebar / Navigation Rail with Liquid Glass
          GlassContainer(
            width: 240,
            opacity: isDark ? 0.2 : 0.6,
            borderRadius: BorderRadius.zero,
            border: Border(
              right: BorderSide(
                color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Logo / Header
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: const MusicCoreLogo(
                      iconSize: 44,
                      fontSize: 22,
                      mainAxisAlignment: MainAxisAlignment.start,
                    ),
                  ),

                  const Divider(height: 1, indent: 16, endIndent: 16),
                  const SizedBox(height: 16),

                  // Navigation Items
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        _buildSidebarItem(
                          context,
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home,
                          label: context.tr('home', fallback: "Home"),
                          isSelected: currentIndex == 0,
                          onTap: () => _onNavigationSelected(context, 0),
                        ),
                        _buildSidebarItem(
                          context,
                          icon: Icons.search,
                          activeIcon: Icons.search,
                          label: context.tr('search', fallback: "Search"),
                          isSelected: currentIndex == 1,
                          onTap: () => _onNavigationSelected(context, 1),
                        ),
                        _buildSidebarItem(
                          context,
                          icon: Icons.add_box_outlined,
                          activeIcon: Icons.add_box,
                          label: context.tr('create', fallback: "Create"),
                          isSelected: currentIndex == 2,
                          onTap: () => _onNavigationSelected(context, 2),
                        ),
                        _buildSidebarItem(
                          context,
                          icon: Icons.library_music_outlined,
                          activeIcon: Icons.library_music,
                          label: context.tr('studio', fallback: "Studio"),
                          isSelected: currentIndex == 3,
                          onTap: () => _onNavigationSelected(context, 3),
                        ),
                        _buildSidebarItem(
                          context,
                          icon: Icons.person_outline,
                          activeIcon: Icons.person,
                          label: context.tr('profile', fallback: "Profile"),
                          isSelected: currentIndex == 4,
                          onTap: () => _onNavigationSelected(context, 4),
                        ),
                      ],
                    ),
                  ),

                  // Theme Toggle & Profile Summary
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                          leading: Icon(
                            themeController.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                            color: theme.colorScheme.onSurface,
                          ),
                          title: Text(
                            themeController.isDarkMode ? "Dark Mode" : "Light Mode",
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          trailing: Switch(
                            value: themeController.isDarkMode,
                            onChanged: (val) => themeController.setDarkMode(val),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: theme.colorScheme.primaryContainer,
                                  backgroundImage: getFullImageUrl(authController.profilePicUrl) != null
                                      ? NetworkImage(getFullImageUrl(authController.profilePicUrl)!)
                                      : null,
                                  child: authController.profilePicUrl == null
                                      ? Text(
                                          (authController.username ?? 'U')[0].toUpperCase(),
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        authController.username ?? 'Guest User',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        authController.isAuthenticated ? 'Logged In' : 'Guest Mode',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main Content Pane + Bottom Docked Mini Player
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: ResponsiveContainer(
                    maxWidth: 1200,
                    child: body,
                  ),
                ),
                const MiniPlayer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    BuildContext context, {
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: activeColor.withValues(alpha: 0.3), width: 1)
            : null,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        dense: true,
        leading: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected ? activeColor : inactiveColor,
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeColor : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
