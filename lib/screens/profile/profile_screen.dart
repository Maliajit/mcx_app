import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/colors.dart';
import '../../services/app_state.dart';
import '../../widgets/floating_bottom_nav.dart';
import '../../widgets/ui_components.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _appState = AppState.instance;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _onNavTap(int index) {
    if (index == 0) Navigator.pushReplacementNamed(context, '/home');
    if (index == 1) Navigator.pushNamed(context, '/buy');
  }

  @override
  Widget build(BuildContext context) {
    final kyc = _appState.isKycComplete;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 110),
            child: Column(
              children: [
                _buildHeader(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                  child: Column(
                    children: [
                      if (!kyc) ...[
                        _buildKycWarning(),
                        const SizedBox(height: 20),
                      ],
                      _ProfileRow(emoji: '📱', label: 'PHONE', value: _appState.userPhone),
                      _ProfileRow(emoji: '✉️', label: 'EMAIL', value: _appState.userEmail),
                      if (kyc) ...[
                        _ProfileRow(emoji: '🪪', label: 'PAN', value: _appState.panCard ?? ''),
                        _ProfileRow(emoji: '🆔', label: 'AADHAAR', value: _appState.aadhaarCard ?? ''),
                        if (_appState.gstNumber != null && _appState.gstNumber!.isNotEmpty)
                          _ProfileRow(emoji: '🏢', label: 'GST', value: _appState.gstNumber!),
                      ],
                      const SizedBox(height: 10),
                      // Edit Profile button
                      GoldGlassCard(
                        borderRadius: 14,
                        padding: const EdgeInsets.all(0),
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {},
                              child: Center(
                                child: Text(
                                  '✏️  Edit Profile',
                                  style: GoogleFonts.syne(
                                      color: AppColors.gold, fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Logout
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.red.withValues(alpha: 0.2)),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                _appState.logout();
                                Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
                              },
                              child: Center(
                                child: Text(
                                  '🚪  Logout',
                                  style: GoogleFonts.syne(
                                      color: AppColors.red, fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FloatingBottomNav(currentIndex: 2, onTap: _onNavTap),
          ),
        ],
      ),
    );
  }

  Widget _buildKycWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('⚠️', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Profile Incomplete: Complete KYC to start buying metals.',
                  style: GoogleFonts.dmSans(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GoldButton(
            text: 'Complete KYC Now',
            height: 40,
            fontSize: 13,
            onPressed: () => Navigator.pushNamed(context, '/kyc'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final kyc = _appState.isKycComplete;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.gold.withValues(alpha: 0.1), Colors.transparent],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 18),
          // Avatar
          _GlowingAvatar(),
          const SizedBox(height: 16),
          Text(_appState.userName.isEmpty ? 'Trader' : _appState.userName,
              style: GoogleFonts.syne(
                  color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(kyc ? 'Verified Member' : 'Basic Member',
              style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 14)),
          const SizedBox(height: 14),
          // KYC badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: kyc ? AppColors.green.withValues(alpha: 0.15) : AppColors.gold.withValues(alpha: 0.1),
              border: Border.all(color: kyc ? AppColors.green.withValues(alpha: 0.4) : AppColors.gold.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(kyc ? '✓' : '!', style: TextStyle(color: kyc ? AppColors.green : AppColors.gold, fontWeight: FontWeight.bold)),
                const SizedBox(width: 6),
                Text(
                  kyc ? 'KYC VERIFIED' : 'KYC PENDING',
                  style: GoogleFonts.dmSans(
                    color: kyc ? AppColors.green : AppColors.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowingAvatar extends StatefulWidget {
  @override
  State<_GlowingAvatar> createState() => _GlowingAvatarState();
}

class _GlowingAvatarState extends State<_GlowingAvatar> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.2, end: 0.5).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) => Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          gradient: AppColors.goldGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: _anim.value),
              blurRadius: 30,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Center(child: Text('👤', style: TextStyle(fontSize: 36))),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String emoji, label, value;

  const _ProfileRow({required this.emoji, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1)),
              const SizedBox(height: 2),
              Text(value,
                  style: GoogleFonts.dmSans(
                      color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
          const Spacer(),
          Text('›', style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5), fontSize: 18)),
        ],
      ),
    );
  }
}
