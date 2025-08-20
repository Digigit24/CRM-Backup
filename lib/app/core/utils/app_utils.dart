// // lib/app/utils/bottom_sheet_utils.dart

// import 'package:flutter/material.dart';
// import '../../data/models/lead_model.dart';
// import '../../global_widgets/lead_form_bottom_sheet.dart';

// class BottomSheetUtils {
//   static Future<void> showLeadForm({
//     required BuildContext context,
//     LeadModel? lead,
//     required Function(LeadModel) onSave,
//     required Function(int, Map<String, dynamic>) onUpdate,
//   }) {
//     return showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       enableDrag: true,
//       isDismissible: true,
//       useSafeArea: true,
//       builder: (context) => DraggableScrollableSheet(
//         initialChildSize: 0.5,
//         minChildSize: 0.5,
//         maxChildSize: 1.0,
//         expand: false,
//         snap: true,
//         snapSizes: const [0.5, 0.7, 1.0],
//         builder: (context, scrollController) => LeadFormBottomSheet(
//           lead: lead,
//           onSave: onSave,
//           onUpdate: onUpdate,
//           scrollController: scrollController,
//         ),
//       ),
//     );
//   }
// }
