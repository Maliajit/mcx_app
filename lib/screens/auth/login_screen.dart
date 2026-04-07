import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/colors.dart';
import '../../services/app_state.dart';
import '../../widgets/particle_background.dart';
import '../../widgets/ui_components.dart';

/// Stage 1 — Quick Signup + Login (two tabs)
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  int _tab = 0; // 0 = Login, 1 = Signup

  // Login fields
  final _loginPhoneCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  bool _obscure = true;
  bool _loginLoading = false;

  // Signup fields
  final _signupNameCtrl = TextEditingController();
  final _signupEmailCtrl = TextEditingController();
  final _signupPhoneCtrl = TextEditingController();
  bool _signupLoading = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _loginPhoneCtrl.dispose();
    _loginPassCtrl.dispose();
    _signupNameCtrl.dispose();
    _signupEmailCtrl.dispose();
    _signupPhoneCtrl.dispose();
    super.dispose();
  }

  void _switchTab(int i) {
    setState(() => _tab = i);
    _animCtrl.forward(from: 0);
  }

  void _doLogin() async {
    setState(() => _loginLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    AppState.instance.quickSignup(
      name: 'Trader',
      email: _loginPhoneCtrl.text.trim(),
      phone: _loginPhoneCtrl.text.trim(),
    );
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _doSignup() async {
    final name = _signupNameCtrl.text.trim();
    final email = _signupEmailCtrl.text.trim();
    final phone = _signupPhoneCtrl.text.trim();
    if (name.isEmpty || email.isEmpty || phone.isEmpty) return;
    setState(() => _signupLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    AppState.instance.quickSignup(name: name, email: email, phone: phone);
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          const ParticleBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 32),
                    _buildTabs(),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _tab == 0
                          ? _buildLoginForm(key: const ValueKey('login'))
                          : _buildSignupForm(key: const ValueKey('signup')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Logo ──────────────────────────────────────────────────────────────────

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: AppColors.gold.withValues(alpha: 0.35), blurRadius: 28, spreadRadius: 2),
            ],
          ),
          child: const Center(child: Text('💎', style: TextStyle(fontSize: 26))),
        ),
        const SizedBox(height: 14),
        ShaderMask(
          shaderCallback: (b) => AppColors.goldGradient.createShader(b),
          child: Text('MCX Gold & Silver',
              style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
        ),
        const SizedBox(height: 4),
        Text('Premium Precious Metal Trading',
            style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted)),
      ],
    );
  }

  // ── Tab switcher ──────────────────────────────────────────────────────────

  Widget _buildTabs() {
    return GlassCard(
      borderRadius: 14,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _Tab(label: 'Login', active: _tab == 0, onTap: () => _switchTab(0)),
          _Tab(label: 'Sign Up', active: _tab == 1, onTap: () => _switchTab(1)),
        ],
      ),
    );
  }

  // ── Login form ────────────────────────────────────────────────────────────

  Widget _buildLoginForm({Key? key}) {
    return Column(
      key: key,
      children: [
        _AuthField(controller: _loginPhoneCtrl, hint: '📱  Phone or Email', kbd: TextInputType.emailAddress),
        const SizedBox(height: 14),
        _PasswordField(controller: _loginPassCtrl, obscure: _obscure, onToggle: () => setState(() => _obscure = !_obscure)),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: Text('Forgot Password?',
              style: GoogleFonts.dmSans(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.w500)),
        ),
        const SizedBox(height: 22),
        GoldButton(text: 'Login to Trade  →', isLoading: _loginLoading, onPressed: _doLogin, height: 54),
        const SizedBox(height: 16),
        _Divider(),
        const SizedBox(height: 14),
        GlassButton(text: '🔑  Continue with OTP'),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => _switchTab(1),
          child: Center(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted),
                children: [
                  const TextSpan(text: "Don't have an account?  "),
                  TextSpan(text: 'Sign Up', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Stage 1 Signup form (Name / Email / Phone only) ───────────────────────

  Widget _buildSignupForm({Key? key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header info card
        GoldGlassCard(
          borderRadius: 14,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text('⚡', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quick Registration', style: GoogleFonts.syne(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('Start trading in seconds. Complete KYC later.',
                        style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Step indicator
        _StepIndicator(),
        const SizedBox(height: 22),

        _AuthField(controller: _signupNameCtrl, hint: '👤  Full Name'),
        const SizedBox(height: 14),
        _AuthField(controller: _signupEmailCtrl, hint: '✉️  Email Address', kbd: TextInputType.emailAddress),
        const SizedBox(height: 14),
        _AuthField(controller: _signupPhoneCtrl, hint: '📱  Phone Number', kbd: TextInputType.phone),
        const SizedBox(height: 24),

        GoldButton(text: 'Continue  →', isLoading: _signupLoading, onPressed: _doSignup, height: 56, fontSize: 17),

        const SizedBox(height: 14),

        // KYC note
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0x0AFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x1AFFFFFF)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ℹ️', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'PAN, Aadhaar & GST required only when you purchase metals. You can view live prices now!',
                  style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12, height: 1.5),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => _switchTab(0),
          child: Center(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textMuted),
                children: [
                  const TextSpan(text: 'Already registered?  '),
                  TextSpan(text: 'Login', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Reusable sub-widgets ──────────────────────────────────────────────────────

class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Tab({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: active ? AppColors.goldGradient : null,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(
            child: Text(label,
                style: GoogleFonts.syne(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: active ? const Color(0xFF0B0B0B) : AppColors.textMuted)),
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType kbd;
  const _AuthField({required this.controller, required this.hint, this.kbd = TextInputType.text});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: kbd,
      style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 15),
      decoration: InputDecoration(hintText: hint),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  const _PasswordField({required this.controller, required this.obscure, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        hintText: '🔒  Password',
        suffixIcon: GestureDetector(
          onTap: onToggle,
          child: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: AppColors.textMuted),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: const Color(0x1AFFFFFF))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('OR', style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12)),
        ),
        Expanded(child: Container(height: 1, color: const Color(0x1AFFFFFF))),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StepDot(number: '1', label: 'Basic Info', active: true, done: false),
        Expanded(child: Container(height: 1, color: const Color(0x20D4AF37))),
        _StepDot(number: '2', label: 'KYC', active: false, done: false),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final String number, label;
  final bool active, done;
  const _StepDot({required this.number, required this.label, required this.active, required this.done});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: active ? AppColors.goldGradient : null,
            color: active ? null : const Color(0x1AFFFFFF),
            shape: BoxShape.circle,
            border: active ? null : Border.all(color: const Color(0x33FFFFFF)),
          ),
          child: Center(
            child: Text(
              done ? '✓' : number,
              style: GoogleFonts.syne(
                  color: active ? const Color(0xFF0B0B0B) : AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: GoogleFonts.dmSans(
                color: active ? AppColors.gold : AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
