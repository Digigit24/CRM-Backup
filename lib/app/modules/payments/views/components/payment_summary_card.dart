// lib/app/modules/payments/views/components/payment_summary_card.dart

import 'package:flutter/material.dart';
import 'package:crm/app/services/theme_service.dart';

class PaymentSummaryCard extends StatelessWidget {
  final double totalIncoming;
  final double totalOutgoing;
  final double netAmount;
  final int totalCount;
  final int pendingCount;
  final int clearedCount; // UPDATED from completedCount
  final int failedCount;
  final VoidCallback? onTapIncoming;
  final VoidCallback? onTapOutgoing;
  final VoidCallback? onTapPending;
  final VoidCallback? onTapCleared; // UPDATED from onTapCompleted
  final VoidCallback? onTapFailed;

  const PaymentSummaryCard({
    super.key,
    required this.totalIncoming,
    required this.totalOutgoing,
    required this.netAmount,
    required this.totalCount,
    required this.pendingCount,
    required this.clearedCount, // UPDATED
    required this.failedCount,
    this.onTapIncoming,
    this.onTapOutgoing,
    this.onTapPending,
    this.onTapCleared, // UPDATED
    this.onTapFailed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.to.isDarkMode;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: ThemeService.to.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Payment Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Net Amount
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: netAmount >= 0
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: netAmount >= 0
                    ? Colors.green.withOpacity(0.3)
                    : Colors.red.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  netAmount >= 0 ? Icons.trending_up : Icons.trending_down,
                  color: netAmount >= 0 ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Net Amount',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  '₹${netAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: netAmount >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Income/Expense Row
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.arrow_downward,
                  label: 'Income',
                  value: '₹${totalIncoming.toStringAsFixed(2)}',
                  color: Colors.green,
                  onTap: onTapIncoming,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.arrow_upward,
                  label: 'Expense',
                  value: '₹${totalOutgoing.toStringAsFixed(2)}',
                  color: Colors.red,
                  onTap: onTapOutgoing,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Status Counts Row
          Row(
            children: [
              Expanded(
                child: _buildCountItem(
                  icon: Icons.schedule,
                  label: 'Pending',
                  count: pendingCount,
                  color: Colors.orange,
                  onTap: onTapPending,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCountItem(
                  icon: Icons.check_circle,
                  label: 'Cleared', // UPDATED
                  count: clearedCount, // UPDATED
                  color: Colors.green,
                  onTap: onTapCleared, // UPDATED
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCountItem(
                  icon: Icons.error,
                  label: 'Failed',
                  count: failedCount,
                  color: Colors.red,
                  onTap: onTapFailed,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Total Count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: ThemeService.to.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 16,
                  color: ThemeService.to.primaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  'Total: $totalCount payments',
                  style: TextStyle(
                    color: ThemeService.to.primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required VoidCallback? onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountItem({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
    required VoidCallback? onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 4),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white60 : Colors.black45,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
