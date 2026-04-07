import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/colors.dart';
import '../../services/app_state.dart';
import '../../widgets/ui_components.dart';

/// Stage 2 — KYC Completion Screen
/// Shown when user tries to buy but hasn't completed full KYC.
class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  final _formKey = GlobalKey<FormState>();

  // Pre-filled from quick signup
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;

  // KYC fields
  final _panCtrl = TextEditingController();
  final _aadhaarCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  bool _photoUploaded = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final s = AppState.instance;
    _nameCtrl = TextEditingController(text: s.userName);
    _emailCtrl = TextEditingController(text: s.userEmail);
    _phoneCtrl = TextEditingController(text: s.userPhone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _panCtrl.dispose();
    _aadhaarCtrl.dispose();
    _gstCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    AppState.instance.completeKyc(
      pan: _panCtrl.text.trim(),
      aadhaar: _aadhaarCtrl.text.trim(),
      gst: _gstCtrl.text.trim(),
      photoPath: _photoUploaded ? 'mock_photo.jpg' : null,
    );
    // Pop back to buy screen
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            children: [
              // Back button
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0x12FFFFFF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0x1AFFFFFF)),
                      ),
                      child: const Center(child: Text('←', style: TextStyle(color: Colors.white, fontSize: 18))),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text('Complete KYC',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ⚠️ Warning Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.gold.withValues(alpha: 0.12), AppColors.gold.withValues(alpha: 0.05)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🔒', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Complete your profile to continue purchasing.',
                              style: GoogleFonts.syne(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text('PAN, Aadhaar & GST are required by SEBI/MCX regulations to execute trades.',
                              style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12, height: 1.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Step indicator (Step 2 active)
              _KycStepIndicator(),
              const SizedBox(height: 24),

              // ── Personal Details ─────────────────────────────────────
              _SectionLabel(text: '👤  Personal Details', done: true),
              const SizedBox(height: 12),

              _KycField(ctrl: _nameCtrl, hint: 'Full Name', required: true),
              const SizedBox(height: 12),
              _KycField(ctrl: _emailCtrl, hint: 'Email Address', kbd: TextInputType.emailAddress, required: true),
              const SizedBox(height: 12),
              _KycField(ctrl: _phoneCtrl, hint: 'Phone Number', kbd: TextInputType.phone, required: true),
              const SizedBox(height: 20),

              // ── KYC Documents ────────────────────────────────────────
              _SectionLabel(text: '🪪  KYC Documents'),
              const SizedBox(height: 12),

              _KycField(ctrl: _panCtrl, hint: 'PAN Card Number (e.g. ABCDE1234F)', required: true,
                  validator: (v) => v == null || v.trim().length < 10 ? 'Enter valid PAN' : null),
              const SizedBox(height: 12),
              _KycField(ctrl: _aadhaarCtrl, hint: 'Aadhaar Card Number (12 digits)', kbd: TextInputType.number, required: true,
                  validator: (v) => v == null || v.trim().length < 12 ? 'Enter valid Aadhaar' : null),
              const SizedBox(height: 12),
              _KycField(ctrl: _gstCtrl, hint: 'GST Number (optional)', required: false),
              const SizedBox(height: 20),

              // ── Photo Upload ─────────────────────────────────────────
              _SectionLabel(text: '📷  Profile Photo'),
              const SizedBox(height: 12),
              _PhotoUploadCard(
                uploaded: _photoUploaded,
                onTap: () => setState(() => _photoUploaded = !_photoUploaded),
              ),
              const SizedBox(height: 28),

              // Submit
              GoldButton(
                text: 'Complete Registration  ✓',
                isLoading: _loading,
                onPressed: _submit,
                height: 56,
                fontSize: 16,
              ),
              const SizedBox(height: 14),

              // Privacy note
              Center(
                child: Text(
                  '🔐  Your data is encrypted & secure',
                  style: GoogleFonts.dmSans(color: AppColors.textHint, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── KYC sub-widgets ───────────────────────────────────────────────────────────

class _KycStepIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _KycStep(number: '✓', label: 'Basic Info', done: true, active: false),
        Expanded(
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
            ),
          ),
        ),
        _KycStep(number: '2', label: 'KYC', done: false, active: true),
      ],
    );
  }
}

class _KycStep extends StatelessWidget {
  final String number, label;
  final bool done, active;
  const _KycStep({required this.number, required this.label, required this.done, required this.active});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: active || done ? AppColors.goldGradient : null,
            color: active || done ? null : const Color(0x1AFFFFFF),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(number,
                style: GoogleFonts.syne(
                    color: (active || done) ? const Color(0xFF0B0B0B) : AppColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: GoogleFonts.dmSans(
                color: active ? AppColors.gold : AppColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool done;
  const _SectionLabel({required this.text, this.done = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(text,
              style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
        ),
        if (done)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.green.withValues(alpha: 0.3)),
            ),
            child: Text('✓ Saved', style: GoogleFonts.dmSans(color: AppColors.green, fontSize: 10, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}

class _KycField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final TextInputType kbd;
  final bool required;
  final String? Function(String?)? validator;

  const _KycField({
    required this.ctrl,
    required this.hint,
    this.kbd = TextInputType.text,
    required this.required,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: kbd,
      style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        suffixText: required ? '*' : '',
        suffixStyle: const TextStyle(color: AppColors.gold),
      ),
      validator: validator ??
          (required
              ? (v) => v == null || v.trim().isEmpty ? 'Required' : null
              : null),
    );
  }
}

class _PhotoUploadCard extends StatelessWidget {
  final bool uploaded;
  final VoidCallback onTap;
  const _PhotoUploadCard({required this.uploaded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: uploaded ? AppColors.green.withValues(alpha: 0.08) : AppColors.glassGoldBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: uploaded ? AppColors.green.withValues(alpha: 0.4) : AppColors.glassGoldBorder,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(
              uploaded ? '✅' : '📷',
              style: const TextStyle(fontSize: 36),
            ),
            const SizedBox(height: 10),
            Text(
              uploaded ? 'Photo Uploaded!' : 'Upload Profile Photo',
              style: GoogleFonts.syne(
                  color: uploaded ? AppColors.green : AppColors.gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              uploaded ? 'Tap to change' : 'JPG, PNG · Max 5MB',
              style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
