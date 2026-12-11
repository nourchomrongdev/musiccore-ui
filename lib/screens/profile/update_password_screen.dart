import 'package:frontend/app.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final _currentController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  
  bool _showPassword = false;
  bool _useEmailCode = false;

  @override
  void dispose() {
    _currentController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleChangePassword() async {
    final auth = context.read<AuthController>();
    final passwordController = context.read<PasswordController>();
    final isCodeRequired = !auth.isPasswordSet || _useEmailCode;
    
    if (isCodeRequired && _codeController.text.length != 6) {
      TopNotification.show(context, "Please enter a 6-digit security code", success: false);
      return;
    }
    
    if (!isCodeRequired && _currentController.text.isEmpty) {
      TopNotification.show(context, "Please enter your current password", success: false);
      return;
    }

    if (_passwordController.text.length < 8) {
      TopNotification.show(context, "New password must be at least 8 characters", success: false);
      return;
    }

    if (_passwordController.text != _confirmController.text) {
      TopNotification.show(context, "Passwords do not match", success: false);
      return;
    }

    final success = await passwordController.changePassword(
      currentPassword: isCodeRequired ? null : _currentController.text,
      code: isCodeRequired ? _codeController.text : null,
      password: _passwordController.text,
    );

    if (mounted && success) {
      TopNotification.show(context, "Password updated successfully");
      _currentController.clear();
      _codeController.clear();
      _passwordController.clear();
      _confirmController.clear();
      FocusScope.of(context).unfocus();
      Navigator.pop(context);
    } else if (mounted) {
      TopNotification.show(context, passwordController.errorMessage ?? "Failed to update password", success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthController>();
    final passwordController = context.watch<PasswordController>();
    
    // If password is not set, we MUST use email code
    final mustUseCode = !auth.isPasswordSet;
    final isCodeTab = _useEmailCode || mustUseCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.isPasswordSet ? "Update Password" : "Create Password"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              auth.isPasswordSet ? "Change Your Password" : "Set Your Password",
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              auth.isPasswordSet 
                  ? "Choose a strong password to keep your account safe."
                  : "Create a password so you can sign in with your email address.",
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 32),
            
            // Method Toggle - Only show if password IS set
            if (auth.isPasswordSet)
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _toggleTab("Password", !_useEmailCode),
                    ),
                    Expanded(
                      child: _toggleTab("Email Code", _useEmailCode),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "Verify your email to create a password for your social account.",
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            if (!isCodeTab)
              _buildTextField(
                label: "Current Password",
                controller: _currentController,
                obscure: !_showPassword,
                icon: Icons.lock_outline,
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Security Code", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      hintText: "Enter 6-digit code",
                      counterText: "",
                      prefixIcon: const Icon(Icons.verified_user_outlined),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: TextButton(
                          onPressed: passwordController.isLoading || !auth.canResend
                              ? null
                              : () async {
                                  final ok = await passwordController.sendSecurityCode();
                                  if (mounted && ok) {
                                    TopNotification.show(context, "Code sent to your email");
                                  }
                                },
                          child: Text(auth.canResend ? "Send Code" : "${auth.resendSeconds}s"),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "We'll send a code to your registered email address.",
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            
            const SizedBox(height: 20),
            _buildTextField(
              label: "New Password",
              controller: _passwordController,
              obscure: !_showPassword,
              icon: Icons.password,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: "Confirm New Password",
              controller: _confirmController,
              obscure: !_showPassword,
              icon: Icons.password,
            ),
            
            Row(
              children: [
                Checkbox(
                  value: _showPassword,
                  onChanged: (v) => setState(() => _showPassword = v ?? false),
                ),
                const Text("Show passwords"),
              ],
            ),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: passwordController.isLoading ? null : _handleChangePassword,
                child: passwordController.isLoading
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(auth.isPasswordSet ? "Update Password" : "Create Password", 
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggleTab(String label, bool isSelected) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => setState(() => _useEmailCode = label == "Email Code"),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            prefixIcon: Icon(icon),
            hintText: "••••••••",
          ),
        ),
      ],
    );
  }
}
