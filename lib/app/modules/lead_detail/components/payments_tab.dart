// lib/app/modules/lead_detail/components/payments_tab.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/modules/lead_detail/controllers/lead_detail_controller.dart';
import 'package:crm/app/data/models/payment_model.dart';
import 'package:intl/intl.dart';

class PaymentsTab extends GetView<LeadDetailController> {
  const PaymentsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final payments = controller.payments;
      final summary = controller.paymentSummary;

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Payment Summary Card
            if (summary != null) ...[
              _buildPaymentSummaryCard(summary),
              const SizedBox(height: 20),
            ],

            // Payments List
            if (payments.isEmpty)
              _buildEmptyState()
            else
              ..._buildPaymentsList(payments),
          ],
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.payment, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No payments yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Record your first payment to get started',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryCard(PaymentSummary summary) {
    final lead = controller.lead!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.blue.shade100],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: Colors.blue.shade700,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Payment Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Summary Stats
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Total Incoming',
                  '${lead.valueCurrency} ${_formatCurrency(summary.totalIncoming)}',
                  Colors.green,
                  Icons.arrow_downward,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryItem(
                  'Total Outgoing',
                  '${lead.valueCurrency} ${_formatCurrency(summary.totalOutgoing)}',
                  Colors.red,
                  Icons.arrow_upward,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const SizedBox(height: 20),

          // Net Amount
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: summary.netAmount >= 0
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: summary.netAmount >= 0
                    ? Colors.green.shade200
                    : Colors.red.shade200,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  summary.netAmount >= 0
                      ? Icons.trending_up
                      : Icons.trending_down,
                  color: summary.netAmount >= 0
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Net Amount: ${lead.valueCurrency} ${_formatCurrency(summary.netAmount)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: summary.netAmount >= 0
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPaymentsList(List<PaymentModel> payments) {
    // Group payments by month
    final groupedPayments = <String, List<PaymentModel>>{};
    for (final payment in payments) {
      final monthKey = DateFormat('yyyy-MM').format(payment.date);
      groupedPayments[monthKey] = (groupedPayments[monthKey] ?? [])
        ..add(payment);
    }

    final widgets = <Widget>[];

    for (final entry in groupedPayments.entries) {
      final monthDate = DateTime.parse('${entry.key}-01');
      final monthLabel = DateFormat('MMMM yyyy').format(monthDate);

      widgets.add(_buildMonthHeader(monthLabel, entry.value));
      widgets.addAll(entry.value.map((payment) => _buildPaymentCard(payment)));
      widgets.add(const SizedBox(height: 12));
    }

    return widgets;
  }

  Widget _buildMonthHeader(String monthLabel, List<PaymentModel> payments) {
    final incoming = payments
        .where((p) => p.type == PaymentModel.typeIncoming)
        .fold<double>(0, (sum, p) => sum + p.amount);
    final outgoing = payments
        .where((p) => p.type == PaymentModel.typeOutgoing)
        .fold<double>(0, (sum, p) => sum + p.amount);
    final net = incoming - outgoing;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Text(
            monthLabel,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          Text(
            'Net: ${controller.lead!.valueCurrency} ${_formatCurrency(net)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: net >= 0 ? Colors.green[700] : Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(PaymentModel payment) {
    final isIncoming = payment.type == PaymentModel.typeIncoming;
    final typeColor = isIncoming ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Payment Header
          Row(
            children: [
              // Type indicator
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isIncoming ? Icons.arrow_downward : Icons.arrow_upward,
                  size: 16,
                  color: typeColor[700],
                ),
              ),
              const SizedBox(width: 12),

              // Amount and type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${payment.currency} ${_formatCurrency(payment.amount)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: typeColor[700],
                      ),
                    ),
                    Text(
                      payment.typeDisplayName,
                      style: TextStyle(
                        fontSize: 12,
                        color: typeColor[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Status badge
              _buildStatusBadge(payment.statusDisplayName, payment.statusColor),
            ],
          ),

          const SizedBox(height: 12),

          // Payment details
          _buildDetailRow('Method', payment.methodDisplayName, Icons.payment),

          _buildDetailRow(
            'Date',
            DateFormat('MMM dd, yyyy at hh:mm a').format(payment.date),
            Icons.schedule,
          ),

          if (payment.referenceNo != null) ...[
            _buildDetailRow('Reference', payment.referenceNo!, Icons.receipt),
          ],

          if (payment.notes != null && payment.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                payment.notes!,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],

          // Status update button for pending payments
          if (payment.status == PaymentModel.statusPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => controller.updatePaymentStatus(
                      payment.id,
                      PaymentModel.statusCleared,
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Mark as Cleared'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green[700],
                      side: BorderSide(color: Colors.green[300]!),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => controller.updatePaymentStatus(
                      payment.id,
                      PaymentModel.statusFailed,
                    ),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Mark as Failed'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[700],
                      side: BorderSide(color: Colors.red[300]!),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String statusDisplayName, String statusColorHex) {
    final color = Color(
      int.parse(statusColorHex.substring(1, 7), radix: 16) + 0xFF000000,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        statusDisplayName,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[500]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toStringAsFixed(0);
    }
  }
}
