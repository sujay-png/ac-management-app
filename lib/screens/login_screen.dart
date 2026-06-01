import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  // Sign-in fields
  final _signInEmail = TextEditingController();
  final _signInPassword = TextEditingController();
  bool _signInObscure = true;

  // Register fields
  final _regName = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();
  final _regConfirm = TextEditingController();
  bool _regObscure = true;
  bool _regConfirmObscure = true;
  String? _regError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animController.dispose();
    _signInEmail.dispose();
    _signInPassword.dispose();
    _regName.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    _regConfirm.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _signInEmail.text.trim();
    final password = _signInPassword.text;
    if (email.isEmpty || password.isEmpty) return;
    await context.read<AppState>().login(email, password);
  }

  Future<void> _register() async {
    setState(() => _regError = null);
    final name = _regName.text.trim();
    final email = _regEmail.text.trim();
    final password = _regPassword.text;
    final confirm = _regConfirm.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => _regError = 'Please fill in all fields.');
      return;
    }
    if (password != confirm) {
      setState(() => _regError = 'Passwords do not match.');
      return;
    }
    if (password.length < 6) {
      setState(() => _regError = 'Password must be at least 6 characters.');
      return;
    }
    await context.read<AppState>().register(email, password, name);
  }

  void _showForgotPassword(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardDark : Colors.white;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final emailCtrl =
        TextEditingController(text: _signInEmail.text.trim());
    String? result;
    bool sending = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setSt) => PopScope(
          canPop: !sending,
          child: Dialog(
          backgroundColor: cardBg,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.lock_reset_rounded,
                            color: AppTheme.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text('Reset Password',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: textColor)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(dialogCtx),
                      ),
                    ],
                  ),
                  Divider(color: borderColor, height: 24),
                  if (result == null) ...[
                    Text(
                      "Enter your email and we'll send you a link to reset your password.",
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    Text('Email',
                        style: TextStyle(
                            fontWeight: FontWeight.w500, color: textColor)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Enter your email',
                        prefixIcon:
                            Icon(Icons.email_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration:
                            AppTheme.gradientDecoration(radius: 12),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: sending
                              ? null
                              : () async {
                                  setSt(() => sending = true);
                                  final err = await dialogCtx
                                      .read<AppState>()
                                      .forgotPassword(emailCtrl.text);
                                  if (dialogCtx.mounted) {
                                    setSt(() {
                                      sending = false;
                                      result = err ?? 'sent';
                                    });
                                  }
                                },
                          child: sending
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Text('Send Reset Link',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ] else if (result == 'sent') ...[
                    const SizedBox(height: 8),
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A34A).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.mark_email_read_rounded,
                                color: Color(0xFF16A34A), size: 36),
                          ),
                          const SizedBox(height: 16),
                          Text('Reset link sent!',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: textColor)),
                          const SizedBox(height: 8),
                          Text(
                            'If an account exists for that email, a reset link has been sent.\n\nCheck your inbox and spam/junk folder.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 20),
                          TextButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            child: const Text('Back to Sign In'),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    _ErrorBox(result!),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => setSt(() => result = null),
                      child: const Text('Try again'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    ).then((_) => emailCtrl.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg1 = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8F9FB);
    final bg2 = isDark ? const Color(0xFF1E293B) : const Color(0xFFE0F2FE);
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bg1, bg2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60, right: -60,
              child: Container(
                width: 280, height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primary.withValues(alpha: 0.15),
                ),
              ),
            ),
            Positioned(
              bottom: -60, left: -60,
              child: Container(
                width: 250, height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.secondary.withValues(alpha: 0.1),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.cardDark.withValues(alpha: 0.9)
                              : Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 40,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(32),
                        child: Consumer<AppState>(
                          builder: (context, state, _) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Logo
                                Container(
                                  width: 64, height: 64,
                                  decoration: AppTheme.gradientDecoration(radius: 18),
                                  child: const Icon(Icons.ac_unit_rounded,
                                      color: Colors.white, size: 32),
                                ),
                                const SizedBox(height: 12),
                                const Text('CoolCare',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 22)),
                                const SizedBox(height: 4),
                                Text('AC Service Management',
                                    style: TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 13)),
                                const SizedBox(height: 24),

                                // Tabs
                                Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E293B)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: TabBar(
                                    controller: _tabController,
                                    dividerColor: Colors.transparent,
                                    indicator: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppTheme.primary,
                                          AppTheme.primaryDark
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    indicatorSize: TabBarIndicatorSize.tab,
                                    labelColor: Colors.white,
                                    unselectedLabelColor:
                                        AppTheme.textSecondary,
                                    labelStyle: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14),
                                    tabs: const [
                                      Tab(text: 'Sign In'),
                                      Tab(text: 'Register'),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Tab content
                                if (_tabController.index == 0)
                                  _SignInForm(
                                    emailCtrl: _signInEmail,
                                    passwordCtrl: _signInPassword,
                                    obscure: _signInObscure,
                                    onToggleObscure: () => setState(
                                        () => _signInObscure = !_signInObscure),
                                    onSignIn: _signIn,
                                    onForgotPassword: () =>
                                        _showForgotPassword(context),
                                    state: state,
                                    isDark: isDark,
                                  )
                                else
                                  _RegisterForm(
                                    nameCtrl: _regName,
                                    emailCtrl: _regEmail,
                                    passwordCtrl: _regPassword,
                                    confirmCtrl: _regConfirm,
                                    obscure: _regObscure,
                                    confirmObscure: _regConfirmObscure,
                                    onToggleObscure: () => setState(
                                        () => _regObscure = !_regObscure),
                                    onToggleConfirmObscure: () => setState(() =>
                                        _regConfirmObscure =
                                            !_regConfirmObscure),
                                    onRegister: _register,
                                    state: state,
                                    localError: _regError,
                                    isDark: isDark,
                                  ),

                                const SizedBox(height: 20),
                                Divider(color: borderColor),
                                const SizedBox(height: 8),
                                Text(
                                  'By continuing, you agree to our Terms of Service and Privacy Policy',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            );
                          },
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
    );
  }
}

// ─── Sign In Form ─────────────────────────────────────────────────────────────

class _SignInForm extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onSignIn;
  final VoidCallback onForgotPassword;
  final AppState state;
  final bool isDark;

  const _SignInForm({
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.obscure,
    required this.onToggleObscure,
    required this.onSignIn,
    required this.onForgotPassword,
    required this.state,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('Email'),
        const SizedBox(height: 8),
        TextField(
          controller: emailCtrl,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            hintText: 'Enter your email',
            prefixIcon: Icon(Icons.email_outlined, size: 20),
          ),
          onSubmitted: (_) => onSignIn(),
        ),
        const SizedBox(height: 16),
        _Label('Password'),
        const SizedBox(height: 8),
        TextField(
          controller: passwordCtrl,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: 'Enter your password',
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: onToggleObscure,
            ),
          ),
          onSubmitted: (_) => onSignIn(),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onForgotPassword,
            style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 4)),
            child: const Text('Forgot Password?',
                style: TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13)),
          ),
        ),
        if (state.error != null) ...[
          const SizedBox(height: 4),
          _ErrorBox(state.error!),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : DecoratedBox(
                  decoration: AppTheme.gradientDecoration(radius: 12),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: onSignIn,
                    child: const Text('Sign In',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15)),
                  ),
                ),
        ),
      ],
    );
  }
}

// ─── Register Form ────────────────────────────────────────────────────────────

class _RegisterForm extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final TextEditingController confirmCtrl;
  final bool obscure;
  final bool confirmObscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onToggleConfirmObscure;
  final VoidCallback onRegister;
  final AppState state;
  final String? localError;
  final bool isDark;

  const _RegisterForm({
    required this.nameCtrl,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.confirmCtrl,
    required this.obscure,
    required this.confirmObscure,
    required this.onToggleObscure,
    required this.onToggleConfirmObscure,
    required this.onRegister,
    required this.state,
    required this.localError,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final error = localError ?? state.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('Full Name'),
        const SizedBox(height: 8),
        TextField(
          controller: nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Enter your full name',
            prefixIcon: Icon(Icons.person_outline, size: 20),
          ),
        ),
        const SizedBox(height: 14),
        _Label('Email'),
        const SizedBox(height: 8),
        TextField(
          controller: emailCtrl,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            hintText: 'Enter your email',
            prefixIcon: Icon(Icons.email_outlined, size: 20),
          ),
        ),
        const SizedBox(height: 14),
        _Label('Password'),
        const SizedBox(height: 8),
        TextField(
          controller: passwordCtrl,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: 'Min. 6 characters',
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: onToggleObscure,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _Label('Confirm Password'),
        const SizedBox(height: 8),
        TextField(
          controller: confirmCtrl,
          obscureText: confirmObscure,
          decoration: InputDecoration(
            hintText: 'Re-enter your password',
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                confirmObscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: onToggleConfirmObscure,
            ),
          ),
          onSubmitted: (_) => onRegister(),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          _ErrorBox(error),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : DecoratedBox(
                  decoration: AppTheme.gradientDecoration(radius: 12),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: onRegister,
                    child: const Text('Create Account',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15)),
                  ),
                ),
        ),
      ],
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(fontWeight: FontWeight.w500));
}

class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox(this.message);
  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style:
                      const TextStyle(color: Colors.red, fontSize: 13)),
            ),
          ],
        ),
      );
}
