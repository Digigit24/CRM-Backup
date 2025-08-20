// lib/app/modules/lead_detail/views/lead_detail_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/lead_detail_controller.dart';
import '../components/lead_header_component.dart';
import '../components/lead_details_tab.dart';
import '../components/tasks_tab.dart';
import '../components/activities_tab.dart';
import '../components/payments_tab.dart';
import '../../../data/models/payment_model.dart';
import '../../../services/theme_service.dart';

class LeadDetailView extends GetView<LeadDetailController> {
  const LeadDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeService = ThemeService.to;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Obx(() {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.lead == null) {
          return const Center(
            child: Text('Lead not found', style: TextStyle(fontSize: 18)),
          );
        }

        return Scaffold(
          body: RefreshIndicator(
            onRefresh: controller.refreshData,
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  // Custom App Bar with Lead Header
                  SliverAppBar(
                    expandedHeight: 200,
                    floating: false,
                    pinned: true,
                    elevation: 0,
                    backgroundColor:
                        theme.appBarTheme.backgroundColor ??
                        theme.colorScheme.surface,
                    foregroundColor:
                        theme.appBarTheme.foregroundColor ??
                        theme.colorScheme.onSurface,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        color: theme.colorScheme.surface,
                        child: SafeArea(
                          child: Column(
                            children: [
                              // Lead Header (simplified)
                              const Expanded(child: LeadHeaderComponent()),

                              // Tab Bar
                              Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  border: Border(
                                    bottom: BorderSide(
                                      color: theme.dividerColor,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: TabBar(
                                  controller: controller.tabController,
                                  isScrollable: false,
                                  labelColor: theme.colorScheme.primary,
                                  unselectedLabelColor: theme
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.6),
                                  indicatorColor: theme.colorScheme.primary,
                                  indicatorWeight: 2,
                                  padding: EdgeInsets.zero,
                                  indicatorPadding: EdgeInsets.zero,
                                  labelPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  labelStyle: TextStyle(
                                    fontSize: 13 * themeService.fontSizeFactor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  unselectedLabelStyle: TextStyle(
                                    fontSize: 13 * themeService.fontSizeFactor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  tabs: controller.tabLabels.map((label) {
                                    return Tab(text: label, height: 40);
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ];
              },
              body: Container(
                color: theme.scaffoldBackgroundColor,
                child: TabBarView(
                  controller: controller.tabController,
                  children: const [
                    LeadDetailsTab(),
                    TasksTab(),
                    ActivitiesTab(),
                    PaymentsTab(),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: _buildFloatingActions(context),
        );
      }),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    // TODO: Implement add task dialog
    Get.snackbar(
      'Info',
      'Add task functionality to be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showAddNoteDialog(BuildContext context) {
    final noteController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Add Note'),
        content: TextField(
          controller: noteController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Enter your note...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (noteController.text.trim().isNotEmpty) {
                controller.addNote(noteController.text);
                Get.back();
              }
            },
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  void _showAddPaymentDialog(BuildContext context) {
    final amountCtrl = TextEditingController();
    final referenceCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    String type = PaymentModel.typeIncoming;
    String status = PaymentModel.statusCleared;
    String? method;
    DateTime date = DateTime.now();

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add Payment'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Type
                  DropdownButtonFormField<String>(
                    value: type,
                    items: const [
                      DropdownMenuItem(
                        value: PaymentModel.typeIncoming,
                        child: Text('Incoming'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.typeOutgoing,
                        child: Text('Outgoing'),
                      ),
                    ],
                    onChanged: (v) => setState(() => type = v ?? type),
                    decoration: const InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Amount
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Method
                  DropdownButtonFormField<String>(
                    value: method,
                    items: const [
                      DropdownMenuItem(
                        value: PaymentModel.methodCash,
                        child: Text('Cash'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.methodBankTransfer,
                        child: Text('Bank Transfer'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.methodUpi,
                        child: Text('UPI'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.methodCard,
                        child: Text('Card'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.methodCheque,
                        child: Text('Cheque'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.methodOnline,
                        child: Text('Online'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.methodWallet,
                        child: Text('Wallet'),
                      ),
                    ],
                    onChanged: (v) => setState(() => method = v),
                    decoration: const InputDecoration(
                      labelText: 'Method',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Status
                  DropdownButtonFormField<String>(
                    value: status,
                    items: const [
                      DropdownMenuItem(
                        value: PaymentModel.statusCleared,
                        child: Text('Completed'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.statusPending,
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem(
                        value: PaymentModel.statusFailed,
                        child: Text('Failed'),
                      ),
                    ],
                    onChanged: (v) => setState(() => status = v ?? status),
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Date picker
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Date: ${date.toLocal().toString().split(' ').first}',
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(
                              () => date = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                date.hour,
                                date.minute,
                              ),
                            );
                          }
                        },
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Reference
                  TextField(
                    controller: referenceCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Reference No (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Notes
                  TextField(
                    controller: notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final amt = double.tryParse(amountCtrl.text.trim());
                  if (amt == null || amt <= 0) {
                    Get.snackbar(
                      'Invalid',
                      'Enter a valid amount',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }

                  await controller.addPayment(
                    type: type,
                    amount: amt,
                    method: method,
                    referenceNo: referenceCtrl.text.trim().isEmpty
                        ? null
                        : referenceCtrl.text.trim(),
                    notes: notesCtrl.text.trim().isEmpty
                        ? null
                        : notesCtrl.text.trim(),
                    date: date,
                    status: status,
                  );
                  Get.back();
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFloatingActions(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.15),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(
              icon: Icons.phone,
              label: 'Call',
              color: Colors.green,
              onPressed: controller.makeCall,
            ),
            _buildActionButton(
              icon: Icons.message,
              label: 'Message',
              color: Colors.blue,
              onPressed: controller.sendSMS,
            ),
            _buildActionButton(
              icon: Icons.email,
              label: 'Email',
              color: Colors.orange,
              onPressed: controller.sendEmail,
            ),
            _buildActionButton(
              icon: Icons.payments,
              label: 'Payment',
              color: Colors.purple,
              onPressed: () => _showAddPaymentDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            elevation: 2,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
