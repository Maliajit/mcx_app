import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/colors.dart';
import '../../services/app_state.dart';
import '../../widgets/ui_components.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
    _scaleAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut),
    );
    _glowCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.2, end: 0.5).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;
    final metal = appState.lastOrderMetal ?? 'gold';
    final qty = appState.lastOrderQty ?? 1;
    final price = appState.lastOrderPrice ?? appState.currentPrice;
    final total = price * qty;

    final now = DateTime.now();
    final orderId = '#MCX${now.millisecondsSinceEpoch % 100000}';
    final dateStr = '${now.day}/${now.month}/${now.year}';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated green circle
                ScaleTransition(
                  scale: _scaleAnim,
                  child: AnimatedBuilder(
                    animation: _glowAnim,
                    builder: (_, _) => Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: AppColors.successGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.green.withValues(alpha: _glowAnim.value),
                            blurRadius: 40,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '✓',
                          style: GoogleFonts.syne(
                              color: Colors.white, fontSize: 44, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text('Order Confirmed!',
                    style: GoogleFonts.syne(
                        color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Your purchase is being processed',
                    style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 14)),
                const SizedBox(height: 32),

                // Order details card
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _DetailRow(label: 'Metal', value: metal == 'gold' ? '🥇 Gold' : '🥈 Silver', isLast: false),
                      _DetailRow(label: 'Quantity', value: '${qty}g', isLast: false),
                      _DetailRow(label: 'Price / g', value: appState.formatINR(price), isLast: false),
                      _DetailRow(label: 'Total', value: appState.formatINR(total), isBold: true, isGold: true, isLast: false),
                      _DetailRow(label: 'Order ID', value: orderId, isLast: false),
                      _DetailRow(label: 'Date', value: dateStr, isLast: false),
                      _DetailRow(label: 'Status', value: 'Processing', statusColor: AppColors.gold, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                GoldButton(text: '← Back to Dashboard', onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
                }, height: 54),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  final bool isBold;
  final bool isGold;
  final Color? statusColor;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.isLast,
    this.isBold = false,
    this.isGold = false,
    this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget valueWidget;
    if (isGold) {
      valueWidget = ShaderMask(
        shaderCallback: (b) => AppColors.goldGradient.createShader(b),
        child: Text(
          value,
          style: GoogleFonts.syne(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
        ),
      );
    } else {
      valueWidget = Text(
        value,
        style: GoogleFonts.dmSans(
          color: statusColor ?? AppColors.textPrimary,
          fontSize: 14,
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: isLast
          ? null
          : const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x0DFFFFFF)))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 14)),
          valueWidget,
        ],
      ),
    );
  }
}
