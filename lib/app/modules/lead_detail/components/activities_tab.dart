// lib/app/modules/lead_detail/components/activities_tab.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/modules/lead_detail/controllers/lead_detail_controller.dart';
import 'package:crm/app/data/models/lead_activity_model.dart';
import 'package:intl/intl.dart';

class ActivitiesTab extends GetView<LeadDetailController> {
  const ActivitiesTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activities = controller.activities;

      if (activities.isEmpty) {
        return _buildEmptyState();
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Activity Summary
            if (controller.activitySummary != null) ...[
              _buildActivitySummary(),
              const SizedBox(height: 10),
            ],

            // Timeline
            _buildTimeline(activities),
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
          Icon(Icons.timeline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No activities yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start engaging with this lead to see activity',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySummary() {
    final summary = controller.activitySummary!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_outlined, size: 20, color: Colors.blue[600]),
              const SizedBox(width: 8),
              const Text(
                'Activity Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Activity type counts
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: summary.activityCounts.entries
                .where((entry) => entry.value > 0)
                .map((entry) => _buildActivityTypeChip(entry.key, entry.value))
                .toList(),
          ),

          if (summary.lastActivityDate != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  'Last activity: ${_getRelativeTime(summary.lastActivityDate!)}',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActivityTypeChip(String type, int count) {
    final color = _colorForType(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_iconForType(type), size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            '${_displayNameForType(type)} ($count)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(List<LeadActivityModel> activities) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Timeline',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),

        // Group activities by date
        ...activities
            .fold<Map<String, List<LeadActivityModel>>>({}, (map, activity) {
              final dateKey = DateFormat(
                'yyyy-MM-dd',
              ).format(activity.createdAt);
              map[dateKey] = (map[dateKey] ?? [])..add(activity);
              return map;
            })
            .entries
            .map((entry) => _buildDateGroup(entry.key, entry.value))
            .toList(),
      ],
    );
  }

  Widget _buildDateGroup(String dateKey, List<LeadActivityModel> activities) {
    final date = DateTime.parse(dateKey);
    final isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) == dateKey;
    final isYesterday =
        DateFormat(
          'yyyy-MM-dd',
        ).format(DateTime.now().subtract(const Duration(days: 1))) ==
        dateKey;

    String dateLabel;
    if (isToday) {
      dateLabel = 'Today';
    } else if (isYesterday) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = DateFormat('MMM dd, yyyy').format(date);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date Header
        Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            dateLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),

        // Activities for this date
        ...activities.map((activity) => _buildActivityItem(activity)),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildActivityItem(LeadActivityModel activity) {
    final color = _colorForType(activity.activityType);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Icon(
                  _iconForType(activity.activityType),
                  size: 16,
                  color: color[700],
                ),
              ),
              Container(width: 2, height: 20, color: Colors.grey.shade200),
            ],
          ),

          const SizedBox(width: 16),

          // Activity content
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Activity header
                  Row(
                    children: [
                      Text(
                        _displayNameForType(activity.activityType),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        DateFormat('hh:mm a').format(activity.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),

                  // Activity content
                  if (activity.content.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      activity.content,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                  ],

                  // Activity-specific metadata
                  ..._buildActivityMetadata(activity),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActivityMetadata(LeadActivityModel activity) {
    final widgets = <Widget>[];

    switch (activity.activityType) {
      case LeadActivityModel.typeCall:
        // Show direction and duration if available
        final dir = activity.direction;
        final dur = activity.durationMin != null
            ? '${activity.durationMin} min'
            : null;
        if (dir != null || dur != null) {
          widgets.add(const SizedBox(height: 6));
          widgets.add(
            _buildMetadataChip(
              dir != null
                  ? '${dir[0].toUpperCase()}${dir.substring(1)} Call'
                  : 'Call',
              dur,
              Icons.call,
              Colors.green,
            ),
          );
        }
        break;

      case LeadActivityModel.typeEmail:
        final subject = activity.subject;
        final to = activity.to;
        if (subject != null || to != null) {
          widgets.add(const SizedBox(height: 6));
          widgets.add(
            _buildMetadataChip(
              subject != null ? 'Subject: $subject' : 'Email',
              to,
              Icons.email,
              Colors.orange,
            ),
          );
        }
        break;

      case LeadActivityModel.typeMeeting:
        final dur = activity.durationMin != null
            ? '${activity.durationMin} min'
            : null;
        widgets.add(const SizedBox(height: 6));
        widgets.add(
          _buildMetadataChip('Meeting', dur, Icons.videocam, Colors.purple),
        );
        break;

      case LeadActivityModel.typeNote:
        // Notes already shown in content
        break;

      case LeadActivityModel.typeWhatsapp:
        widgets.add(const SizedBox(height: 6));
        widgets.add(
          _buildMetadataChip('WhatsApp', activity.to, Icons.chat, Colors.teal),
        );
        break;

      case LeadActivityModel.typeSms:
        widgets.add(const SizedBox(height: 6));
        widgets.add(
          _buildMetadataChip('SMS', activity.to, Icons.sms, Colors.blue),
        );
        break;

      case LeadActivityModel.typeStatusChange:
        // No structured meta helpers; rely on content
        break;

      default:
        break;
    }

    return widgets;
  }

  Widget _buildMetadataChip(
    String title,
    String? subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                if (subtitle != null)
                  Text(subtitle, style: TextStyle(fontSize: 10, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  MaterialColor _colorForType(String type) {
    switch (type) {
      case LeadActivityModel.typeCall:
        return Colors.green;
      case LeadActivityModel.typeEmail:
        return Colors.orange;
      case LeadActivityModel.typeSms:
        return Colors.blue;
      case LeadActivityModel.typeWhatsapp:
        return Colors.teal;
      case LeadActivityModel.typeMeeting:
        return Colors.purple;
      case LeadActivityModel.typeNote:
        return Colors.grey;
      case LeadActivityModel.typeFollowUp:
        return Colors.indigo;
      case LeadActivityModel.typeStatusChange:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case LeadActivityModel.typeCall:
        return Icons.call;
      case LeadActivityModel.typeEmail:
        return Icons.email;
      case LeadActivityModel.typeSms:
        return Icons.sms;
      case LeadActivityModel.typeWhatsapp:
        return Icons.chat;
      case LeadActivityModel.typeMeeting:
        return Icons.videocam;
      case LeadActivityModel.typeNote:
        return Icons.note;
      case LeadActivityModel.typeFollowUp:
        return Icons.event;
      case LeadActivityModel.typeStatusChange:
        return Icons.swap_horiz;
      default:
        return Icons.timeline;
    }
  }

  String _displayNameForType(String type) {
    switch (type) {
      case LeadActivityModel.typeCall:
        return 'Call';
      case LeadActivityModel.typeEmail:
        return 'Email';
      case LeadActivityModel.typeSms:
        return 'SMS';
      case LeadActivityModel.typeWhatsapp:
        return 'WhatsApp';
      case LeadActivityModel.typeMeeting:
        return 'Meeting';
      case LeadActivityModel.typeNote:
        return 'Note';
      case LeadActivityModel.typeFollowUp:
        return 'Follow Up';
      case LeadActivityModel.typeStatusChange:
        return 'Status Change';
      case LeadActivityModel.typeDemo:
        return 'Demo';
      case LeadActivityModel.typeProposal:
        return 'Proposal';
      case LeadActivityModel.typeContract:
        return 'Contract';
      default:
        return type;
    }
  }

  String _getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
