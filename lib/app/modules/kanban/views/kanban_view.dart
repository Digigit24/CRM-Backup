// lib/app/modules/kanban/views/kanban_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/lead_model.dart';
import '../../../data/models/lead_status_model.dart';
import '../../../global_widgets/custom_header.dart';
import '../../../global_widgets/custom_app_drawer.dart';
import '../../../services/auth_service.dart';
import '../controllers/kanban_controller.dart';

class KanbanView extends GetView<KanbanController> {
  KanbanView({super.key});

  // keep compact spacing from previous step
  static const double _placeholderHeight = 100;

  // Add a GlobalKey for the Scaffold
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: CustomAppDrawer(
        userName: Get.find<AuthService>().user?.email?.split('@')[0] ?? 'User',
        userRole: 'Sales Manager',
        selectedIndex:
            1, // Kanban is selected (index 1 based on dashboard navigation)
        onItemSelected: (index) {
          // Handle navigation based on drawer selection
          _handleDrawerNavigation(index);
        },
      ),
      body: Column(
        children: [
          CustomHeader(
            name: 'Kanban Board',
            subtitle: 'Manage your leads visually',
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
            onLogoutTap: () async {
              final auth = Get.find<AuthService>();
              await auth.signOut();
              Get.offAllNamed('/login');
            },
          ),

          _buildStatisticsSection(context, theme, isDark),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return _buildLoadingState(theme);
              }
              return _buildKanbanBoard(context, theme, isDark);
            }),
          ),
        ],
      ),
      // Bottom navigation is provided by MainShellView
    );
  }

  Widget _buildStatisticsSection(
    BuildContext context,
    ThemeData theme,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Obx(() {
        final stats = controller.statistics.value;
        if (stats.isEmpty) return const SizedBox.shrink();
        return Row(); // (hidden for now)
      }),
    );
  }

  Widget _buildKanbanBoard(BuildContext context, ThemeData theme, bool isDark) {
    return RefreshIndicator(
      onRefresh: controller.refreshKanbanData,
      child: Obx(
        () => SingleChildScrollView(
          controller: controller.boardScrollController,
          scrollDirection: Axis.horizontal,
          physics: controller.isDragMode.value
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: controller.statuses.map((status) {
              return Container(
                width: 280,
                margin: const EdgeInsets.only(right: 14),
                child: _buildStatusColumn(context, status, theme, isDark),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusColumn(
    BuildContext context,
    LeadStatusModel status,
    ThemeData theme,
    bool isDark,
  ) {
    final statusColor = controller.getStatusColor(status.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Distinct column header
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: statusColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: statusColor.withOpacity(0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.view_column_rounded,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Obx(
                  () => Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${controller.getLeadsCount(status.id)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Obx(
                () => Row(
                  children: [
                    const Icon(
                      Icons.attach_money,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      controller.formatCurrency(
                        controller.getTotalValueForStatus(status.id),
                        'USD',
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Lead list + Catch-all drop layer
        Expanded(
          child: Obx(() {
            final leads = controller.kanbanBoard[status.id] ?? [];

            // If column is empty we already have a large drop zone.
            if (leads.isEmpty) {
              return _buildLargeDropZone(status.id, statusColor, theme);
            }

            // Build the list with existing fine-grained drop zones (kept),
            // but overlay a "catch-all" drop layer that inserts at index 0.
            final children = <Widget>[];
            for (var i = 0; i < leads.length; i++) {
              children.add(
                _buildDropZone(context, status.id, i, statusColor, theme),
              );
              children.add(
                _buildLeadCard(
                  context,
                  leads[i],
                  status.id,
                  statusColor,
                  theme,
                  isDark,
                  i,
                ),
              );
            }
            children.add(
              _buildDropZone(
                context,
                status.id,
                leads.length,
                statusColor,
                theme,
              ),
            );

            return Stack(
              children: [
                ListView(
                  physics: controller.isDragMode.value
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  children: children,
                ),
                // Catch-all overlay: visible only in drag mode
                Obx(
                  () => controller.isDragMode.value
                      ? _buildColumnCatchAllDropLayer(
                          status.id,
                          statusColor,
                          theme,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  /// Full-column overlay DragTarget:
  /// Any drop on this column goes to TOP (index 0).
  Widget _buildColumnCatchAllDropLayer(
    int statusId,
    Color statusColor,
    ThemeData theme,
  ) {
    return Positioned.fill(
      child: DragTarget<DragPayload>(
        onWillAccept: (payload) {
          // Highlight only for drags coming from other columns
          final ok = payload != null && payload.fromStatusId != statusId;
          if (ok) controller.setPreview(statusId, 0);
          return ok;
        },
        onLeave: (_) => controller.clearPreviewIf(statusId, 0),
        onAccept: (details) {
          if (details.fromStatusId == statusId) return;
          controller.clearPreview();
          controller.handleDrop(details, statusId, 0);
        },
        builder: (context, candidate, rejected) {
          final over =
              candidate.isNotEmpty ||
              (controller.previewStatusId.value == statusId &&
                  controller.previewIndex.value == 0);

          // Full-column highlight with border, no text
          return IgnorePointer(
            ignoring: true,
            child: AnimatedOpacity(
              opacity: over ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 120),
              child: Container(
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: statusColor.withOpacity(0.7),
                    width: 2,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLeadCard(
    BuildContext context,
    LeadModel lead,
    int statusId,
    Color statusColor,
    ThemeData theme,
    bool isDark,
    int index,
  ) {
    final priorityColor = controller.getPriorityColor(lead.priority);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: LongPressDraggable<DragPayload>(
        data: DragPayload(lead: lead, fromStatusId: statusId, fromIndex: index),
        onDragStarted: controller.startDragMode,
        onDraggableCanceled: (_, __) => controller.endDragMode(),
        onDragEnd: (_) => controller.endDragMode(),
        onDragUpdate: (details) {
          // Step-by-column auto-scroll stays
          controller.handleDragUpdate(details.globalPosition, context);
        },
        feedback: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 260,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: _buildLeadCardContent(lead, priorityColor, theme),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.5,
          child: _buildLeadCardContainer(
            context,
            lead,
            priorityColor,
            statusColor,
            theme,
            isDark,
          ),
        ),
        child: _buildLeadCardContainer(
          context,
          lead,
          priorityColor,
          statusColor,
          theme,
          isDark,
        ),
      ),
    );
  }

  Widget _buildLeadCardContainer(
    BuildContext context,
    LeadModel lead,
    Color priorityColor,
    Color statusColor,
    ThemeData theme,
    bool isDark, {
    bool isHighlighted = false,
  }) {
    return GestureDetector(
      onTap: () => controller.openLeadDetails(lead),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlighted
                ? statusColor.withOpacity(0.5)
                : (isDark ? Colors.white : Colors.black).withOpacity(0.1),
            width: isHighlighted ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isHighlighted
                  ? statusColor.withOpacity(0.2)
                  : Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: isHighlighted ? 12 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: _buildLeadCardContent(lead, priorityColor, theme),
      ),
    );
  }

  Widget _buildLeadCardContent(
    LeadModel lead,
    Color priorityColor,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: priorityColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                controller.formatCurrency(
                  lead.valueAmount ?? 0.0,
                  lead.valueCurrency ?? 'USD',
                ),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: priorityColor,
                ),
              ),
            ),
            if ((lead.source ?? '').isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withAlpha(
                    (0.1 * 255).toInt(),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  lead.source ?? '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          lead.name ?? '',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 3),

        Text(
          '${lead.title ?? ''} at ${lead.company ?? ''}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(
                        (0.1 * 255).toInt(),
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        (lead.ownerUserId ?? '').isNotEmpty
                            ? (lead.ownerUserId ?? '')
                                  .substring(0, 1)
                                  .toUpperCase()
                            : 'U',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      (lead.ownerUserId ?? '').isNotEmpty
                          ? (lead.ownerUserId ?? '')
                          : 'Unassigned',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withAlpha(
                          (0.6 * 255).toInt(),
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              controller.getRelativeTime(lead.createdAt ?? DateTime.now()),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(
                  (0.4 * 255).toInt(),
                ),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLargeDropZone(int statusId, Color statusColor, ThemeData theme) {
    return Expanded(
      child: DragTarget<DragPayload>(
        onWillAcceptWithDetails: (details) {
          // Only accept if dragging from a different column
          final payload = details.data;
          final ok = payload != null && payload.fromStatusId != statusId;
          if (ok) controller.setPreview(statusId, 0);
          return ok;
        },
        onLeave: (_) => controller.clearPreviewIf(statusId, 0),
        onAcceptWithDetails: (details) {
          // Safety: only process if coming from a different column
          if (details.data.fromStatusId == statusId) return;
          controller.handleDrop(details.data, statusId, 0);
        },
        builder: (context, candidate, rejected) {
          final isPreview =
              controller.previewStatusId.value == statusId &&
              controller.previewIndex.value == 0;
          final over = candidate.isNotEmpty;
          final showHighlight = isPreview || over;

          return Container(
            width: double.infinity,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: showHighlight
                  ? statusColor.withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: showHighlight
                    ? statusColor.withOpacity(0.8)
                    : statusColor.withOpacity(0.2),
                width: showHighlight ? 3 : 1,
                style: BorderStyle.solid,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    showHighlight ? Icons.add_circle : Icons.add_circle_outline,
                    size: showHighlight ? 48 : 32,
                    color: showHighlight
                        ? statusColor.withOpacity(0.8)
                        : statusColor.withOpacity(0.4),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    showHighlight ? 'Drop lead here' : 'Drag leads here',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: showHighlight
                          ? statusColor.withOpacity(0.9)
                          : statusColor.withOpacity(0.5),
                      fontWeight: showHighlight
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Fine-grained drop zones (still present but overshadowed by the catch-all overlay)
  Widget _buildDropZone(
    BuildContext context,
    int statusId,
    int insertIndex,
    Color statusColor,
    ThemeData theme,
  ) {
    return DragTarget<DragPayload>(
      onWillAcceptWithDetails: (details) {
        final payload = details.data;
        final ok = payload != null && payload.fromStatusId != statusId;
        if (ok) controller.setPreview(statusId, insertIndex);
        return ok;
      },
      onLeave: (_) => controller.clearPreviewIf(statusId, insertIndex),
      onAcceptWithDetails: (details) {
        if (details.data.fromStatusId == statusId) return;
        controller.clearPreview();
        controller.handleDrop(details.data, statusId, insertIndex);
      },
      builder: (context, candidate, rejected) {
        final isPreview =
            controller.previewStatusId.value == statusId &&
            controller.previewIndex.value == insertIndex;
        final over = candidate.isNotEmpty;
        final showBig = isPreview || over;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: showBig ? _placeholderHeight : 12,
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: showBig ? statusColor.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: showBig
                  ? statusColor.withOpacity(0.6)
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: showBig
              ? Center(
                  child: Text(
                    'Release to drop',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor.withOpacity(0.9),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading kanban board...'),
        ],
      ),
    );
  }

  // Handle drawer navigation
  void _handleDrawerNavigation(int index) {
    switch (index) {
      case 0:
        // Dashboard
        Get.offAllNamed('/dashboard');
        break;
      case 1:
        // Kanban Board - already here, do nothing
        break;
      case 2:
        // Tasks
        Get.snackbar(
          'Tasks',
          'Tasks feature coming soon',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
          icon: const Icon(Icons.task_alt_rounded, color: Colors.green),
          duration: const Duration(seconds: 2),
        );
        break;
      case 3:
        // Finance
        Get.snackbar(
          'Finance',
          'Finance feature coming soon',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.1),
          colorText: Colors.orange,
          icon: const Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.orange,
          ),
          duration: const Duration(seconds: 2),
        );
        break;
      case 8:
        // Settings
        Get.toNamed('/settings');
        break;
      default:
        // Other items handled by drawer
        break;
    }
  }
}
