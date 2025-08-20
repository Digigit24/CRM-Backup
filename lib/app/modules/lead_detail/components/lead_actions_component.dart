// lib/app/modules/lead_detail/components/lead_actions_component.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/modules/lead_detail/controllers/lead_detail_controller.dart';

class LeadActionsComponent extends GetView<LeadDetailController> {
  const LeadActionsComponent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final lead = controller.lead;
      if (lead == null) return const SizedBox.shrink();

      return Column(
        children: [
          // Primary Actions Row
          Row(
            children: [
              // Call Button
              Expanded(
                child: _buildActionButton(
                  icon: Icons.phone,
                  label: 'Call',
                  color: Colors.green,
                  onPressed: controller.makeCall,
                ),
              ),
              const SizedBox(width: 12),
              // Message Button
              Expanded(
                child: _buildActionButton(
                  icon: Icons.message,
                  label: 'Message',
                  color: Colors.blue,
                  onPressed: controller.sendSMS,
                ),
              ),
              const SizedBox(width: 12),
              // Email Button
              Expanded(
                child: _buildActionButton(
                  icon: Icons.email,
                  label: 'Email',
                  color: Colors.orange,
                  onPressed: controller.sendEmail,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Status Change Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showStatusChangeDialog(context),
              icon: controller.isUpdatingStatus
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.swap_horiz),
              label: Text(
                controller.isUpdatingStatus
                    ? 'Updating Status...'
                    : 'Change Status',
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: BorderSide(color: Theme.of(context).primaryColor),
                foregroundColor: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 2,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showStatusChangeDialog(BuildContext context) {
    // Mock lead statuses - in real app, these would come from a repository
    final statuses = [
      {'id': 1, 'name': 'New', 'color': '#64748B'},
      {'id': 2, 'name': 'Contacted', 'color': '#3B82F6'},
      {'id': 3, 'name': 'Qualified', 'color': '#14B8A6'},
      {'id': 4, 'name': 'Won', 'color': '#22C55E'},
      {'id': 5, 'name': 'Lost', 'color': '#EF4444'},
    ];

    Get.dialog(
      AlertDialog(
        title: const Text('Change Lead Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statuses.map((status) {
            final isSelected = status['id'] == controller.lead?.statusId;
            final color = _parseColor(status['color'] as String);

            return ListTile(
              dense: true,
              leading: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              title: Text(
                status['name'] as String,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Theme.of(context).primaryColor : null,
                ),
              ),
              trailing: isSelected
                  ? Icon(
                      Icons.check_circle,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    )
                  : null,
              onTap: isSelected
                  ? null
                  : () {
                      Get.back();
                      controller.updateLeadStatus(status['id'] as int);
                    },
            );
          }).toList(),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        ],
      ),
    );
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }
}
