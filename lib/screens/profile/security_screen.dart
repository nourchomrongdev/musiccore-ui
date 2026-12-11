import 'package:frontend/app.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authController = Provider.of<AuthController>(context);

    if (authController.isGuest) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Login & Security"),
        ),
        body: const LoginRequiredWidget(
          message: "Login to manage your account security and passwords",
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Login & Security"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(theme, "Account Access"),
          _buildMenuTile(
            context,
            icon: Icons.lock_outline,
            title: authController.isPasswordSet ? "Update Password" : "Create Password",
            subtitle: authController.isPasswordSet 
                ? "Change your password regularly to stay secure"
                : "Set a password to login with your email directly",
            onTap: () => Navigator.pushNamed(context, AppRoutes.updatePassword),
          ),
          _buildMenuTile(
            context,
            icon: Icons.share_outlined,
            title: "Connected Socials",
            subtitle: "Manage your linked Google or Facebook accounts",
            onTap: () => Navigator.pushNamed(context, AppRoutes.connectedSocials),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(theme, "Advanced Security"),
          _buildMenuTile(
            context,
            icon: Icons.security,
            title: "Account Security",
            subtitle: "Manage sessions, 2FA, and login history",
            onTap: () => Navigator.pushNamed(context, AppRoutes.accountSecurity),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: theme.colorScheme.primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
      enabled: onTap != null,
    );
  }
}
