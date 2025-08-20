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

class _CrmBottomSheetWrapperState extends State<CrmBottomSheetWrapper> {
  bool _isExpanded = false;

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

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.of(context).size.height * 0.9;
    final double minHeight = MediaQuery.of(context).size.height * 0.6;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            spreadRadius: 0,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _isExpanded ? maxHeight : minHeight,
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
              onTap: () => setState(() => _isExpanded = !_isExpanded),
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
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getSubtitle,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _isExpanded ? Icons.expand_more : Icons.expand_less,
                      color: _getColor,
                      size: 28,
                    ),
                  ],
                ),
              ),
            ),

            // Content
            Expanded(child: _getSheetContent()),
          ],
        ),
      ),
    );
  }
}
