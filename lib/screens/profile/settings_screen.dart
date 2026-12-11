import 'package:frontend/app.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: Text(context.tr('settings', fallback: "Settings & Privacy")),
        ),
        body: LoginRequiredWidget(
          message: context.tr('login_to_manage', fallback: "Login to manage your account settings and privacy"),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('settings', fallback: "Settings & Privacy")),
      ),
      body: ListView(
        children: [
          // 1. Language at the very top (Main Setting)
          Consumer<LanguageController>(
            builder: (context, langController, child) {
              final currentLang = langController.availableLanguages.firstWhere(
                (l) => l['code'] == langController.currentLocale,
                orElse: () => {'name': 'English'},
              );
              return ListTile(
                leading: const Icon(Icons.language),
                title: Text(context.tr('language', fallback: "Language")),
                subtitle: Text(currentLang['name'] ?? 'English'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showLanguageDialog(context, langController),
              );
            },
          ),
          
          _buildSectionHeader(context, context.tr('preferences', fallback: "Preferences")),
          SwitchListTile.adaptive(
            title: Text(context.tr('dark_mode', fallback: "Dark Mode")),
            subtitle: Text(themeController.isDarkMode ? context.tr('enabled', fallback: "Enabled") : context.tr('disabled', fallback: "Disabled")),
            secondary: Icon(themeController.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            value: themeController.isDarkMode,
            onChanged: (value) => themeController.setDarkMode(value),
          ),
          

          _buildSectionHeader(context, context.tr('account', fallback: "Account")),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(context.tr('privacy', fallback: "Privacy")),
            subtitle: Text(context.tr('privacy_subtitle', fallback: "Account privacy controls")),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              TopNotification.show(context, context.tr('privacy_msg', fallback: "Privacy controls are ready for future account visibility settings."));
            },
          ),
          ListTile(
            leading: const Icon(Icons.security),
            title: Text(context.tr('security', fallback: "Security")),
            subtitle: Text(context.tr('security_subtitle', fallback: "Change password or manage sessions")),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, AppRoutes.security),
          ),

          _buildSectionHeader(context, context.tr('about', fallback: "About")),
          Consumer<AboutController>(
            builder: (context, aboutController, child) {
              final isAvailable = aboutController.aboutData != null;
              return ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(context.tr('about_us', fallback: "About Us")),
                subtitle: Text(isAvailable ? context.tr('about_subtitle', fallback: "App information & story") : context.tr('unavailable', fallback: "Unavailable for now")),
                trailing: isAvailable ? const Icon(Icons.chevron_right) : null,
                onTap: isAvailable ? () => Navigator.pushNamed(context, AppRoutes.aboutUs) : null,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: Text(context.tr('tos', fallback: "Terms of Service")),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: Text(context.tr('logout', fallback: "Logout"), style: const TextStyle(color: Colors.redAccent)),
            onTap: () async {
              final auth = context.read<AuthController>();
              final playback = context.read<PlaybackController>();

              // Show loading dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(context.tr('logging_out', fallback: "Logging out...")),
                        ],
                      ),
                    ),
                  ),
                ),
              );

              try {
                await playback.clearTrack();
                await auth.logout();
                if (context.mounted) {
                  Navigator.pop(context); // Pop dialog
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context); // Pop dialog
                  TopNotification.show(context, context.tr('logout_failed', fallback: "Logout failed"), success: false);
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('select_language', fallback: "Select Language")),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: controller.availableLanguages.length,
            itemBuilder: (context, index) {
              final lang = controller.availableLanguages[index];
              final isSelected = lang['code'] == controller.currentLocale;
              return ListTile(
                title: Text(lang['name'] ?? ''),
                trailing: isSelected ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
                onTap: () {
                  if (isSelected) {
                    Navigator.pop(context);
                    return;
                  }

                  // Close the language selection dialog first
                  Navigator.pop(context);

                  // Show confirmation dialog
                  showDialog(
                    context: context,
                    builder: (BuildContext context) => AlertDialog(
                      title: Text(context.tr('language', fallback: "Language")),
                      content: Text(context.tr('switch_lang_msg', fallback: "Switching language will reset the application. Do you want to continue?")),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(context.tr('cancel', fallback: "Cancel")),
                        ),
                        TextButton(
                          onPressed: () async {
                            await controller.setLanguage(lang['code']);
                            if (context.mounted) {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppRoutes.splash,
                                (route) => false,
                              );
                            }
                          },
                          child: Text(
                            context.tr('reset', fallback: "Reset"),
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
