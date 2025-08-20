// lib/app/modules/dashboard/components/lead_list_item.dart
import 'package:crm/app/global_widgets/action_button.dart';
import 'package:flutter/material.dart';
import '../../../data/models/lead_model.dart';
import '../../../core/utils/crm_bottom_sheet_utils.dart'; // Add this import
import 'package:url_launcher/url_launcher.dart';

class LeadListItem extends StatefulWidget {
  final LeadModel lead;
  final VoidCallback? onTap; // optional: called when expanded
  final VoidCallback? onEdit; // callback for edit action
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final Widget?
  leading; // optional: place a widget at the far left (e.g., drag handle)
  final Color priorityColor;
  final Color statusColor;
  final String Function(double) formatCurrency;
  final String Function(DateTime) getRelativeTime;

  const LeadListItem({
    super.key,
    required this.lead,
    this.onTap,
    this.onEdit,
    this.onMoveUp,
    this.onMoveDown,
    this.leading,
    required this.priorityColor,
    required this.statusColor,
    required this.formatCurrency,
    required this.getRelativeTime,
  });

  @override
  State<LeadListItem> createState() => _LeadListItemState();
}

class _LeadListItemState extends State<LeadListItem> {
  bool _expanded = false;

  String _statusDisplayName(int statusId) {
    // Friendly mapping for known integer IDs
    switch (statusId) {
      case 1:
        return 'New';
      case 2:
        return 'Contacted';
      case 3:
        return 'Qualified';
      case 4:
        return 'Closed Won';
      case 5:
        return 'Closed Lost';
      default:
        return 'Status $statusId';
    }
  }

  // Enhanced edit function with debugging
  void _handleEdit() {
    print('Edit button pressed for lead: ${widget.lead.name}'); // Debug print

    if (widget.onEdit != null) {
      print('Calling provided onEdit callback'); // Debug print
      widget.onEdit!();
    } else {
      print('No onEdit callback provided, using fallback'); // Debug print
      // Fallback: directly call the CRM wrapper
      context.showEditLeadSheet(
        widget.lead,
        onLeadSaved: () {
          print('Lead saved successfully'); // Debug print
          // You might want to add a refresh callback here
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: theme.copyWith(
          dividerColor: Colors.transparent,
          listTileTheme: theme.listTileTheme.copyWith(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 2,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
          child: Column(
            children: [
              // Header row: Left area navigates, right has actions + arrow
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      const SizedBox(width: 8),
                    ],
                    // Tappable area to navigate to detail
                    Expanded(
                      child: InkWell(
                        onTap: widget.onTap,
                        borderRadius: BorderRadius.circular(8),
                        child: _collapsedHeaderLeft(theme),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _collapsedHeaderRight(theme),
                    const SizedBox(width: 4),
                    // Arrow button to expand/collapse only
                    IconButton(
                      tooltip: _expanded ? 'Collapse' : 'Expand',
                      icon: AnimatedRotation(
                        turns: _expanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: theme.iconTheme.color,
                        ),
                      ),
                      onPressed: () => setState(() => _expanded = !_expanded),
                    ),
                  ],
                ),
              ),
              // Expanded content
              if (_expanded) ...[
                _buildActionBar(theme, isDark),
                _buildLeadDetails(theme, isDark),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _collapsedHeaderLeft(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name
        Text(
          widget.lead.name ?? 'UNNAMED',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        // Phone row (tap to call)
        InkWell(
          onTap: () => _makePhoneCall(widget.lead.phone),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.phone, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                widget.lead.phone,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _collapsedHeaderRight(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Edit button - moved to header for quick access
        IconButton(
          tooltip: 'Edit',
          onPressed: _handleEdit,
          icon: const Icon(Icons.edit_rounded),
          color: Colors.blue,
        ),
        // Call
        IconButton(
          tooltip: 'Call',
          onPressed: () => _makePhoneCall(widget.lead.phone),
          icon: const Icon(Icons.call_rounded),
          color: Colors.green,
        ),
        // Message (WhatsApp)
        IconButton(
          tooltip: 'Message',
          onPressed: () => _openWhatsApp(widget.lead.phone),
          icon: const Icon(Icons.message_rounded),
          color: Colors.green.shade700,
        ),
      ],
    );
  }

  // Top action bar
  Widget _buildActionBar(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: widget.priorityColor.withOpacity(0.08),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        border: Border(
          bottom: BorderSide(
            color: widget.priorityColor.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Status chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: widget.statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.statusColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              _statusDisplayName(widget.lead.statusId),
              style: theme.textTheme.bodySmall?.copyWith(
                color: widget.statusColor,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ),
          const Spacer(),
          // Actions - wrapped in Flexible to prevent overflow
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ActionButton(
                    icon: Icons.edit_rounded,
                    onPressed: _handleEdit, // Use the enhanced edit function
                    color: Colors.blue,
                    size: 36,
                    tooltip: 'Edit Lead',
                  ),
                  const SizedBox(width: 8),
                  ActionButton(
                    icon: Icons.phone_rounded,
                    onPressed: () => _makePhoneCall(widget.lead.phone),
                    color: Colors.green,
                    size: 36,
                    tooltip: 'Call ${widget.lead.name}',
                  ),
                  const SizedBox(width: 8),
                  ActionButton(
                    icon: Icons.message_rounded,
                    onPressed: () => _openWhatsApp(widget.lead.phone),
                    color: Colors.green.shade600,
                    size: 36,
                    tooltip: 'WhatsApp',
                  ),
                  const SizedBox(width: 8),
                  ActionButton(
                    icon: Icons.task_alt_rounded,
                    onPressed: () => _createTaskForLead(),
                    color: Colors.orange,
                    size: 36,
                    tooltip: 'Create Task',
                  ),
                  const SizedBox(width: 8),
                  ActionButton(
                    icon: Icons.keyboard_arrow_up_rounded,
                    onPressed: widget.onMoveUp ?? () {},
                    color: Colors.blue,
                    size: 36,
                    tooltip: 'Move Up',
                  ),
                  const SizedBox(width: 4),
                  ActionButton(
                    icon: Icons.keyboard_arrow_down_rounded,
                    onPressed: widget.onMoveDown ?? () {},
                    color: Colors.blue.shade300,
                    size: 36,
                    tooltip: 'Move Down',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // New function to create tasks for this lead
  void _createTaskForLead() {
    print('Creating task for lead: ${widget.lead.name}'); // Debug print
    context.showAddTaskSheet(
      leadId: widget.lead.id,
      onTaskSaved: () {
        print(
          'Task created successfully for lead: ${widget.lead.name}',
        ); // Debug print
      },
    );
  }

  // Expanded details (unchanged)
  Widget _buildLeadDetails(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + value
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.lead.name ?? 'UNNAMED',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.lead.title} at ${widget.lead.company}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: widget.priorityColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.formatCurrency(widget.lead.valueAmount ?? 0.0),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: widget.priorityColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Email + phone
          Row(
            children: [
              Icon(
                Icons.email_outlined,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.lead.email ?? '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.phone_outlined,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 8),
              Text(
                widget.lead.phone,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Tags, assigned to, time
          Row(
            children: [
              if ((widget.lead.source ?? '').isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.lead.source ?? '',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: widget.statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    (widget.lead.ownerUserId?.isNotEmpty ?? false)
                        ? widget.lead.ownerUserId!.substring(0, 1).toUpperCase()
                        : 'U',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: widget.statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                (widget.lead.ownerUserId?.isNotEmpty ?? false)
                    ? widget.lead.ownerUserId!
                    : 'Unassigned',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const Spacer(),
              Text(
                widget.getRelativeTime(widget.lead.createdAt ?? DateTime.now()),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helpers
  void _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _openWhatsApp(String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri launchUri = Uri(
      scheme: 'https',
      host: 'wa.me',
      path: '/$cleanNumber',
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }
}
