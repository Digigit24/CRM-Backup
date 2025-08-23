// lib/core/utils/lead_bottom_sheet_utils.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/models/lead_model.dart';
import '../../global_widgets/global_bottom_sheet_handler.dart';

class LeadBottomSheetUtils {
  /// Show lead bottom sheet using global handler
  static Future<void> _showLeadBottomSheet(
    BuildContext context, {
    LeadModel? existingLead,
    VoidCallback? onLeadSaved,
  }) async {
    // Use the global extension method
    await context.showGlobalLeadForm(
      existingLead: existingLead,
      onLeadSaved: onLeadSaved,
    );
  }

  static Future<void> showAddLeadBottomSheet(
    BuildContext context, {
    VoidCallback? onLeadSaved,
  }) async {
    HapticFeedback.lightImpact();
    await _showLeadBottomSheet(context, onLeadSaved: onLeadSaved);
  }

  static Future<void> showEditLeadBottomSheet(
    BuildContext context,
    LeadModel lead, {
    VoidCallback? onLeadSaved,
  }) async {
    HapticFeedback.lightImpact();
    await _showLeadBottomSheet(
      context,
      existingLead: lead,
      onLeadSaved: onLeadSaved,
    );
  }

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
