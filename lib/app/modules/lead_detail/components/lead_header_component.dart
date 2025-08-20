// lib/app/modules/lead_detail/components/lead_header_component.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/modules/lead_detail/controllers/lead_detail_controller.dart';
import 'package:crm/app/services/theme_service.dart';

class LeadHeaderComponent extends GetView<LeadDetailController> {
  const LeadHeaderComponent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeService = ThemeService.to;
    return Obx(() {
      final lead = controller.lead;
      if (lead == null) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lead Name and Avatar
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 30,
                  backgroundColor: theme.colorScheme.primary.withAlpha(
                    (0.1 * 255).toInt(),
                  ),
                  child: Text(
                    _getInitials(lead.name ?? ''),
                    style: TextStyle(
                      fontSize: 18 * themeService.fontSizeFactor,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Name and Company
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.name ?? '',
                        style: TextStyle(
                          fontSize: 16 * themeService.fontSizeFactor,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 0),
                      Text(
                        '${lead.title ?? ''} at ${lead.company ?? ''}',
                        style: TextStyle(
                          fontSize: 12 * themeService.fontSizeFactor,
                          color: theme.colorScheme.onSurface.withAlpha(
                            (0.6 * 255).toInt(),
                          ),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Priority Badge
                _buildPriorityBadge(lead.priority ?? ''),
                const SizedBox(width: 8),
                // Status Change Button (minimalist)
                GestureDetector(
                  onTap: () => _showStatusChangeDialog(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(
                        (0.08 * 255).toInt(),
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: theme.colorScheme.primary.withAlpha(
                          (0.25 * 255).toInt(),
                        ),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.swap_horiz,
                          size: 12,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Status',
                          style: TextStyle(
                            fontSize: 10 * themeService.fontSizeFactor,
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 0),

            // Minimalist Info Row
            Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurface.withAlpha(
                    (0.6 * 255).toInt(),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  lead.phone ?? '',
                  style: TextStyle(
                    fontSize: 12 * themeService.fontSizeFactor,
                    color: theme.colorScheme.onSurface.withAlpha(
                      (0.7 * 255).toInt(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  Icons.email_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurface.withAlpha(
                    (0.6 * 255).toInt(),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    lead.email ?? '',
                    style: TextStyle(
                      fontSize: 12 * themeService.fontSizeFactor,
                      color: theme.colorScheme.onSurface.withAlpha(
                        (0.7 * 255).toInt(),
                      ),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            // Lead Value (compact)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withAlpha(
                  (0.08 * 255).toInt(),
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.secondary.withAlpha(
                    (0.25 * 255).toInt(),
                  ),
                  width: 1,
                ),
              ),
              child: Text(
                '${lead.valueCurrency ?? ''} ${_formatCurrency(lead.valueAmount ?? 0)}',
                style: TextStyle(
                  fontSize: 14 * themeService.fontSizeFactor,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoRow(IconData icon, String text, {VoidCallback? onTap}) {
    final theme = Get.theme;
    final themeService = ThemeService.to;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14 * themeService.fontSizeFactor,
                color: onTap != null
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withOpacity(0.7),
                decoration: onTap != null ? TextDecoration.underline : null,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityBadge(String priority) {
    final theme = Get.theme;
    final p = priority.toLowerCase();
    Color color;
    switch (p) {
      case 'urgent':
        color = theme.colorScheme.tertiary;
        break;
      case 'high':
        color = theme.colorScheme.error;
        break;
      case 'medium':
        color = theme.colorScheme.primary;
        break;
      case 'low':
        color = theme.colorScheme.outline;
        break;
      default:
        color = theme.colorScheme.outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        _capitalize(priority),
        style: TextStyle(
          fontSize: 12 * ThemeService.to.fontSizeFactor,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        tag,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[700],
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final words = name.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else if (words.isNotEmpty) {
      return words[0][0].toUpperCase();
    }
    return 'L';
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

  void _showStatusChangeDialog() {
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
                  color: isSelected ? Get.theme.colorScheme.primary : null,
                ),
              ),
              trailing: isSelected
                  ? Icon(
                      Icons.check_circle,
                      color: Get.theme.colorScheme.primary,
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
