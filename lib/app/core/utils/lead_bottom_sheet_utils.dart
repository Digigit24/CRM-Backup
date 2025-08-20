// lib/core/utils/lead_bottom_sheet_utils.dart

import 'package:flutter/material.dart';
import '../../data/models/lead_model.dart';
import '../../global_widgets/crm_bottom_sheet_wrapper.dart';

class LeadBottomSheetUtils {
  static Future<void> showAddLeadBottomSheet(
    BuildContext context, {
    VoidCallback? onLeadSaved,
  }) async {
    // Show the CrmBottomSheetWrapper for adding new lead
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => CrmBottomSheetWrapper(
        type: CrmBottomSheetType.leads,
        onLeadSaved: onLeadSaved,
      ),
    );
  }

  static Future<void> showEditLeadBottomSheet(
    BuildContext context,
    LeadModel lead, {
    VoidCallback? onLeadSaved,
  }) async {
    // Show the CrmBottomSheetWrapper for editing existing lead
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => CrmBottomSheetWrapper(
        type: CrmBottomSheetType.leads,
        existingLead: lead, // Pass the existing lead for editing
        onLeadSaved: onLeadSaved,
      ),
    );
  }

  /// Quick helper to show lead form from anywhere in the app
  static Future<void> showLeadForm(
    BuildContext context, {
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    if (existingLead != null) {
      await showEditLeadBottomSheet(
        context,
        existingLead,
        onLeadSaved: onLeadSaved,
      );
    } else {
      await showAddLeadBottomSheet(context, onLeadSaved: onLeadSaved);
    }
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
