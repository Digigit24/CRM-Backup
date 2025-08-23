// lib/app/modules/main_shell/views/main_shell_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../../kanban/views/kanban_view.dart';
import '../../dashboard/bindings/dashboard_binding.dart';
import '../../kanban/bindings/kanban_binding.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../kanban/controllers/kanban_controller.dart';
import '../../../global_widgets/crm_bottom_navigation_bar.dart';
import '../../tasks/views/task_view.dart';
import '../../tasks/bindings/task_binding.dart';
import '../../tasks/controllers/task_controller.dart';
import '../../payments/views/payment_view.dart';
import '../../payments/bindings/payment_binding.dart';
import '../../payments/controllers/payment_controller.dart';
import '../../../data/models/lead_model.dart';
import '../../../global_widgets/global_bottom_sheet_handler.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({Key? key}) : super(key: key);

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  // Global bottom sheet handler
  late GlobalBottomSheetHandler _globalBottomSheetHandler;

  @override
  void initState() {
    super.initState();
    _ensureTabDependencies();
    _selectedIndex.value = _indexFromRoute(Get.currentRoute);

    // Initialize global bottom sheet handler
    _setupGlobalBottomSheetHandler();
  }

  void _ensureTabDependencies() {
    // Ensure required bindings are registered for views created directly
    if (!Get.isRegistered<DashboardController>()) {
      DashboardBinding().dependencies();
    }
    if (!Get.isRegistered<KanbanController>()) {
      KanbanBinding().dependencies();
    }
    if (!Get.isRegistered<TaskController>()) {
      TaskBinding().dependencies();
    }
    if (!Get.isRegistered<PaymentController>()) {
      PaymentBinding().dependencies();
    }
  }

  void _setupGlobalBottomSheetHandler() {
    // Create and register the global handler
    _globalBottomSheetHandler = GlobalBottomSheetHandler();
    Get.put<GlobalBottomSheetHandler>(
      _globalBottomSheetHandler,
      permanent: true,
    );

    // Set the main context after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _globalBottomSheetHandler.setMainContext(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Update the context in case it changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _globalBottomSheetHandler.setMainContext(context);
    });

    return Scaffold(
      extendBody: true, // let content extend behind translucent bottom bar
      body: ValueListenableBuilder<int>(
        valueListenable: _selectedIndex,
        builder: (_, idx, __) {
          return IndexedStack(
            index: idx,
            children: [
              _buildTabNavigator(0, const _DashboardRoot()),
              _buildTabNavigator(1, KanbanView()),
              _buildTabNavigator(2, TaskView()),
              _buildTabNavigator(3, const PaymentView()),
            ],
          );
        },
      ),
      bottomNavigationBar: RepaintBoundary(
        child: ValueListenableBuilder<int>(
          valueListenable: _selectedIndex,
          builder: (_, idx, __) => CrmBottomNavigationBar(
            currentIndex: idx,
            onTap: _onNavTap,
            onAddAction: _onAddAction,
          ),
        ),
      ),
    );
  }

  Widget _buildTabNavigator(int index, Widget child) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(builder: (_) => child);
      },
    );
  }

  void _onNavTap(int i) {
    if (i == _selectedIndex.value) {
      // Pop to root of current tab
      _navigatorKeys[i].currentState?.popUntil((r) => r.isFirst);
      return;
    }
    // Switch tabs locally; avoid rebuilding the whole shell
    _selectedIndex.value = i;
  }

  int _indexFromRoute(String route) {
    if (route.startsWith(Routes.KANBAN)) return 1;
    if (route.startsWith(Routes.TASKS)) return 2;
    if (route.startsWith(Routes.PAYMENTS)) return 3;
    return 0; // Default to dashboard
  }

  // Open Add menu actions
  void _onAddAction(String action) {
    switch (action) {
      case 'lead':
        _showLeadFormBottomSheet();
        break;
      case 'task':
        // Navigate to Tasks tab
        _onNavTap(2);
        break;
      case 'activity':
        Get.snackbar(
          'Coming soon',
          'Activity creation is coming soon',
          snackPosition: SnackPosition.BOTTOM,
        );
        break;
      case 'payment':
        // Navigate to Payments tab
        _onNavTap(3);
        break;
    }
  }

  // Show the shared Lead bottom sheet at the TOP LEVEL (MainShell context)
  Future<void> _showLeadFormBottomSheet({LeadModel? lead}) async {
    final dashboard = Get.find<DashboardController>();

    await _globalBottomSheetHandler.showLeadForm(
      existingLead: lead,
      onLeadSaved: () {
        dashboard.refreshLeads(); // Refresh the dashboard
      },
    );
  }

  @override
  void dispose() {
    // Clean up the global handler
    if (Get.isRegistered<GlobalBottomSheetHandler>()) {
      Get.delete<GlobalBottomSheetHandler>();
    }
    super.dispose();
  }
}

class _DashboardRoot extends StatelessWidget {
  const _DashboardRoot();
  @override
  Widget build(BuildContext context) => DashboardView();
}
