import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/colors.dart';
import '../../services/app_state.dart';
import '../../widgets/floating_bottom_nav.dart';
import '../../widgets/ui_components.dart';

class BuyScreen extends StatefulWidget {
  const BuyScreen({super.key});

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  final _appState = AppState.instance;
  final _triggerCtrl = TextEditingController();
  String? _triggerHint;
  bool _showLimitModal = false;
  double _limitOrderAmt = 0;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChange);
    _triggerCtrl.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _selectMetal(String metal) {
    _appState.selectMetal(metal);
  }

  void _changeQty(int delta) {
    _appState.setQty(_appState.qty + delta);
  }

  void _setQtyFromSlider(double val) {
    _appState.setQty(val.round());
  }

  void _updateTrigger(String val) {
    final n = double.tryParse(val);
    if (n != null) {
      setState(() => _triggerHint = '🔔 Auto buy will trigger at ${_appState.formatINR(n)}');
    } else {
      setState(() => _triggerHint = null);
    }
  }

  void _confirmBuy() {
    if (!_appState.isKycComplete) {
      Navigator.pushNamed(context, '/kyc');
      return;
    }

    final total = _appState.totalAmount;
    if (total > AppState.purchaseLimit) {
      setState(() {
        _limitOrderAmt = total;
        _showLimitModal = true;
      });
      return;
    }
    // Save order data and navigate to success
    _appState.lastOrderMetal = _appState.selectedMetal;
    _appState.lastOrderQty = _appState.qty;
    _appState.lastOrderPrice = _appState.currentPrice;
    Navigator.pushNamed(context, '/success');
  }

  @override
  Widget build(BuildContext context) {
    final metal = _appState.selectedMetal;
    final price = _appState.currentPrice;
    final change = _appState.currentChange;
    final isUp = change >= 0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
              children: [
                // Header with back
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0x12FFFFFF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0x1AFFFFFF)),
                        ),
                        child: const Center(
                          child: Text('←', style: TextStyle(color: Colors.white, fontSize: 18)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('Place Order',
                        style: GoogleFonts.syne(
                            color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 26),

                // Metal selector
                GlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    children: [
                      _MetalButton(
                        label: '🥇  Gold',
                        isSelected: metal == 'gold',
                        isGold: true,
                        onTap: () => _selectMetal('gold'),
                      ),
                      _MetalButton(
                        label: '🥈  Silver',
                        isSelected: metal == 'silver',
                        isGold: false,
                        onTap: () => _selectMetal('silver'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Live price card
                GoldGlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'LIVE ${metal.toUpperCase()} PRICE',
                        style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 6),
                      ShaderMask(
                        shaderCallback: (b) => AppColors.goldGradient.createShader(b),
                        child: Text(
                          _appState.formatINR(price),
                          style: GoogleFonts.syne(
                              color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${isUp ? '▲' : '▼'} ${_appState.formatINR(change.abs())} today',
                        style: GoogleFonts.dmSans(
                            color: isUp ? AppColors.green : AppColors.red,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Quantity stepper
                GlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('QUANTITY (GRAMS)',
                          style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1.5)),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _StepperButton(
                            label: '−',
                            isPlus: false,
                            onTap: () => _changeQty(-1),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                '${_appState.qty}g',
                                style: GoogleFonts.syne(
                                    color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          _StepperButton(
                            label: '+',
                            isPlus: true,
                            onTap: () => _changeQty(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                        ),
                        child: Slider(
                          value: _appState.qty.toDouble(),
                          min: 1,
                          max: 100,
                          onChanged: _setQtyFromSlider,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Trigger price
                GlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('⚡ AUTO BUY TRIGGER PRICE',
                          style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1.5)),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _triggerCtrl,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 15),
                        decoration: const InputDecoration(hintText: 'e.g. ₹1,56,000'),
                        onChanged: _updateTrigger,
                      ),
                      if (_triggerHint != null) ...[
                        const SizedBox(height: 8),
                        Text(_triggerHint!,
                            style: GoogleFonts.dmSans(color: AppColors.gold, fontSize: 12)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Summary
                GoldGlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _SummaryRow(label: 'Price per gram', value: _appState.formatINR(price)),
                      _SummaryRow(label: 'Quantity', value: '${_appState.qty}g'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: AppColors.glassGoldBorder, height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Amount',
                              style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                          ShaderMask(
                            shaderCallback: (b) => AppColors.goldGradient.createShader(b),
                            child: Text(
                              _appState.formatINR(_appState.totalAmount),
                              style: GoogleFonts.syne(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                GoldButton(text: 'Confirm Buy Order →', onPressed: _confirmBuy, height: 56, fontSize: 17),
              ],
            ),
          ),

          // Floating bottom nav
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FloatingBottomNav(currentIndex: 1, onTap: (i) {
              if (i == 0) Navigator.pushReplacementNamed(context, '/home');
              if (i == 2) Navigator.pushNamed(context, '/profile');
            }),
          ),

          // Limit exceeded modal
          if (_showLimitModal)
            _buildLimitModal(),
        ],
      ),
    );
  }

  Widget _buildLimitModal() {
    return AnimatedOpacity(
      opacity: _showLimitModal ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: GestureDetector(
        onTap: () => setState(() => _showLimitModal = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.75),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(32),
                constraints: const BoxConstraints(maxWidth: 340),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1a0505), Color(0xFF2a0808)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
                  boxShadow: [
                    BoxShadow(color: AppColors.red.withValues(alpha: 0.2), blurRadius: 40),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⚠️', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 16),
                    Text('Purchase Limit Exceeded',
                        style: GoogleFonts.syne(color: AppColors.red, fontSize: 20, fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 14, height: 1.6),
                        children: [
                          const TextSpan(text: 'Admin limit is '),
                          TextSpan(
                            text: '₹80,00,000',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                          const TextSpan(text: '. Your order of '),
                          TextSpan(
                            text: _appState.formatINR(_limitOrderAmt),
                            style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                          ),
                          const TextSpan(text: ' exceeds this limit. Please reduce order amount.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(() => _showLimitModal = false),
                            child: Center(
                              child: Text('Adjust Order',
                                  style: GoogleFonts.syne(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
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
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _MetalButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isGold;
  final VoidCallback onTap;

  const _MetalButton({required this.label, required this.isSelected, required this.isGold, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: isSelected
                ? (isGold ? AppColors.goldGradient : AppColors.silverGradient)
                : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.syne(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isSelected ? const Color(0xFF0B0B0B) : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final String label;
  final bool isPlus;
  final VoidCallback onTap;

  const _StepperButton({required this.label, required this.isPlus, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: isPlus ? AppColors.goldGradient : null,
          color: isPlus ? null : const Color(0x12FFFFFF),
          borderRadius: BorderRadius.circular(12),
          border: isPlus ? null : Border.all(color: const Color(0x1AFFFFFF)),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.syne(
              color: isPlus ? const Color(0xFF0B0B0B) : Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 14)),
          Text(value, style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
