// lib/app/modules/lead_detail/components/lead_details_tab.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/modules/lead_detail/controllers/lead_detail_controller.dart';
import 'package:intl/intl.dart';

class LeadDetailsTab extends GetView<LeadDetailController> {
  const LeadDetailsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final lead = controller.lead;
      if (lead == null) return const SizedBox.shrink();

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Stats Cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Tasks',
                    value: controller.tasks.length.toString(),
                    subtitle:
                        '${controller.tasks.where((t) => t.isOverdue).length} overdue',
                    icon: Icons.task_alt,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Activities',
                    value: controller.activities.length.toString(),
                    subtitle: 'Total logged',
                    icon: Icons.timeline,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Payments',
                    value:
                        controller.paymentSummary?.totalPayments.toString() ??
                        '0',
                    subtitle: 'Total records',
                    icon: Icons.payment,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Net Amount',
                    value: _formatCurrency(
                      controller.paymentSummary?.netAmount ?? 0,
                    ),
                    subtitle: lead.valueCurrency,
                    icon: Icons.account_balance_wallet,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Lead Information Section
            _buildSection(
              title: 'Lead Information',
              child: Column(
                children: [
                  _buildDetailRow('Full Name', lead.name ?? ''),
                  _buildDetailRow('Email', lead.email ?? ''),
                  _buildDetailRow('Phone', lead.phone ?? ''),
                  _buildDetailRow('Company', lead.company ?? ''),
                  _buildDetailRow('Title', lead.title ?? ''),
                  _buildDetailRow('Priority', _capitalize(lead.priority)),
                  _buildDetailRow('Assigned To', lead.ownerUserId ?? ''),
                  _buildDetailRow(
                    'Created',
                    lead.createdAt != null
                        ? DateFormat(
                            'MMM dd, yyyy at hh:mm a',
                          ).format(lead.createdAt!)
                        : '',
                  ),
                  if (lead.lastContactedAt != null)
                    _buildDetailRow(
                      'Last Contact',
                      DateFormat(
                        'MMM dd, yyyy at hh:mm a',
                      ).format(lead.lastContactedAt!),
                    ),
                  if (lead.nextFollowUpAt != null)
                    _buildDetailRow(
                      'Next Follow Up',
                      DateFormat(
                        'MMM dd, yyyy at hh:mm a',
                      ).format(lead.nextFollowUpAt!),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Notes Section
            if (lead.notes != null && lead.notes!.isNotEmpty) ...[
              _buildSection(
                title: 'Notes',
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Text(
                    lead.notes!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Payment Summary Section
            if (controller.paymentSummary != null) ...[
              _buildSection(
                title: 'Payment Summary',
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.green.shade50, Colors.green.shade100],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Incoming',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.green.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${lead.valueCurrency} ${_formatCurrency(controller.paymentSummary!.totalIncoming)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Total Outgoing',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${lead.valueCurrency} ${_formatCurrency(controller.paymentSummary!.totalOutgoing)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(color: Colors.green.shade200),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Net Amount: ',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${lead.valueCurrency} ${_formatCurrency(controller.paymentSummary!.netAmount)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: controller.paymentSummary!.netAmount >= 0
                                  ? Colors.green[700]
                                  : Colors.red[700],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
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

  String _capitalize(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1);
  }
}
