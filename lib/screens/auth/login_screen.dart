import 'package:frontend/app.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _localEmailError;
  String? _localPasswordError;
  bool _obscurePassword = true;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Keep success message if we just redirected from reset password
        Provider.of<LoginController>(
          context,
          listen: false,
        ).clearMessages(keepSuccess: true);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginController = Provider.of<LoginController>(context);
    final socialController = Provider.of<SocialAuthController>(context);
    final authController = Provider.of<AuthController>(context);
    final themeController = Provider.of<ThemeController>(context);
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final hintColor = theme.colorScheme.onSurface.withValues(alpha: 0.7);
    final surfaceColor = theme.colorScheme.surface;

    final isAnyLoading =
        loginController.isLoading ||
        socialController.isLoading ||
        authController.isLoading;

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLow,
      appBar: Navigator.canPop(context)
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: textColor),
                onPressed: isAnyLoading ? null : () => Navigator.pop(context),
              ),
            )
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewportWidth = constraints.maxWidth;
            final isWideLayout = viewportWidth >= 1000;
            final isCompactWideLayout =
                isWideLayout && constraints.maxHeight < 760;
            final verticalPadding = isWideLayout
                ? (isCompactWideLayout ? 12.0 : 20.0)
                : constraints.maxHeight < 620
                ? 12.0
                : 28.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: viewportWidth < 360 ? 14 : 24,
                vertical: verticalPadding,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - verticalPadding * 2)
                      .clamp(0.0, double.infinity),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWideLayout ? 1280 : 460,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (isWideLayout) ...[
                          Expanded(
                            flex: 5,
                            child: _buildBrandPanel(
                              context,
                              compact: isCompactWideLayout,
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                        Expanded(
                          flex: isWideLayout ? 4 : 1,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 460),
                              child: SizedBox(
                                width: double.infinity,
                                child: Card(
                                  margin: EdgeInsets.zero,
                                  elevation: isWideLayout ? 0 : 1,
                                  color: surfaceColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      isWideLayout ? 28 : 24,
                                    ),
                                    side: isWideLayout
                                        ? BorderSide.none
                                        : BorderSide(
                                            color: theme
                                                .colorScheme
                                                .outlineVariant
                                                .withValues(alpha: 0.6),
                                          ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      viewportWidth < 360
                                          ? 20
                                          : isWideLayout
                                          ? (isCompactWideLayout ? 20 : 28)
                                          : 32,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (!isWideLayout)
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: _buildThemeToggle(
                                              context,
                                              themeController,
                                              isAnyLoading,
                                            ),
                                          ),
                                        if (!isWideLayout) ...[
                                          const MusicCoreLogo(
                                            iconSize: 42,
                                            fontSize: 26,
                                          ),
                                          const SizedBox(height: 20),
                                        ],
                                        if (isWideLayout)
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  context.tr(
                                                    'login_title',
                                                    fallback:
                                                        "Login to your Account",
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .headlineSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: textColor,
                                                      ),
                                                ),
                                              ),
                                              _buildThemeToggle(
                                                context,
                                                themeController,
                                                isAnyLoading,
                                              ),
                                            ],
                                          )
                                        else
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              context.tr(
                                                'login_title',
                                                fallback:
                                                    "Login to your Account",
                                              ),
                                              style: theme
                                                  .textTheme
                                                  .headlineSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: textColor,
                                                  ),
                                            ),
                                          ),
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            context.tr(
                                              'login_subtitle',
                                              fallback:
                                                  'Welcome back. Sign in to continue listening.',
                                            ),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: isCompactWideLayout
                                              ? 8
                                              : isWideLayout
                                              ? 14
                                              : 22,
                                        ),
                                        TextField(
                                          controller: _emailController,
                                          enabled: !isAnyLoading,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          style: TextStyle(color: textColor),
                                          onChanged: (_) {
                                            loginController.clearMessages();
                                            if (_localEmailError != null) {
                                              setState(
                                                () => _localEmailError = null,
                                              );
                                            }
                                          },
                                          decoration: _inputDecoration(
                                            context,
                                            context.tr(
                                              'email',
                                              fallback: "Email",
                                            ),
                                            hintColor: hintColor,
                                            fillColor: theme
                                                .colorScheme
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.35),
                                            compact: isCompactWideLayout,
                                            error:
                                                _localEmailError ??
                                                loginController
                                                    .fieldErrors?['email']
                                                    ?.toString(),
                                          ),
                                        ),
                                        SizedBox(
                                          height: isCompactWideLayout ? 8 : 15,
                                        ),
                                        TextField(
                                          controller: _passwordController,
                                          enabled: !isAnyLoading,
                                          obscureText: _obscurePassword,
                                          textInputAction: TextInputAction.done,
                                          style: TextStyle(color: textColor),
                                          onChanged: (_) {
                                            loginController.clearMessages();
                                            if (_localPasswordError != null) {
                                              setState(
                                                () =>
                                                    _localPasswordError = null,
                                              );
                                            }
                                          },
                                          decoration: _inputDecoration(
                                            context,
                                            context.tr(
                                              'password',
                                              fallback: "Password",
                                            ),
                                            hintColor: hintColor,
                                            fillColor: theme
                                                .colorScheme
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.35),
                                            compact: isCompactWideLayout,
                                            error:
                                                _localPasswordError ??
                                                loginController
                                                    .fieldErrors?['password']
                                                    ?.toString(),
                                            suffixIcon: IconButton(
                                              tooltip: _obscurePassword
                                                  ? context.tr(
                                                      'show_password',
                                                      fallback: 'Show password',
                                                    )
                                                  : context.tr(
                                                      'hide_password',
                                                      fallback: 'Hide password',
                                                    ),
                                              onPressed: () => setState(
                                                () => _obscurePassword =
                                                    !_obscurePassword,
                                              ),
                                              icon: Icon(
                                                _obscurePassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                          .visibility_off_outlined,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed: isAnyLoading
                                                ? null
                                                : () {
                                                    loginController
                                                        .clearMessages();
                                                    Navigator.pushNamed(
                                                      context,
                                                      AppRoutes.forgetPassword,
                                                    );
                                                  },
                                            child: Text(
                                              context.tr(
                                                'forgot_password',
                                                fallback: "Forgot Password?",
                                              ),
                                              style: const TextStyle(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: isCompactWideLayout ? 8 : 15,
                                        ),
                                        if (loginController.errorMessage !=
                                                null &&
                                            loginController.fieldErrors == null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 16,
                                            ),
                                            child: Text(
                                              loginController.errorMessage!,
                                              style: const TextStyle(
                                                color: Colors.red,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        if (socialController.errorMessage !=
                                            null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 16,
                                            ),
                                            child: Text(
                                              socialController.errorMessage!,
                                              style: const TextStyle(
                                                color: Colors.red,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        SizedBox(
                                          width: double.infinity,
                                          height: isCompactWideLayout ? 48 : 55,
                                          child: ElevatedButton(
                                            onPressed: isAnyLoading
                                                ? null
                                                : () async {
                                                    setState(() {
                                                      _localEmailError = null;
                                                      _localPasswordError =
                                                          null;
                                                    });

                                                    final email =
                                                        _emailController.text
                                                            .trim();
                                                    final password =
                                                        _passwordController
                                                            .text;

                                                    bool hasError = false;

                                                    if (email.isEmpty) {
                                                      setState(
                                                        () => _localEmailError =
                                                            context.tr(
                                                              'email_required',
                                                              fallback:
                                                                  "Email is required",
                                                            ),
                                                      );
                                                      hasError = true;
                                                    } else if (!_isValidEmail(
                                                      email,
                                                    )) {
                                                      setState(
                                                        () => _localEmailError =
                                                            context.tr(
                                                              'email_invalid',
                                                              fallback:
                                                                  "Enter a valid email",
                                                            ),
                                                      );
                                                      hasError = true;
                                                    }

                                                    if (password.isEmpty) {
                                                      setState(
                                                        () => _localPasswordError =
                                                            context.tr(
                                                              'password_required',
                                                              fallback:
                                                                  "Password is required",
                                                            ),
                                                      );
                                                      hasError = true;
                                                    } else if (password.length <
                                                        8) {
                                                      setState(
                                                        () => _localPasswordError =
                                                            context.tr(
                                                              'password_min',
                                                              fallback:
                                                                  "Password must be at least 8 characters",
                                                            ),
                                                      );
                                                      hasError = true;
                                                    }

                                                    if (hasError) {
                                                      return;
                                                    }

                                                    Logger.info(
                                                      "Login button pressed for $email",
                                                    );
                                                    bool success =
                                                        await loginController
                                                            .login(
                                                              email,
                                                              password,
                                                            );

                                                    if (!context.mounted) {
                                                      return;
                                                    }

                                                    Logger.info(
                                                      "Login result: $success",
                                                    );

                                                    if (success) {
                                                      Logger.info(
                                                        "Login SUCCESS. Showing notification...",
                                                      );
                                                      TopNotification.show(
                                                        context,
                                                        loginController
                                                                .successMessage ??
                                                            context.tr(
                                                              'welcome_back',
                                                              fallback:
                                                                  "Welcome back!",
                                                            ),
                                                      );

                                                      loginController
                                                          .clearMessages();

                                                      Logger.info(
                                                        "Navigating to Home with pushNamedAndRemoveUntil...",
                                                      );
                                                      try {
                                                        Navigator.pushNamedAndRemoveUntil(
                                                          context,
                                                          AppRoutes.home,
                                                          (route) => false,
                                                        );
                                                      } catch (navError) {
                                                        Logger.error(
                                                          "Navigation error: $navError",
                                                        );
                                                        // Fallback
                                                        Navigator.pushReplacementNamed(
                                                          context,
                                                          AppRoutes.home,
                                                        );
                                                      }
                                                    } else {
                                                      Logger.error(
                                                        "Login failed showing on screen: ${loginController.errorMessage}",
                                                      );
                                                    }
                                                  },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              elevation: 5,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            child: loginController.isLoading
                                                ? const SizedBox(
                                                    height: 20,
                                                    width: 20,
                                                    child:
                                                        CircularProgressIndicator(
                                                          color: Colors.white,
                                                          strokeWidth: 2,
                                                        ),
                                                  )
                                                : Text(
                                                    context.tr(
                                                      'sign_in',
                                                      fallback: "Sign In",
                                                    ),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: isCompactWideLayout ? 10 : 15,
                                        ),
                                        if (!authController.isGuest)
                                          SizedBox(
                                            width: double.infinity,
                                            height: isCompactWideLayout
                                                ? 48
                                                : 55,
                                            child: OutlinedButton(
                                              onPressed: isAnyLoading
                                                  ? null
                                                  : () async {
                                                      await loginController
                                                          .continueAsGuest();
                                                      if (!context.mounted) {
                                                        return;
                                                      }
                                                      Navigator.pushNamedAndRemoveUntil(
                                                        context,
                                                        AppRoutes.home,
                                                        (route) => false,
                                                      );
                                                    },
                                              style: OutlinedButton.styleFrom(
                                                side: const BorderSide(
                                                  color: AppColors.primary,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                              ),
                                              child:
                                                  loginController.isGuestLoading
                                                  ? const SizedBox(
                                                      height: 20,
                                                      width: 20,
                                                      child:
                                                          CircularProgressIndicator(
                                                            color: AppColors
                                                                .primary,
                                                            strokeWidth: 2,
                                                          ),
                                                    )
                                                  : Text(
                                                      context.tr(
                                                        'continue_guest',
                                                        fallback:
                                                            "Continue as Guest",
                                                      ),
                                                      style: const TextStyle(
                                                        color:
                                                            AppColors.primary,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        SizedBox(
                                          height: isCompactWideLayout
                                              ? 10
                                              : isWideLayout
                                              ? 18
                                              : 28,
                                        ),
                                        Text(
                                          context.tr(
                                            'or_sign_in_with',
                                            fallback: "- Or sign in with -",
                                          ),
                                          style: const TextStyle(
                                            color: AppColors.grey,
                                          ),
                                        ),
                                        SizedBox(
                                          height: isCompactWideLayout
                                              ? 8
                                              : isWideLayout
                                              ? 12
                                              : 20,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: _socialButton(
                                                AppAssets.google,
                                                'google',
                                                socialController,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: _socialButton(
                                                AppAssets.facebook,
                                                'facebook',
                                                socialController,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: isCompactWideLayout
                                              ? 10
                                              : isWideLayout
                                              ? 18
                                              : 28,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                context.tr(
                                                  'no_account',
                                                  fallback:
                                                      "Don't have an account? ",
                                                ),
                                                textAlign: TextAlign.end,
                                                style: TextStyle(
                                                  color: textColor,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: isAnyLoading
                                                  ? null
                                                  : () {
                                                      loginController
                                                          .clearMessages();
                                                      socialController
                                                          .clearMessages();
                                                      Navigator.pushNamed(
                                                        context,
                                                        AppRoutes.register,
                                                      );
                                                    },
                                              child: Text(
                                                context.tr(
                                                  'sign_up',
                                                  fallback: "Sign Up",
                                                ),
                                                style: const TextStyle(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.bold,
                                                ),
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
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildThemeToggle(
    BuildContext context,
    ThemeController themeController,
    bool isAnyLoading,
  ) {
    final isDarkMode = themeController.isDarkMode;
    return IconButton(
      tooltip: context.tr(
        isDarkMode ? 'light_mode' : 'dark_mode',
        fallback: isDarkMode ? 'Light mode' : 'Dark mode',
      ),
      icon: Icon(
        isDarkMode ? Icons.dark_mode : Icons.light_mode,
        color: AppColors.primary,
      ),
      onPressed: isAnyLoading ? null : themeController.toggleTheme,
    );
  }

  Widget _buildBrandPanel(BuildContext context, {required bool compact}) {
    final theme = Theme.of(context);

    return Container(
      constraints: BoxConstraints(minHeight: compact ? 500 : 620),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF151B4A), Color(0xFF2638B8), Color(0xFF6636A5)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: 78,
            child: Icon(
              Icons.music_note_rounded,
              size: 34,
              color: Colors.white.withValues(alpha: 0.65),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 36 : 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MusicCoreLogo(
                  iconSize: 42,
                  fontSize: 26,
                  textColor: Colors.white,
                  mainAxisAlignment: MainAxisAlignment.start,
                ),
                SizedBox(height: compact ? 36 : 76),
                Container(
                  width: compact ? 112 : 142,
                  height: compact ? 112 : 142,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Icon(
                    Icons.graphic_eq_rounded,
                    size: compact ? 68 : 84,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: compact ? 24 : 42),
                Text(
                  context.tr(
                    'login_hero_title',
                    fallback: 'Find the music\nthat moves you.',
                  ),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    height: 1.08,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
                SizedBox(height: compact ? 12 : 18),
                Text(
                  context.tr(
                    'login_hero_description',
                    fallback:
                        'Your favorite tracks, new discoveries, and playlists all in one place.',
                  ),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.55,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 36),
                  Row(
                    children: [
                      Icon(
                        Icons.headphones_rounded,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        context.tr(
                          'login_hero_tagline',
                          fallback: 'LISTEN  ·  DISCOVER  ·  REPEAT',
                        ),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context,
    String hint, {
    required Color hintColor,
    required Color fillColor,
    bool compact = false,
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
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: compact ? 14 : 18,
      ),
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

  Widget _socialButton(
    String imagePath,
    String provider,
    SocialAuthController socialController,
  ) {
    final isLoading =
        socialController.isLoading &&
        socialController.loadingProvider == provider;
    final isOtherLoading =
        socialController.isLoading &&
        socialController.loadingProvider != provider;

    return InkWell(
      onTap: (socialController.isLoading || isLoading || isOtherLoading)
          ? null
          : () async {
              if (provider == 'google' || provider == 'facebook') {
                final success = await socialController.socialLogin(provider);
                if (!mounted) return;
                if (success) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.home,
                    (route) => false,
                  );
                } else {
                  TopNotification.show(
                    context,
                    socialController.errorMessage ?? 'Social login failed.',
                    success: false,
                  );
                }
              } else {
                TopNotification.show(
                  context,
                  'Social login not supported yet',
                  success: false,
                );
              }
            },
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Opacity(
                  opacity: isOtherLoading ? 0.3 : 1.0,
                  child: imagePath.toLowerCase().endsWith('.svg')
                      ? SvgPicture.asset(imagePath, height: 24)
                      : Image.asset(
                          imagePath,
                          height: 24,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.error_outline, size: 24);
                          },
                        ),
                ),
        ),
      ),
    );
  }
}
