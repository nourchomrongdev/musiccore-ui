import 'package:frontend/app.dart';

class ConnectedSocialsScreen extends StatefulWidget {
  const ConnectedSocialsScreen({super.key});

  @override
  State<ConnectedSocialsScreen> createState() => _ConnectedSocialsScreenState();
}

class _ConnectedSocialsScreenState extends State<ConnectedSocialsScreen> {
  Future<void> _handleSocialAccount(String provider) async {
    final auth = context.read<AuthController>();
    final socialController = context.read<SocialAuthController>();
    final isConnected = auth.isSocialProviderConnected(provider);
    final success = isConnected
        ? await auth.disconnectSocialAccount(provider)
        : await socialController.connectSocialAccount(provider);

    if (!mounted) return;

    if (success) {
      TopNotification.show(context, (isConnected ? auth.successMessage : socialController.successMessage) ?? "Social account updated");
    } else {
      TopNotification.show(context, (isConnected ? auth.errorMessage : socialController.errorMessage) ?? "Social account update failed", success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthController>();
    final socialController = context.watch<SocialAuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Connected Accounts"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Connected Social Accounts",
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Use a connected account to sign in faster. The social email must match this account.",
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 32),
            _socialTile(
              provider: "google",
              title: "Google",
              assetPath: AppAssets.google,
              auth: auth,
              socialController: socialController,
            ),
            const SizedBox(height: 16),
            _socialTile(
              provider: "facebook",
              title: "Facebook",
              assetPath: AppAssets.facebook,
              auth: auth,
              socialController: socialController,
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialTile({
    required String provider,
    required String title,
    required String assetPath,
    required AuthController auth,
    required SocialAuthController socialController,
  }) {
    final theme = Theme.of(context);
    final isConnected = auth.isSocialProviderConnected(provider);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      leading: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isConnected
              ? theme.colorScheme.primary.withOpacity(0.12)
              : theme.colorScheme.surfaceContainerHighest.withOpacity(0.6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: SvgPicture.asset(
          assetPath,
          width: 24,
          height: 24,
          colorFilter: isConnected 
              ? null // Keep original colors if connected
              : ColorFilter.mode(theme.colorScheme.onSurfaceVariant, BlendMode.srcIn),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        isConnected ? "Connected" : "Not connected",
        style: const TextStyle(fontSize: 12),
      ),
      trailing: TextButton(
        onPressed: (auth.isLoading || socialController.isLoading) ? null : () => _handleSocialAccount(provider),
        child: Text(isConnected ? "Disconnect" : "Connect"),
      ),
    );
  }
}
