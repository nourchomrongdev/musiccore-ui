import 'package:frontend/app.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _localEmailError;
  String? _localPasswordError;
  String? _localConfirmPasswordError;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<RegisterController>(context, listen: false).clearMessages();
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registerController = Provider.of<RegisterController>(context);
    final socialController = Provider.of<SocialAuthController>(context);
    final loginController = Provider.of<LoginController>(context);
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final hintColor = theme.colorScheme.onSurface.withValues(alpha: 0.7);

    final isAnyLoading = registerController.isLoading || socialController.isLoading || loginController.isLoading;

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: isAnyLoading ? null : () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                margin: EdgeInsets.zero,
                elevation: 2,
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const MusicCoreLogo(
                        iconSize: 42,
                        fontSize: 26,
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Create your Account",
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Sign up to start streaming your favorite tracks.",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _emailController,
                        enabled: !isAnyLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) {
                          registerController.clearMessages();
                          if (_localEmailError != null) setState(() => _localEmailError = null);
                        },
                        decoration: _inputDecoration(
                          "Email",
                          hintColor: hintColor,
                          fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                          error: _localEmailError ?? registerController.fieldErrors?['email']?.toString(),
                        ),
                        style: TextStyle(color: textColor),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        enabled: !isAnyLoading,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) {
                          registerController.clearMessages();
                          if (_localPasswordError != null) setState(() => _localPasswordError = null);
                        },
                        decoration: _inputDecoration(
                          "Password",
                          hintColor: hintColor,
                          fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                          error: _localPasswordError ?? registerController.fieldErrors?['password']?.toString(),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        style: TextStyle(color: textColor),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _confirmPasswordController,
                        enabled: !isAnyLoading,
                        obscureText: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) {
                          registerController.clearMessages();
                          if (_localConfirmPasswordError != null) setState(() => _localConfirmPasswordError = null);
                        },
                        decoration: _inputDecoration(
                          "Confirm Password",
                          hintColor: hintColor,
                          fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                          error: _localConfirmPasswordError,
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                          ),
                        ),
                        style: TextStyle(color: textColor),
                      ),
                      const SizedBox(height: 24),
                      if (registerController.errorMessage != null && registerController.fieldErrors == null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            registerController.errorMessage!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (socialController.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            socialController.errorMessage!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isAnyLoading ? null : () async {
                            setState(() {
                              _localEmailError = null;
                              _localPasswordError = null;
                              _localConfirmPasswordError = null;
                            });

                            final email = _emailController.text.trim();
                            final password = _passwordController.text;
                            final confirmPassword = _confirmPasswordController.text;

                            bool hasError = false;

                            if (email.isEmpty) {
                              setState(() => _localEmailError = "Email is required");
                              hasError = true;
                            } else if (!_isValidEmail(email)) {
                              setState(() => _localEmailError = "Enter a valid email");
                              hasError = true;
                            }

                            if (password.isEmpty) {
                              setState(() => _localPasswordError = "Password is required");
                              hasError = true;
                            } else if (password.length < 8) {
                              setState(() => _localPasswordError = "Password must be at least 8 characters");
                              hasError = true;
                            }

                            if (confirmPassword.isEmpty) {
                              setState(() => _localConfirmPasswordError = "Please confirm your password");
                              hasError = true;
                            } else if (password != confirmPassword) {
                              setState(() => _localConfirmPasswordError = "Passwords do not match");
                              hasError = true;
                            }

                            if (hasError) return;

                            final exists = await registerController.checkEmailExists(email);
                            if (!mounted) return;
                            if (exists) {
                              setState(() => _localEmailError = "This email is already registered");
                              return;
                            }

                            registerController.setRegistrationData(email, password);

                            if (!context.mounted) return;
                            Navigator.pushNamed(context, AppRoutes.username);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: registerController.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text(
                                  "Sign Up",
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        context.tr('or_sign_in_with', fallback: "- Or sign up with -"),
                        style: const TextStyle(color: AppColors.grey),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _socialButton(AppAssets.google, 'google', socialController)),
                          const SizedBox(width: 12),
                          Expanded(child: _socialButton(AppAssets.facebook, 'facebook', socialController)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Already have an account? ", style: TextStyle(color: textColor)),
                          GestureDetector(
                            onTap: isAnyLoading ? null : () {
                              registerController.clearMessages();
                              Navigator.pushNamed(context, AppRoutes.login);
                            },
                            child: const Text(
                              "Sign In",
                              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint, {
    required Color hintColor,
    required Color fillColor,
    String? error,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: hintColor),
      filled: true,
      fillColor: fillColor,
      errorText: error,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }

  Widget _socialButton(String imagePath, String provider, SocialAuthController socialController) {
    final isLoading = socialController.isLoading && socialController.loadingProvider == provider;
    final isOtherLoading = socialController.isLoading && socialController.loadingProvider != provider;

    return InkWell(
      onTap: (socialController.isLoading || isLoading || isOtherLoading)
          ? null
          : () async {
              if (provider == 'google' || provider == 'facebook') {
                final success = await socialController.socialLogin(provider);
                if (!mounted) return;
                if (success) {
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
                } else {
                  TopNotification.show(context, socialController.errorMessage ?? 'Social login failed.', success: false);
                }
              }
            },
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Opacity(
                  opacity: isOtherLoading ? 0.3 : 1.0,
                  child: imagePath.toLowerCase().endsWith('.svg')
                      ? SvgPicture.asset(imagePath, height: 22)
                      : Image.asset(
                          imagePath,
                          height: 22,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.error_outline, size: 22),
                        ),
                ),
        ),
      ),
    );
  }
}
