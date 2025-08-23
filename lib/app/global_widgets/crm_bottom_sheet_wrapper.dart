// lib/app/global_widgets/crm_bottom_sheet_wrapper.dart

import 'package:flutter/material.dart';
import 'lead_form_bottom_sheet.dart';
import 'task_form_bottom_sheet.dart';
import 'lead_activity_form_bottom_sheet.dart';
import 'payment_form_bottom_sheet.dart';
import 'package:crm/app/data/models/task_model.dart';
import 'package:crm/app/data/models/lead_model.dart';
import 'package:crm/app/data/models/payment_model.dart';

enum CrmBottomSheetType { leads, tasks, activities, payments }

class CrmBottomSheetWrapper extends StatefulWidget {
  final CrmBottomSheetType type;

  // Task-specific parameters
  final TaskModel? existingTask;
  final int? leadId;
  final VoidCallback? onTaskSaved;

  // Lead-specific parameters
  final LeadModel? existingLead;
  final VoidCallback? onLeadSaved;

  // Payment-specific parameters
  final PaymentModel? existingPayment;
  final VoidCallback? onPaymentSaved;

  const CrmBottomSheetWrapper({
    Key? key,
    required this.type,
    this.existingTask,
    this.leadId,
    this.onTaskSaved,
    this.existingLead,
    this.onLeadSaved,
    this.existingPayment,
    this.onPaymentSaved,
  }) : super(key: key);

  @override
  State<CrmBottomSheetWrapper> createState() => _CrmBottomSheetWrapperState();
}

class _CrmBottomSheetWrapperState extends State<CrmBottomSheetWrapper>
    with TickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _heightAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _heightAnimation = Tween<double>(begin: 0.6, end: 0.85).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String get _getTitle {
    switch (widget.type) {
      case CrmBottomSheetType.leads:
        return widget.existingLead != null ? 'Edit Lead' : 'Add Lead';
      case CrmBottomSheetType.tasks:
        return widget.existingTask != null ? 'Edit Task' : 'Add Task';
      case CrmBottomSheetType.activities:
        return 'Add Activity';
      case CrmBottomSheetType.payments:
        return widget.existingPayment != null ? 'Edit Payment' : 'Add Payment';
    }
  }

  IconData get _getIcon {
    switch (widget.type) {
      case CrmBottomSheetType.leads:
        return widget.existingLead != null
            ? Icons.edit_rounded
            : Icons.person_add_rounded;
      case CrmBottomSheetType.tasks:
        return widget.existingTask != null
            ? Icons.edit_rounded
            : Icons.task_alt_rounded;
      case CrmBottomSheetType.activities:
        return Icons.event_note_rounded;
      case CrmBottomSheetType.payments:
        return widget.existingPayment != null
            ? Icons.edit_rounded
            : Icons.payment_rounded;
    }
  }

  Color get _getColor {
    switch (widget.type) {
      case CrmBottomSheetType.leads:
        return const Color(0xFF4CAF50);
      case CrmBottomSheetType.tasks:
        return const Color(0xFFFF9800);
      case CrmBottomSheetType.activities:
        return const Color(0xFF2196F3);
      case CrmBottomSheetType.payments:
        return const Color(0xFF9C27B0);
    }
  }

  void _handleSaveCallback() {
    try {
      // Close the wrapper
      Navigator.of(context).pop();

      // Small delay to ensure navigation completes before callback
      Future.delayed(const Duration(milliseconds: 100), () {
        // Call the appropriate callback
        switch (widget.type) {
          case CrmBottomSheetType.leads:
            widget.onLeadSaved?.call();
            break;
          case CrmBottomSheetType.tasks:
            widget.onTaskSaved?.call();
            break;
          case CrmBottomSheetType.activities:
            // No callback for activities yet
            break;
          case CrmBottomSheetType.payments:
            widget.onPaymentSaved?.call();
            break;
        }
      });
    } catch (e) {
      print('Error in save callback: $e');
      // Ensure navigation happens even if callback fails
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Widget _getSheetContent() {
    switch (widget.type) {
      case CrmBottomSheetType.leads:
        return LeadFormBottomSheet(
          existingLead: widget.existingLead,
          onLeadSaved: _handleSaveCallback,
        );
      case CrmBottomSheetType.tasks:
        return TaskFormBottomSheet(
          existingTask: widget.existingTask,
          leadId: widget.leadId,
          onTaskSaved: _handleSaveCallback,
        );
      case CrmBottomSheetType.activities:
        return const LeadActivityFormBottomSheet();
      case CrmBottomSheetType.payments:
        return PaymentFormBottomSheet(
          existingPayment: widget.existingPayment,
          leadId: widget.leadId,
          onSaved: _handleSaveCallback,
        );
    }
  }

  String get _getSubtitle {
    switch (widget.type) {
      case CrmBottomSheetType.leads:
        return widget.existingLead != null
            ? 'Update lead information below'
            : 'Fill in the lead details below';
      case CrmBottomSheetType.tasks:
        return widget.existingTask != null
            ? 'Update task details below'
            : 'Fill in the task details below';
      case CrmBottomSheetType.activities:
        return 'Fill in the activity details below';
      case CrmBottomSheetType.payments:
        return widget.existingPayment != null
            ? 'Update payment details below'
            : 'Fill in the payment details below';
    }
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _heightAnimation,
      builder: (context, child) {
        return Container(
          height: MediaQuery.of(context).size.height * _heightAnimation.value,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 25,
                spreadRadius: 0,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              GestureDetector(
                onTap: _toggleExpanded,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  width: double.infinity,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _getColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_getIcon, color: _getColor, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getTitle,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getSubtitle,
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          Icons.expand_less,
                          color: _getColor,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _getSheetContent(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
