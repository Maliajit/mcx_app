import 'package:flutter/material.dart';
import '../core/constants/colors.dart';
import '../models/metal_price_model.dart';

class PriceCard extends StatelessWidget {
  final MetalPriceModel metal;
  final VoidCallback? onTap;

  const PriceCard({
    super.key,
    required this.metal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final changeColor = metal.isPositive ? AppColors.green : AppColors.red;
    final changeIcon = metal.isPositive ? Icons.arrow_upward : Icons.arrow_downward;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metal.symbol,
                      style: const TextStyle(
                          color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                    ),
                    Text(
                      metal.name,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: changeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(changeIcon, color: changeColor, size: 12),
                      const SizedBox(width: 2),
                      Text(
                        '${metal.changePercent.abs().toStringAsFixed(2)}%',
                        style: TextStyle(color: changeColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '₹${metal.currentPrice.toStringAsFixed(2)}',
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text('per ${metal.unit}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildHighLow('H', metal.high, AppColors.green),
                const SizedBox(width: 16),
                _buildHighLow('L', metal.low, AppColors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighLow(String label, double value, Color color) {
    return Row(
      children: [
        Text('$label: ', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        Text('₹${value.toStringAsFixed(2)}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }
}
