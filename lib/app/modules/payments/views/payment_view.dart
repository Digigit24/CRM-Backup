// lib/app/modules/payments/views/payment_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/services/theme_service.dart';
import 'package:crm/app/data/models/payment_model.dart';
import 'package:crm/app/global_widgets/custom_header.dart';
import 'package:crm/app/global_widgets/custom_app_drawer.dart';
import 'package:crm/app/global_widgets/crm_bottom_sheet_wrapper.dart';
import 'package:crm/app/routes/app_routes.dart';
import '../controllers/payment_controller.dart';
import './components/payment_card.dart';
import './components/payment_summary_card.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService.to;
    final isDark = themeService.isDarkMode;

    return Scaffold(
      drawer: CustomAppDrawer(
        userName: 'You',
        userRole: 'Member',
        selectedIndex: 3,
        onItemSelected: (index) {
          // Mirror MainShell tab switching by routing to top-level routes
          if (index == 0 || index == 1) {
            if (Get.currentRoute != Routes.DASHBOARD) {
              Get.offAllNamed(Routes.DASHBOARD);
            }
          } else if (index == 2) {
            if (Get.currentRoute != Routes.TASKS) {
              Get.offAllNamed(Routes.TASKS);
            }
          } else if (index == 3) {
            if (Get.currentRoute != Routes.PAYMENTS) {
              Get.offAllNamed(Routes.PAYMENTS);
            }
          }
        },
      ),
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF8F9FA),
      body: SafeArea(
        child: GetBuilder<PaymentController>(
          init: controller, // Ensure controller is initialized
          builder: (controller) {
            // Debug log controller state

            return Column(
              children: [
                // Header with title and actions
                _buildHeader(context, isDark),

                // Summary cards
                _buildSummarySection(isDark),

                // Payments list
                Expanded(child: _buildPaymentsList(context, isDark)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: _buildFAB(context, themeService),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Column(
      children: [
        Builder(
          builder: (ctx) => CustomHeader(
            name: 'Payments',
            subtitle: null,
            onMenuTap: () {
              final state = Scaffold.maybeOf(ctx);
              if (state != null && (state.hasDrawer || state.hasEndDrawer)) {
                state.openDrawer();
              }
            },
            onLogoutTap: null,
          ),
        ),
      ],
    );
  }

  Widget _buildSummarySection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        if (controller.isLoading.value && controller.payments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return PaymentSummaryCard(
          totalIncoming: controller.totalIncoming.value,
          totalOutgoing: controller.totalOutgoing.value,
          netAmount: controller.netAmount.value,
          totalCount: controller.totalCount.value,
          pendingCount: controller.pendingCount.value,
          clearedCount: controller.clearedCount.value, // UPDATED
          failedCount: controller.failedCount.value,
          onTapIncoming: controller.showIncomingPayments,
          onTapOutgoing: controller.showOutgoingPayments,
          onTapPending: controller.showPendingPayments,
          onTapCleared: controller.showClearedPayments, // UPDATED
          onTapFailed: controller.showFailedPayments,
        );
      }),
    );
  }

  Widget _buildPaymentsList(BuildContext context, bool isDark) {
    return Obx(() {
      // Debug the current state
      print(
        'Building payments list - Loading: ${controller.isLoading.value}, Payments: ${controller.payments.length}, Filtered: ${controller.filteredPayments.length}',
      );

      if (controller.isLoading.value && controller.payments.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredPayments.isEmpty) {
        return _buildEmptyState(context, isDark);
      }

      return RefreshIndicator(
        onRefresh: () async {
          try {
            await controller.refreshPayments();
          } catch (e) {
            print('Error during pull to refresh: $e');
          }
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scrollInfo) {
            if (scrollInfo.metrics.pixels ==
                    scrollInfo.metrics.maxScrollExtent &&
                controller.hasMoreData.value &&
                !controller.isLoadingMore.value) {
              controller.loadMore();
            }
            return false;
          },
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            itemCount:
                controller.filteredPayments.length +
                (controller.isLoadingMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == controller.filteredPayments.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final payment = controller.filteredPayments[index];
              return FadeTransition(
                opacity: controller.fadeAnimation,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: controller.animationController,
                          curve: Interval(
                            (index * 0.1).clamp(0.0, 1.0),
                            ((index * 0.1) + 0.2).clamp(0.0, 1.0),
                            curve: Curves.easeOutQuart,
                          ),
                        ),
                      ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PaymentCard(
                      payment: payment,
                      onTap: () => _showPaymentDetails(context, payment),
                      onStatusUpdate: (newStatus) =>
                          _updatePaymentStatus(payment.id, newStatus),
                      onDelete: () => _confirmDelete(context, payment),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    });
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    print('Rendering empty state');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 80,
              color: isDark ? Colors.white30 : Colors.grey[400],
            ),
            const SizedBox(height: 20),
            Text(
              'No Payments Found',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: isDark ? Colors.white60 : Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Create your first payment or adjust your filters',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark ? Colors.white70 : Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => _showCreatePaymentWrapper(context),
              icon: const Icon(Icons.add),
              label: const Text('Create Payment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeService.to.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () async {
                try {
                  await controller.refreshPayments();
                } catch (e) {
                  print('Manual refresh error: $e');
                }
              },
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, ThemeService themeService) {
    return FloatingActionButton.extended(
      onPressed: () => _showCreatePaymentWrapper(context),
      backgroundColor: themeService.primaryColor,
      foregroundColor: Colors.white,
      elevation: 8,
      icon: const Icon(Icons.add),
      label: const Text(
        'New Payment',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  void _showCreatePaymentWrapper(BuildContext context) {
    try {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        isDismissible: true,
        enableDrag: true,
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.payments,
          onPaymentSaved: () async {
            try {
              print('Payment saved, refreshing list...');

              // Ensure we're back on the payments screen
              // Use a more reliable route check
              await Future.delayed(const Duration(milliseconds: 200));

              if (!Get.isRegistered<PaymentController>()) {
                print('Controller not registered, reinitializing...');
                Get.put<PaymentController>(
                  PaymentController(),
                  permanent: true,
                );
              }

              // Refresh payments list
              await controller.refreshPayments();

              // Show success message
              Get.snackbar(
                'Success',
                'Payment saved successfully',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
                duration: const Duration(seconds: 2),
              );
            } catch (e) {
              print('Error refreshing payments after save: $e');
              // Fallback: reload the entire payments list
              try {
                await controller.loadPayments(refresh: true);
              } catch (fallbackError) {
                print('Fallback refresh also failed: $fallbackError');
                Get.snackbar(
                  'Warning',
                  'Payment saved but list refresh failed. Please pull to refresh.',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
              }
            }
          },
        ),
      );
    } catch (e) {
      print('Error showing create payment wrapper: $e');
      Get.snackbar(
        'Error',
        'Failed to open payment form',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _showPaymentDetails(BuildContext context, PaymentModel payment) {
    controller.selectPayment(payment);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildPaymentDetailsSheet(context, payment),
    );
  }

  Widget _buildPaymentDetailsSheet(BuildContext context, PaymentModel payment) {
    final isDark = ThemeService.to.isDarkMode;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: controller
                        .getTypeColor(payment.type)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    payment.isIncoming
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: controller.getTypeColor(payment.type),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment.formattedAmount,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: controller.getTypeColor(payment.type),
                            ),
                      ),
                      Text(
                        '${payment.typeDisplayName} Payment',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: controller
                        .getStatusColor(payment.status)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: controller
                          .getStatusColor(payment.status)
                          .withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    payment.statusDisplayName,
                    style: TextStyle(
                      color: controller.getStatusColor(payment.status),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(
                    'Date',
                    payment.date.toString().split(' ')[0],
                  ),
                  if (payment.method != null)
                    _buildDetailRow(
                      'Payment Method',
                      payment.methodDisplayName,
                    ),
                  if (payment.referenceNo != null)
                    _buildDetailRow('Reference No.', payment.referenceNo!),
                  if (payment.notes != null)
                    _buildDetailRow('Notes', payment.notes!),
                  _buildDetailRow('Currency', payment.currency),
                  _buildDetailRow('Lead ID', payment.leadId.toString()),
                  _buildDetailRow(
                    'Created',
                    payment.createdAt.toString().split('.')[0],
                  ),
                  _buildDetailRow(
                    'Updated',
                    payment.updatedAt.toString().split('.')[0],
                  ),
                ],
              ),
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                if (payment.status == PaymentModel.statusPending) ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _updatePaymentStatus(
                          payment.id,
                          PaymentModel.statusCleared, // UPDATED
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark as Cleared'), // UPDATED
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _updatePaymentStatus(
                          payment.id,
                          PaymentModel.statusFailed,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark as Failed'),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showEditPaymentWrapper(context, payment);
                      },
                      child: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _confirmDelete(context, payment);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Delete'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    final isDark = ThemeService.to.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditPaymentWrapper(BuildContext context, PaymentModel payment) {
    try {
      controller.selectPayment(payment);
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        isDismissible: true,
        enableDrag: true,
        builder: (context) => CrmBottomSheetWrapper(
          type: CrmBottomSheetType.payments,
          existingPayment: payment,
          onPaymentSaved: () async {
            try {
              print('Payment updated, refreshing list...');

              // Ensure we're back on the payments screen
              await Future.delayed(const Duration(milliseconds: 200));

              if (!Get.isRegistered<PaymentController>()) {
                print('Controller not registered, reinitializing...');
                Get.put<PaymentController>(
                  PaymentController(),
                  permanent: true,
                );
              }

              // Refresh payments list and clear selection
              await controller.refreshPayments();
              controller.clearSelection();

              // Show success message
              Get.snackbar(
                'Success',
                'Payment updated successfully',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
                duration: const Duration(seconds: 2),
              );
            } catch (e) {
              print('Error refreshing payments after edit: $e');
              // Fallback: reload the entire payments list
              try {
                await controller.loadPayments(refresh: true);
                controller.clearSelection();
              } catch (fallbackError) {
                print('Fallback refresh also failed: $fallbackError');
                controller.clearSelection();
                Get.snackbar(
                  'Warning',
                  'Payment updated but list refresh failed. Please pull to refresh.',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
              }
            }
          },
        ),
      );
    } catch (e) {
      print('Error showing edit payment wrapper: $e');
      Get.snackbar(
        'Error',
        'Failed to open payment edit form',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Action methods
  void _handleMenuSelection(String value) {
    switch (value) {
      case 'refresh':
        controller.refreshPayments();
        break;
      case 'export':
        controller.exportPayments();
        break;
      case 'clear_filters':
        controller.clearFilters();
        break;
    }
  }

  void _updatePaymentStatus(int paymentId, String newStatus) {
    try {
      controller.updatePaymentStatus(paymentId, newStatus);
    } catch (e) {
      print('Error updating payment status: $e');
      Get.snackbar(
        'Error',
        'Failed to update payment status',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _confirmDelete(BuildContext context, PaymentModel payment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Payment'),
        content: Text(
          'Are you sure you want to delete this payment of ${payment.formattedAmount}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              controller.deletePayment(payment.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
