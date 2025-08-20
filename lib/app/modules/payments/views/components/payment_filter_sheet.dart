// // lib/app/modules/payments/widgets/payment_filter_sheet.dart

// import 'package:crm/app/modules/payments/controllers/payment_controller.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:crm/app/services/theme_service.dart';
// import 'package:crm/app/data/models/payment_model.dart';

// class PaymentFilterSheet extends StatelessWidget {
//   final PaymentController controller;

//   const PaymentFilterSheet({super.key, required this.controller});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = ThemeService.to.isDarkMode;

//     return Container(
//       height: MediaQuery.of(context).size.height * 0.8,
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: Column(
//         children: [
//           // Handle bar
//           Container(
//             width: 40,
//             height: 4,
//             margin: const EdgeInsets.symmetric(vertical: 12),
//             decoration: BoxDecoration(
//               color: Colors.grey[400],
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),

//           // Header
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               children: [
//                 Text(
//                   'Filter Payments',
//                   style: Theme.of(context).textTheme.displaySmall?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const Spacer(),
//                 TextButton(
//                   onPressed: () {
//                     controller.clearFilters();
//                     Navigator.of(context).pop();
//                   },
//                   child: const Text('Clear All'),
//                 ),
//               ],
//             ),
//           ),

//           const Divider(),

//           // Filter content
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Payment Type
//                   _buildSectionTitle('Payment Type'),
//                   const SizedBox(height: 12),
//                   Obx(
//                     () => _buildChipGroup(
//                       options: controller.paymentTypes,
//                       selectedValue: controller.selectedType.value,
//                       onChanged: (value) =>
//                           controller.selectedType.value = value,
//                       getDisplayName: (value) => _getTypeDisplayName(value),
//                     ),
//                   ),

//                   const SizedBox(height: 24),

//                   // Payment Status
//                   _buildSectionTitle('Payment Status'),
//                   const SizedBox(height: 12),
//                   Obx(
//                     () => _buildChipGroup(
//                       options: controller.paymentStatuses,
//                       selectedValue: controller.selectedStatus.value,
//                       onChanged: (value) =>
//                           controller.selectedStatus.value = value,
//                       getDisplayName: (value) => _getStatusDisplayName(value),
//                     ),
//                   ),

//                   const SizedBox(height: 24),

//                   // Payment Method
//                   _buildSectionTitle('Payment Method'),
//                   const SizedBox(height: 12),
//                   Obx(
//                     () => _buildChipGroup(
//                       options: controller.paymentMethods,
//                       selectedValue: controller.selectedMethod.value,
//                       onChanged: (value) =>
//                           controller.selectedMethod.value = value,
//                       getDisplayName: (value) => _getMethodDisplayName(value),
//                     ),
//                   ),

//                   const SizedBox(height: 24),

//                   // Currency
//                   _buildSectionTitle('Currency'),
//                   const SizedBox(height: 12),
//                   Obx(
//                     () => _buildChipGroup(
//                       options: controller.currencies,
//                       selectedValue: controller.selectedCurrency.value,
//                       onChanged: (value) =>
//                           controller.selectedCurrency.value = value,
//                       getDisplayName: (value) => value == 'all' ? 'All' : value,
//                     ),
//                   ),

//                   const SizedBox(height: 24),

//                   // Date Range
//                   _buildSectionTitle('Date Range'),
//                   const SizedBox(height: 12),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildDateField(
//                           label: 'Start Date',
//                           value: controller.startDate.value,
//                           onChanged: (date) =>
//                               controller.startDate.value = date,
//                           context: context,
//                         ),
//                       ),
//                       const SizedBox(width: 16),
//                       Expanded(
//                         child: _buildDateField(
//                           label: 'End Date',
//                           value: controller.endDate.value,
//                           onChanged: (date) => controller.endDate.value = date,
//                           context: context,
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 24),

//                   // Amount Range
//                   _buildSectionTitle('Amount Range'),
//                   const SizedBox(height: 12),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildAmountField(
//                           label: 'Min Amount',
//                           value: controller.minAmount.value,
//                           onChanged: (amount) =>
//                               controller.minAmount.value = amount!,
//                         ),
//                       ),
//                       const SizedBox(width: 16),
//                       Expanded(
//                         child: _buildAmountField(
//                           label: 'Max Amount',
//                           value: controller.maxAmount.value == double.infinity
//                               ? null
//                               : controller.maxAmount.value,
//                           onChanged: (amount) => controller.maxAmount.value =
//                               amount ?? double.infinity,
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 32),

//                   // Quick Filter Buttons
//                   _buildSectionTitle('Quick Filters'),
//                   const SizedBox(height: 12),
//                   Wrap(
//                     spacing: 8,
//                     runSpacing: 8,
//                     children: [
//                       _buildQuickFilterButton(
//                         'Recent (30 days)',
//                         Icons.access_time,
//                         controller.showRecentPayments,
//                       ),
//                       _buildQuickFilterButton(
//                         'Pending Only',
//                         Icons.pending,
//                         controller.showPendingPayments,
//                       ),
//                       _buildQuickFilterButton(
//                         'Completed Only',
//                         Icons.check_circle,
//                         controller.showCompletedPayments,
//                       ),
//                       _buildQuickFilterButton(
//                         'Failed Only',
//                         Icons.error,
//                         controller.showFailedPayments,
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // Apply button
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: ThemeService.to.primaryColor,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: const Text(
//                   'Apply Filters',
//                   style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Text(
//       title,
//       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//     );
//   }

//   Widget _buildChipGroup({
//     required List<String> options,
//     required String selectedValue,
//     required Function(String) onChanged,
//     required String Function(String) getDisplayName,
//   }) {
//     return Wrap(
//       spacing: 8,
//       runSpacing: 8,
//       children: options.map((option) {
//         final isSelected = selectedValue == option;
//         return FilterChip(
//           label: Text(getDisplayName(option)),
//           selected: isSelected,
//           onSelected: (selected) => onChanged(option),
//           backgroundColor: Colors.grey[200],
//           selectedColor: ThemeService.to.primaryColor.withOpacity(0.2),
//           checkmarkColor: ThemeService.to.primaryColor,
//           labelStyle: TextStyle(
//             color: isSelected ? ThemeService.to.primaryColor : Colors.black87,
//             fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
//           ),
//         );
//       }).toList(),
//     );
//   }

//   Widget _buildDateField({
//     required String label,
//     required DateTime? value,
//     required Function(DateTime?) onChanged,
//     required BuildContext context,
//   }) {
//     return TextFormField(
//       readOnly: true,
//       decoration: InputDecoration(
//         labelText: label,
//         suffixIcon: const Icon(Icons.calendar_today),
//         border: const OutlineInputBorder(),
//       ),
//       controller: TextEditingController(
//         text: value?.toString().split(' ')[0] ?? '',
//       ),
//       onTap: () async {
//         final date = await showDatePicker(
//           context: context,
//           initialDate: value ?? DateTime.now(),
//           firstDate: DateTime(2020),
//           lastDate: DateTime.now().add(const Duration(days: 365)),
//         );
//         onChanged(date);
//       },
//     );
//   }

//   Widget _buildAmountField({
//     required String label,
//     required double? value,
//     required Function(double?) onChanged,
//   }) {
//     return TextFormField(
//       decoration: InputDecoration(
//         labelText: label,
//         prefixText: '₹ ',
//         border: const OutlineInputBorder(),
//       ),
//       keyboardType: TextInputType.number,
//       controller: TextEditingController(text: value?.toString() ?? ''),
//       onChanged: (text) {
//         final amount = double.tryParse(text);
//         onChanged(amount);
//       },
//     );
//   }

//   Widget _buildQuickFilterButton(
//     String label,
//     IconData icon,
//     VoidCallback onPressed,
//   ) {
//     return OutlinedButton.icon(
//       onPressed: () {
//         onPressed();
//         Navigator.of(Get.context!).pop();
//       },
//       icon: Icon(icon, size: 16),
//       label: Text(label),
//       style: OutlinedButton.styleFrom(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       ),
//     );
//   }

//   String _getTypeDisplayName(String type) {
//     switch (type) {
//       case 'all':
//         return 'All';
//       case PaymentModel.typeIncoming:
//         return 'Incoming';
//       case PaymentModel.typeOutgoing:
//         return 'Outgoing';
//       default:
//         return type;
//     }
//   }

//   String _getStatusDisplayName(String status) {
//     switch (status) {
//       case 'all':
//         return 'All';
//       case PaymentModel.statusPending:
//         return 'Pending';
//       case PaymentModel.statusCompleted:
//         return 'Completed';
//       case PaymentModel.statusFailed:
//         return 'Failed';
//       case PaymentModel.statusRefunded:
//         return 'Refunded';
//       default:
//         return status;
//     }
//   }

//   String _getMethodDisplayName(String method) {
//     switch (method) {
//       case 'all':
//         return 'All';
//       case PaymentModel.methodCash:
//         return 'Cash';
//       case PaymentModel.methodBankTransfer:
//         return 'Bank Transfer';
//       case PaymentModel.methodUpi:
//         return 'UPI';
//       case PaymentModel.methodCard:
//         return 'Card';
//       case PaymentModel.methodCheque:
//         return 'Cheque';
//       case PaymentModel.methodOnline:
//         return 'Online';
//       case PaymentModel.methodWallet:
//         return 'Wallet';
//       default:
//         return method;
//     }
//   }
// }
