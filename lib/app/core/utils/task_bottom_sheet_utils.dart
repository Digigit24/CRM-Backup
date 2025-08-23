// lib/core/utils/lead_bottom_sheet_utils.dart

import 'package:flutter/material.dart';
import '../../data/models/lead_model.dart';
import '../../global_widgets/crm_bottom_sheet_wrapper.dart';

class LeadBottomSheetUtils {
  /// Private method to show lead bottom sheet with consistent properties
  static Future<void> _showLeadBottomSheet(
    BuildContext context, {
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    // Use consistent properties for both add and edit modes
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      useSafeArea: true, // Ensures proper handling of system UI
      barrierColor: Colors.black54, // Consistent barrier color
      elevation: 0, // Remove elevation conflicts
      clipBehavior: Clip.antiAlias, // Better rendering
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CrmBottomSheetWrapper(
        type: CrmBottomSheetType.leads,
        existingLead: existingLead,
        onLeadSaved: onLeadSaved,
      ),
    );
  }

  static Future<void> showAddLeadBottomSheet(
    BuildContext context, {
    VoidCallback? onLeadSaved,
  }) async {
    await _showLeadBottomSheet(context, onLeadSaved: onLeadSaved);
  }

  static Future<void> showEditLeadBottomSheet(
    BuildContext context,
    LeadModel lead, {
    VoidCallback? onLeadSaved,
  }) async {
    await _showLeadBottomSheet(
      context,
      existingLead: lead,
      onLeadSaved: onLeadSaved,
    );
  }

  /// Quick helper to show lead form from anywhere in the app
  static Future<void> showLeadForm(
    BuildContext context, {
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    await _showLeadBottomSheet(
      context,
      existingLead: existingLead,
      onLeadSaved: onLeadSaved,
    );
  }
}

// Extension method for easier access from any BuildContext
extension LeadBottomSheetExtension on BuildContext {
  Future<void> showAddLeadSheet({VoidCallback? onLeadSaved}) async {
    await LeadBottomSheetUtils.showAddLeadBottomSheet(
      this,
      onLeadSaved: onLeadSaved,
    );
  }

  Future<void> showEditLeadSheet(
    LeadModel lead, {
    VoidCallback? onLeadSaved,
  }) async {
    await LeadBottomSheetUtils.showEditLeadBottomSheet(
      this,
      lead,
      onLeadSaved: onLeadSaved,
    );
  }

  Future<void> showLeadForm({
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    await LeadBottomSheetUtils.showLeadForm(
      this,
      existingLead: existingLead,
      onLeadSaved: onLeadSaved,
    );
  }
}
