import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/lead_model.dart';
import 'package:url_launcher/url_launcher.dart';

class LeadListItem extends StatefulWidget {
  final LeadModel lead;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final Widget? leading;
  final Color priorityColor;
  final Color statusColor;
  final String Function(double) formatCurrency;
  final String Function(DateTime) getRelativeTime;

  const LeadListItem({
    super.key,
    required this.lead,
    this.onTap,
    this.onEdit,
    this.onDelete,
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

class _LeadListItemState extends State<LeadListItem>
    with TickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation =
        Tween<Offset>(begin: Offset.zero, end: const Offset(1.0, 0.0)).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
        );
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  String _statusDisplayName(int statusId) {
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

  void _handleEdit() {
    if (widget.onEdit != null) {
      widget.onEdit!();
    } else {
      Get.snackbar(
        'Edit Lead',
        'Edit functionality will be implemented',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _handleDelete() async {
    final confirmed = await _showDeleteConfirmation();
    if (confirmed == true) {
      await _slideController.forward();
      if (widget.onDelete != null) {
        widget.onDelete!();
      }
    }
  }

  Future<bool?> _showDeleteConfirmation() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lead'),
        content: Text('Are you sure you want to delete ${widget.lead.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SlideTransition(
      position: _slideAnimation,
      child: Dismissible(
        key: ValueKey('dismissible_${widget.lead.id}'),
        direction: DismissDirection.endToStart,
        background: _buildDeleteBackground(),
        confirmDismiss: (direction) async {
          return await _showDeleteConfirmation();
        },
        onDismissed: (direction) {
          if (widget.onDelete != null) {
            widget.onDelete!();
          }
        },
        child: Container(
          // Removed margin and border radius for table format
          decoration: const BoxDecoration(),
          child: Column(
            children: [
              // Main content row - table format
              InkWell(
                onTap: widget.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      // Drag handle (left side)
                      if (widget.leading != null) ...[
                        widget.leading!,
                        const SizedBox(width: 0),
                      ],

                      // Lead Details - takes flex 3
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            // Avatar
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    widget.priorityColor.withOpacity(0.1),
                                    widget.priorityColor.withOpacity(0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: widget.priorityColor.withOpacity(0.2),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  (widget.lead.name?.isNotEmpty ?? false)
                                      ? widget.lead.name!
                                            .substring(0, 1)
                                            .toUpperCase()
                                      : 'L',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: widget.priorityColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Name and company
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.lead.name ?? 'Unnamed Lead',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (widget.lead.company?.isNotEmpty ??
                                      false) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.lead.company!,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                            height: 1.2,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Priority - takes flex 2
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: widget.statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _statusDisplayName(widget.lead.statusId),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: widget.statusColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Expand button
                      GestureDetector(
                        onTap: () => setState(() => _expanded = !_expanded),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceVariant.withOpacity(
                              0.5,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: AnimatedRotation(
                            turns: _expanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Expanded content
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                height: _expanded ? null : 0,
                child: _expanded
                    ? _buildExpandedContent(theme)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContent(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Contact info section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Contact details
                if (widget.lead.phone?.isNotEmpty ?? false) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.phone_rounded,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.lead.phone!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],

                if (widget.lead.email?.isNotEmpty ?? false) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.email_rounded,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.lead.email!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],

                // Contact actions
                Row(
                  children: [
                    // Call button
                    Expanded(
                      child: _buildContactButton(
                        icon: Icons.phone_rounded,
                        label: 'Call',
                        color: Colors.green,
                        onTap: () => _makePhoneCall(widget.lead.phone),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Email button (only if email exists)
                    if (widget.lead.email?.isNotEmpty ?? false) ...[
                      Expanded(
                        child: _buildContactButton(
                          icon: Icons.email_rounded,
                          label: 'Email',
                          color: Colors.blue,
                          onTap: () => _openEmail(widget.lead.email!),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],

                    // WhatsApp button
                    Expanded(
                      child: _buildContactButton(
                        icon: Icons.chat_rounded,
                        label: 'Message',
                        color: Colors.green.shade700,
                        onTap: () => _openWhatsApp(widget.lead.phone),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Action buttons
                Row(
                  children: [
                    // Edit button
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.edit_rounded,
                        label: 'Edit',
                        color: theme.colorScheme.primary,
                        onTap: _handleEdit,
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Task button
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.task_alt_rounded,
                        label: 'Task',
                        color: Colors.orange,
                        onTap: _createTaskForLead,
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Delete button
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.delete_rounded,
                        label: 'Delete',
                        color: Colors.red,
                        onTap: _handleDelete,
                      ),
                    ),
                  ],
                ),

                // Additional info
                if (_hasAdditionalInfo()) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _buildAdditionalInfo(theme),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.2), width: 1),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.15), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _hasAdditionalInfo() {
    return (widget.lead.source?.isNotEmpty ?? false) ||
        (widget.lead.ownerUserId?.isNotEmpty ?? false) ||
        (widget.lead.priority?.isNotEmpty ?? false);
  }

  Widget _buildAdditionalInfo(ThemeData theme) {
    return Row(
      children: [
        // Priority
        if (widget.lead.priority?.isNotEmpty ?? false) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: widget.priorityColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.flag_rounded, size: 10, color: widget.priorityColor),
                const SizedBox(width: 3),
                Text(
                  widget.lead.priority!.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: widget.priorityColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],

        // Source
        if (widget.lead.source?.isNotEmpty ?? false) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.source_rounded,
                  size: 10,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 3),
                Text(
                  widget.lead.source!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w500,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],

        const Spacer(),

        // Owner
        if (widget.lead.ownerUserId?.isNotEmpty ?? false) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      widget.lead.ownerUserId!.substring(0, 1).toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.tertiary,
                        fontWeight: FontWeight.bold,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  widget.lead.ownerUserId!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.tertiary,
                    fontWeight: FontWeight.w500,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade400, Colors.red.shade600],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.delete_rounded, color: Colors.white, size: 20),
          SizedBox(height: 2),
          Text(
            'Delete',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  void _createTaskForLead() {
    Get.snackbar(
      'Create Task',
      'Task creation will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _openEmail(String email) async {
    final Uri launchUri = Uri(scheme: 'mailto', path: email);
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
