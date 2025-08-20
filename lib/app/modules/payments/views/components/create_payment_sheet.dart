// // lib/app/modules/payments/widgets/create_payment_sheet.dart

// import 'package:crm/app/modules/payments/controllers/payment_controller.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:crm/app/services/theme_service.dart';
// import 'package:crm/app/data/models/payment_model.dart';

// class CreatePaymentSheet extends StatelessWidget {
//   final PaymentController controller;
//   final bool isEdit;
//   final int? leadId;

//   const CreatePaymentSheet({
//     super.key,
//     required this.controller,
//     this.isEdit = false,
//     this.leadId,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isDark = ThemeService.to.isDarkMode;

//     return Container(
//       height: MediaQuery.of(context).size.height * 0.9,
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
//                   isEdit ? 'Edit Payment' : 'Create Payment',
//                   style: Theme.of(context).textTheme.displaySmall?.copyWith(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const Spacer(),
//                 IconButton(
//                   onPressed: () {
//                     controller.clearSelection();
//                     Navigator.of(context).pop();
//                   },
//                   icon: const Icon(Icons.close),
//                 ),
//               ],
//             ),
//           ),

//           const Divider(),

//           // Form content
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Form(
//                 key: controller.formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Payment Type
//                     _buildSectionTitle('Payment Type'),
//                     const SizedBox(height: 12),
//                     _buildTypeSelector(),

//                     const SizedBox(height: 24),

//                     // Amount and Currency
//                     _buildSectionTitle('Amount'),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         Expanded(
//                           flex: 2,
//                           child: TextFormField(
//                             controller: controller.amountController,
//                             keyboardType: TextInputType.number,
//                             decoration: const InputDecoration(
//                               labelText: 'Amount',
//                               prefixText: '₹ ',
//                               border: OutlineInputBorder(),
//                             ),
//                             validator: controller.validateAmount,
//                           ),
//                         ),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             value: controller.currencyController.text.isNotEmpty
//                                 ? controller.currencyController.text
//                                 : PaymentModel.currencyINR,
//                             decoration: const InputDecoration(
//                               labelText: 'Currency',
//                               border: OutlineInputBorder(),
//                             ),
//                             items: controller.currencies
//                                 .where((currency) => currency != 'all')
//                                 .map(
//                                   (currency) => DropdownMenuItem(
//                                     value: currency,
//                                     child: Text(currency),
//                                   ),
//                                 )
//                                 .toList(),
//                             onChanged: (value) {
//                               if (value != null) {
//                                 controller.currencyController.text = value;
//                               }
//                             },
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 24),

//                     // Payment Method
//                     _buildSectionTitle('Payment Method'),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: controller.methodController.text.isNotEmpty
//                           ? controller.methodController.text
//                           : null,
//                       decoration: const InputDecoration(
//                         labelText: 'Payment Method',
//                         border: OutlineInputBorder(),
//                       ),
//                       items: controller.paymentMethods
//                           .where((method) => method != 'all')
//                           .map(
//                             (method) => DropdownMenuItem(
//                               value: method,
//                               child: Text(_getMethodDisplayName(method)),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (value) {
//                         controller.methodController.text = value ?? '';
//                       },
//                     ),

//                     const SizedBox(height: 24),

//                     // Date
//                     _buildSectionTitle('Date'),
//                     const SizedBox(height: 12),
//                     TextFormField(
//                       controller: controller.dateController,
//                       readOnly: true,
//                       decoration: const InputDecoration(
//                         labelText: 'Payment Date',
//                         suffixIcon: Icon(Icons.calendar_today),
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: controller.validateDate,
//                       onTap: () => _selectDate(context),
//                     ),

//                     const SizedBox(height: 24),

//                     // Status
//                     _buildSectionTitle('Status'),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: controller.statusController.text.isNotEmpty
//                           ? controller.statusController.text
//                           : PaymentModel.statusCompleted,
//                       decoration: const InputDecoration(
//                         labelText: 'Payment Status',
//                         border: OutlineInputBorder(),
//                       ),
//                       items: controller.paymentStatuses
//                           .where((status) => status != 'all')
//                           .map(
//                             (status) => DropdownMenuItem(
//                               value: status,
//                               child: Text(_getStatusDisplayName(status)),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (value) {
//                         if (value != null) {
//                           controller.statusController.text = value;
//                         }
//                       },
//                     ),

//                     const SizedBox(height: 24),

//                     // Reference Number
//                     _buildSectionTitle('Reference Number (Optional)'),
//                     const SizedBox(height: 12),
//                     TextFormField(
//                       controller: controller.referenceController,
//                       decoration: const InputDecoration(
//                         labelText: 'Reference Number',
//                         hintText: 'Transaction ID, Check Number, etc.',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),

//                     const SizedBox(height: 24),

//                     // Notes
//                     _buildSectionTitle('Notes (Optional)'),
//                     const SizedBox(height: 12),
//                     TextFormField(
//                       controller: controller.notesController,
//                       maxLines: 3,
//                       decoration: const InputDecoration(
//                         labelText: 'Notes',
//                         hintText: 'Additional information about this payment',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),

//                     const SizedBox(height: 32),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Action buttons
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: () {
//                       controller.clearSelection();
//                       Navigator.of(context).pop();
//                     },
//                     style: OutlinedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: const Text('Cancel'),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Obx(
//                     () => ElevatedButton(
//                       onPressed: controller.isCreating.value
//                           ? null
//                           : () => controller.createPayment(leadId: leadId),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: ThemeService.to.primaryColor,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: controller.isCreating.value
//                           ? const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation<Color>(
//                                   Colors.white,
//                                 ),
//                               ),
//                             )
//                           : Text(
//                               isEdit ? 'Update Payment' : 'Create Payment',
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 16,
//                               ),
//                             ),
//                     ),
//                   ),
//                 ),
//               ],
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

//   Widget _buildTypeSelector() {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildTypeCard(
//             title: 'Incoming',
//             subtitle: 'Money received',
//             icon: Icons.arrow_downward,
//             color: Colors.green,
//             isSelected:
//                 controller.typeController.text == PaymentModel.typeIncoming,
//             onTap: () =>
//                 controller.typeController.text = PaymentModel.typeIncoming,
//           ),
//         ),
//         const SizedBox(width: 16),
//         Expanded(
//           child: _buildTypeCard(
//             title: 'Outgoing',
//             subtitle: 'Money paid',
//             icon: Icons.arrow_upward,
//             color: Colors.red,
//             isSelected:
//                 controller.typeController.text == PaymentModel.typeOutgoing,
//             onTap: () =>
//                 controller.typeController.text = PaymentModel.typeOutgoing,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTypeCard({
//     required String title,
//     required String subtitle,
//     required IconData icon,
//     required Color color,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     final isDark = ThemeService.to.isDarkMode;

//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: isSelected
//               ? color.withOpacity(0.1)
//               : (isDark ? Colors.grey[800] : Colors.grey[100]),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: isSelected
//                 ? color
//                 : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
//             width: isSelected ? 2 : 1,
//           ),
//         ),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? color.withOpacity(0.2)
//                     : (isDark ? Colors.grey[700] : Colors.grey[200]),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(
//                 icon,
//                 color: isSelected ? color : Colors.grey[600],
//                 size: 24,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               title,
//               style: TextStyle(
//                 fontWeight: FontWeight.w600,
//                 color: isSelected ? color : null,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               subtitle,
//               style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _selectDate(BuildContext context) async {
//     final date = await showDatePicker(
//       context: context,
//       initialDate: controller.dateController.text.isNotEmpty
//           ? DateTime.parse(controller.dateController.text)
//           : DateTime.now(),
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//     );

//     if (date != null) {
//       controller.dateController.text = date.toIso8601String().split('T')[0];
//     }
//   }

//   String _getMethodDisplayName(String method) {
//     switch (method) {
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

//   String _getStatusDisplayName(String status) {
//     switch (status) {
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
// }
