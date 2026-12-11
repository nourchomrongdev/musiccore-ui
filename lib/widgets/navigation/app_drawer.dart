import 'package:frontend/app.dart';

class AppDrawer extends StatelessWidget {
  final String username;
  final String? profilePicUrl;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeToggle;
  final VoidCallback onProfileTap;
  final VoidCallback onRecentTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onLogoutTap;

  const AppDrawer({
    super.key,
    required this.username,
    this.profilePicUrl,
    required this.isDarkMode,
    required this.onThemeToggle,
    required this.onProfileTap,
    required this.onRecentTap,
    required this.onSettingsTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;

    return Container(
      width: 280,
      height: double.infinity,
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MusicCoreLogo(
                    iconSize: 32,
                    fontSize: 22,
                    mainAxisAlignment: MainAxisAlignment.start,
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: onProfileTap,
                    child: Row(
                      children: [
                        AppAvatar(
                          username: username,
                          imageUrl: profilePicUrl,
                          radius: 30,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                username,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.tr('view_profile', fallback: "View Profile"),
                                style: TextStyle(
                                  color: textColor.withValues(alpha: 0.7),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Divider(color: theme.dividerColor),

            _drawerItem(
              icon: Icons.person_outline,
              title: context.tr('profile', fallback: "Profile"),
              onTap: onProfileTap,
              color: textColor,
            ),

            _drawerItem(
              icon: Icons.history,
              title: context.tr('recent', fallback: "Recent"),
              onTap: onRecentTap,
              color: textColor,
            ),

            _drawerItem(
              icon: Icons.settings_outlined,
              title: context.tr('settings', fallback: "Settings & Privacy"),
              onTap: onSettingsTap,
              color: textColor,
            ),

            _drawerItem(
              icon: Icons.info_outline,
              title: context.tr('about_us', fallback: "About Us"),
              onTap: () {
                Navigator.pop(context); // Close drawer
                Navigator.pushNamed(context, AppRoutes.aboutUs);
              },
              color: textColor,
            ),

            SwitchListTile.adaptive(
              value: isDarkMode,
              onChanged: onThemeToggle,
              title: Text(
                isDarkMode ? context.tr('dark_mode_enabled', fallback: 'Dark Mode') : context.tr('light_mode_enabled', fallback: 'Light Mode'),
                style: TextStyle(color: textColor, fontSize: 16),
              ),
              secondary: Icon(
                isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: textColor,
                size: 24,
              ),
              activeThumbColor: theme.colorScheme.primary,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),

            const Spacer(),

            Divider(color: theme.dividerColor),

            _drawerItem(
              icon: Icons.logout,
              title: context.tr('logout', fallback: "Logout"),
              color: Colors.redAccent,
              onTap: onLogoutTap,
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 24),
      title: Text(
        title,
        style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    );
  }
}
