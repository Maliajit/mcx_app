import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/colors.dart';
import '../../services/app_state.dart';
import '../../widgets/floating_bottom_nav.dart';
import '../../widgets/ui_components.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _appState = AppState.instance;
  late List<double> _chartBars;
  final _rand = Random();

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChange);
    _generateChart();
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _generateChart() {
    _chartBars = List.generate(24, (_) => 20 + _rand.nextDouble() * 44);
  }

  void _onNavTap(int index) {
    if (index == 1) Navigator.pushNamed(context, '/buy');
    if (index == 2) Navigator.pushNamed(context, '/profile');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Scrollable content
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              children: [
                _buildHeader(),
                const SizedBox(height: 28),
                _buildPriceCards(),
                const SizedBox(height: 22),
                _buildChart(),
                const SizedBox(height: 20),
                _buildHoldings(),
                const SizedBox(height: 20),
                _buildQuickBuy(),
              ],
            ),
          ),
          // Floating bottom nav
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FloatingBottomNav(currentIndex: 0, onTap: _onNavTap),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good Morning 👋',
                  style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 13, letterSpacing: 0.5)),
              const SizedBox(height: 4),
              Text(_appState.userName.isEmpty ? 'Hello, Trader' : 'Hello, ${_appState.userName}',
                  style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              // MCX Market Open badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  border: Border.all(color: AppColors.green.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PulsingDot(),
                    const SizedBox(width: 6),
                    Text('MCX Market Open',
                        style: GoogleFonts.dmSans(
                            color: AppColors.green, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Avatar button
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/profile'),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: AppColors.gold.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 4)),
              ],
            ),
            child: const Center(child: Text('👤', style: TextStyle(fontSize: 20))),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceCards() {
    return Row(
      children: [
        Expanded(child: _buildGoldCard()),
        const SizedBox(width: 14),
        Expanded(child: _buildSilverCard()),
      ],
    );
  }

  Widget _buildGoldCard() {
    final price = _appState.goldPrice;
    final change = _appState.goldChange;
    final isUp = change >= 0;
    return GestureDetector(
      onTap: () {
        _appState.selectMetal('gold');
        Navigator.pushNamed(context, '/buy');
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: AppColors.goldCardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.goldCardBorder),
            boxShadow: [
              BoxShadow(color: AppColors.gold.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🥇', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 6),
              Text('GOLD', style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 10, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              _AnimatedPrice(price: price, isGold: true),
              const SizedBox(height: 6),
              Text(
                '${isUp ? '▲' : '▼'} ${_appState.formatINR(change.abs())}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  color: isUp ? AppColors.green : AppColors.red,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSilverCard() {
    final price = _appState.silverPrice;
    final change = _appState.silverChange;
    final isUp = change >= 0;
    return GestureDetector(
      onTap: () {
        _appState.selectMetal('silver');
        Navigator.pushNamed(context, '/buy');
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: AppColors.silverCardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.silverCardBorder),
            boxShadow: [
              BoxShadow(color: AppColors.silver.withValues(alpha: 0.12), blurRadius: 20, offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🥈', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 6),
              Text('SILVER', style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 10, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              _AnimatedPrice(price: price, isGold: false),
              const SizedBox(height: 6),
              Text(
                '${isUp ? '▲' : '▼'} ${_appState.formatINR(change.abs())}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  color: isUp ? AppColors.green : AppColors.red,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChart() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text('24H Movement',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text('Gold', style: GoogleFonts.dmSans(color: AppColors.gold, fontSize: 11)),
                  const SizedBox(width: 10),
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.silver, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text('Silver', style: GoogleFonts.dmSans(color: AppColors.silver, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Bar chart
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_chartBars.length, (i) {
                final isLast = i == _chartBars.length - 1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Container(
                      height: _chartBars[i],
                      decoration: BoxDecoration(
                        color: isLast ? AppColors.gold : AppColors.gold.withValues(alpha: 0.28),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['00:00', '06:00', '12:00', '18:00', 'Now']
                .map((t) => Text(t,
                    style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.textMuted.withValues(alpha: 0.6))))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHoldings() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Your Holdings',
                  style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
              Text('View All →',
                  style: GoogleFonts.dmSans(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          _HoldingRow(emoji: '🥇', name: 'Gold', qty: '5g', value: '₹8,00,000', change: '+2.1%', isUp: true),
          _HoldingRow(emoji: '🥈', name: 'Silver', qty: '50g', value: '₹46,00,000', change: '+0.8%', isUp: true, isLast: true),
        ],
      ),
    );
  }

  Widget _buildQuickBuy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Buy',
            style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: GoldButton(
                text: 'Buy Gold',
                height: 72,
                leading: const Text('🥇', style: TextStyle(fontSize: 26)),
                onPressed: () {
                  _appState.selectMetal('gold');
                  Navigator.pushNamed(context, '/buy');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SilverButton(
                text: 'Buy Silver',
                height: 72,
                leading: const Text('🥈', style: TextStyle(fontSize: 26)),
                onPressed: () {
                  _appState.selectMetal('silver');
                  Navigator.pushNamed(context, '/buy');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: AppColors.green.withValues(alpha: 0.3 + _ctrl.value * 0.7),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _HoldingRow extends StatelessWidget {
  final String emoji, name, qty, value, change;
  final bool isUp;
  final bool isLast;

  const _HoldingRow({
    required this.emoji,
    required this.name,
    required this.qty,
    required this.value,
    required this.change,
    required this.isUp,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0x0DFFFFFF))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$emoji $name',
                  style: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(qty, style: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value,
                  style: GoogleFonts.syne(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(change,
                  style: GoogleFonts.dmSans(
                      color: isUp ? AppColors.green : AppColors.red, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedPrice extends StatefulWidget {
  final double price;
  final bool isGold;

  const _AnimatedPrice({required this.price, required this.isGold});

  @override
  State<_AnimatedPrice> createState() => _AnimatedPriceState();
}

class _AnimatedPriceState extends State<_AnimatedPrice>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  double _currentPrice = 0;
  double _targetPrice = 0;

  @override
  void initState() {
    super.initState();
    _currentPrice = widget.price;
    _targetPrice = widget.price;
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _anim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(_AnimatedPrice old) {
    super.didUpdateWidget(old);
    if (old.price != widget.price) {
      final start = _currentPrice;
      _targetPrice = widget.price;
      _anim = Tween<double>(begin: start, end: _targetPrice)
          .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _fmt(double n) => AppState.instance.formatINR(n);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) {
        _currentPrice = _anim.value;
        return ShaderMask(
          shaderCallback: (b) =>
              (widget.isGold ? AppColors.goldGradient : AppColors.silverGradient).createShader(b),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _fmt(_currentPrice),
              style: GoogleFonts.syne(
                  fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, height: 1.2),
            ),
          ),
        );
      },
    );
  }
}
