// lib/app/global_widgets/global_bottom_sheet_handler.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/lead_model.dart';
import 'crm_bottom_sheet_wrapper.dart';

/// Global handler for bottom sheets accessible from anywhere in the app
class GlobalBottomSheetHandler extends GetxController {
  BuildContext? _mainContext;

  void setMainContext(BuildContext context) {
    _mainContext = context;
  }

  BuildContext? get mainContext => _mainContext;

  /// Show lead form at the top level (above bottom navigation)
  Future<void> showLeadForm({
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    if (_mainContext == null) {
      print('MainContext is null, cannot show bottom sheet');
      return;
    }

    await showDialog(
      context: _mainContext!,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      useSafeArea: false,
      builder: (dialogContext) => _TopLevelBottomSheet(
        child: CrmBottomSheetWrapper(
          type: CrmBottomSheetType.leads,
          existingLead: existingLead,
          onLeadSaved: () {
            Navigator.of(dialogContext).pop(); // Close dialog
            onLeadSaved?.call(); // Call callback if provided
          },
        ),
      ),
    );
  }

  /// Show task form at the top level
  Future<void> showTaskForm({
    // Add task-specific parameters as needed
    VoidCallback? onTaskSaved,
  }) async {
    if (_mainContext == null) return;

    await showDialog(
      context: _mainContext!,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      useSafeArea: false,
      builder: (dialogContext) => _TopLevelBottomSheet(
        child: CrmBottomSheetWrapper(
          type: CrmBottomSheetType.tasks,
          onTaskSaved: () {
            Navigator.of(dialogContext).pop();
            onTaskSaved?.call();
          },
        ),
      ),
    );
  }

  /// Show payment form at the top level
  Future<void> showPaymentForm({
    // Add payment-specific parameters as needed
    VoidCallback? onPaymentSaved,
  }) async {
    if (_mainContext == null) return;

    await showDialog(
      context: _mainContext!,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      useSafeArea: false,
      builder: (dialogContext) => _TopLevelBottomSheet(
        child: CrmBottomSheetWrapper(
          type: CrmBottomSheetType.payments,
          onPaymentSaved: () {
            Navigator.of(dialogContext).pop();
            onPaymentSaved?.call();
          },
        ),
      ),
    );
  }
}

/// Custom dialog that positions content at the bottom like a bottom sheet
class _TopLevelBottomSheet extends StatefulWidget {
  final Widget child;

  const _TopLevelBottomSheet({required this.child});

  @override
  State<_TopLevelBottomSheet> createState() => _TopLevelBottomSheetState();
}

class _TopLevelBottomSheetState extends State<_TopLevelBottomSheet>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          color: Colors.black54,
          child: SlideTransition(
            position: _slideAnimation,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: () {}, // Prevent tap through
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.95,
                    minHeight: MediaQuery.of(context).size.height * 0.6,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Extension to access global bottom sheet handler from anywhere
extension GlobalBottomSheetExtension on BuildContext {
  Future<void> showGlobalLeadForm({
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    try {
      final handler = Get.find<GlobalBottomSheetHandler>();
      await handler.showLeadForm(
        existingLead: existingLead,
        onLeadSaved: onLeadSaved,
      );
    } catch (e) {
      print('Error showing global lead form: $e');
      // You could add a fallback here if needed
    }
  }

  Future<void> showGlobalTaskForm({VoidCallback? onTaskSaved}) async {
    try {
      final handler = Get.find<GlobalBottomSheetHandler>();
      await handler.showTaskForm(onTaskSaved: onTaskSaved);
    } catch (e) {
      print('Error showing global task form: $e');
    }
  }

  Future<void> showGlobalPaymentForm({VoidCallback? onPaymentSaved}) async {
    try {
      final handler = Get.find<GlobalBottomSheetHandler>();
      await handler.showPaymentForm(onPaymentSaved: onPaymentSaved);
    } catch (e) {
      print('Error showing global payment form: $e');
    }
  }
}
