import 'package:flutter/material.dart';
import '../data/models/lead_activity_model.dart';
import '../data/repositories/lead_activity_repository.dart';

class LeadActivityFormBottomSheet extends StatefulWidget {
  final LeadActivityModel? existingActivity; // For editing existing activities
  final int? leadId; // For creating new activities for a specific lead
  final VoidCallback? onActivitySaved; // Callback when activity is saved

  const LeadActivityFormBottomSheet({
    super.key,
    this.existingActivity,
    this.leadId,
    this.onActivitySaved,
  });

  @override
  State<LeadActivityFormBottomSheet> createState() =>
      _LeadActivityFormBottomSheetState();
}

class _LeadActivityFormBottomSheetState
    extends State<LeadActivityFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _activityRepository = LeadActivityRepository();

  // Controllers for form fields
  late final TextEditingController _contentController;
  late final TextEditingController _leadIdController;
  late final TextEditingController _createdByController;

  // Meta fields controllers
  late final TextEditingController _durationController;
  late final TextEditingController _recordingUrlController;
  late final TextEditingController _channelController;
  late final TextEditingController _directionController;
  late final TextEditingController _toController;
  late final TextEditingController _subjectController;
  late final TextEditingController _messageIdController;
  late final TextEditingController _filenameController;

  // Dropdown values
  String _selectedActivityType = LeadActivityModel.typeNote;
  DateTime? _nextFollowUpAt;

  bool _isLoading = false;

  // Activity type options
  final List<Map<String, String>> _activityTypeOptions = [
    {'value': LeadActivityModel.typeCall, 'label': 'Call', 'icon': '📞'},
    {'value': LeadActivityModel.typeEmail, 'label': 'Email', 'icon': '📧'},
    {'value': LeadActivityModel.typeMeeting, 'label': 'Meeting', 'icon': '🤝'},
    {'value': LeadActivityModel.typeNote, 'label': 'Note', 'icon': '📝'},
    {'value': LeadActivityModel.typeTask, 'label': 'Task', 'icon': '✅'},
    {
      'value': LeadActivityModel.typeFollowUp,
      'label': 'Follow Up',
      'icon': '🔄',
    },
    {'value': LeadActivityModel.typeDemo, 'label': 'Demo', 'icon': '🎥'},
    {
      'value': LeadActivityModel.typeProposal,
      'label': 'Proposal',
      'icon': '📄',
    },
    {
      'value': LeadActivityModel.typeContract,
      'label': 'Contract',
      'icon': '📋',
    },
    {
      'value': LeadActivityModel.typeStatusChange,
      'label': 'Status Change',
      'icon': '🔄',
    },
    {'value': LeadActivityModel.typeSms, 'label': 'SMS', 'icon': '💬'},
    {
      'value': LeadActivityModel.typeWhatsapp,
      'label': 'WhatsApp',
      'icon': '📱',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final activity = widget.existingActivity;

    _contentController = TextEditingController(text: activity?.content ?? '');
    _leadIdController = TextEditingController(
      text: (activity?.leadId ?? widget.leadId ?? '').toString(),
    );
    _createdByController = TextEditingController(
      text: activity?.createdBy ?? '',
    );

    // Meta fields controllers
    _durationController = TextEditingController(
      text: activity?.durationSec?.toString() ?? '',
    );
    _recordingUrlController = TextEditingController(
      text: activity?.recordingUrl ?? '',
    );
    _channelController = TextEditingController(text: activity?.channel ?? '');
    _directionController = TextEditingController(
      text: activity?.direction ?? '',
    );
    _toController = TextEditingController(text: activity?.to ?? '');
    _subjectController = TextEditingController(text: activity?.subject ?? '');
    _messageIdController = TextEditingController(
      text: activity?.messageId ?? '',
    );
    _filenameController = TextEditingController(text: activity?.filename ?? '');

    if (activity != null) {
      _selectedActivityType = activity.activityType;
      _nextFollowUpAt = activity.nextFollowUpAt;
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _leadIdController.dispose();
    _createdByController.dispose();
    _durationController.dispose();
    _recordingUrlController.dispose();
    _channelController.dispose();
    _directionController.dispose();
    _toController.dispose();
    _subjectController.dispose();
    _messageIdController.dispose();
    _filenameController.dispose();
    super.dispose();
  }

  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final leadId = int.tryParse(_leadIdController.text.trim());
      if (leadId == null) {
        throw Exception('Invalid Lead ID');
      }

      // Prepare meta data based on activity type
      final meta = <String, dynamic>{};

      // Add relevant meta fields based on activity type
      if (_selectedActivityType == LeadActivityModel.typeCall) {
        if (_durationController.text.trim().isNotEmpty) {
          final duration = int.tryParse(_durationController.text.trim());
          if (duration != null) meta['duration_sec'] = duration;
        }
        if (_recordingUrlController.text.trim().isNotEmpty) {
          meta['recording_url'] = _recordingUrlController.text.trim();
        }
        if (_directionController.text.trim().isNotEmpty) {
          meta['direction'] = _directionController.text.trim();
        }
      } else if (_selectedActivityType == LeadActivityModel.typeEmail) {
        if (_toController.text.trim().isNotEmpty) {
          meta['to'] = _toController.text.trim();
        }
        if (_subjectController.text.trim().isNotEmpty) {
          meta['subject'] = _subjectController.text.trim();
        }
        if (_messageIdController.text.trim().isNotEmpty) {
          meta['message_id'] = _messageIdController.text.trim();
        }
      } else if (_selectedActivityType == LeadActivityModel.typeMeeting) {
        if (_durationController.text.trim().isNotEmpty) {
          final duration = int.tryParse(_durationController.text.trim());
          if (duration != null) meta['duration_sec'] = duration;
        }
        if (_channelController.text.trim().isNotEmpty) {
          meta['meeting_type'] = _channelController.text.trim();
        }
      } else if (_selectedActivityType == LeadActivityModel.typeNote) {
        if (_channelController.text.trim().isNotEmpty) {
          meta['channel'] = _channelController.text.trim();
        }
      }

      // Add filename if provided for any type
      if (_filenameController.text.trim().isNotEmpty) {
        meta['filename'] = _filenameController.text.trim();
      }

      if (widget.existingActivity != null) {
        // Update existing activity
        final updates = <String, dynamic>{
          'content': _contentController.text.trim(),
          'activity_type': _selectedActivityType,
          'created_by': _createdByController.text.trim(),
          'next_follow_up_at': _nextFollowUpAt?.toIso8601String(),
          'meta': meta.isNotEmpty ? meta : null,
        };

        await _activityRepository.updateActivity(
          widget.existingActivity!.id,
          updates,
        );
      } else {
        // Create new activity using the appropriate method based on type
        switch (_selectedActivityType) {
          case LeadActivityModel.typeCall:
            await _activityRepository.createCallActivity(
              leadId: leadId,
              content: _contentController.text.trim(),
              createdBy: _createdByController.text.trim(),
              durationSec: int.tryParse(_durationController.text.trim()),
              recordingUrl: _recordingUrlController.text.trim().isEmpty
                  ? null
                  : _recordingUrlController.text.trim(),
              nextFollowUpAt: _nextFollowUpAt,
            );
            break;
          case LeadActivityModel.typeEmail:
            await _activityRepository.createEmailActivity(
              leadId: leadId,
              content: _contentController.text.trim(),
              createdBy: _createdByController.text.trim(),
              to: _toController.text.trim().isEmpty
                  ? null
                  : _toController.text.trim(),
              subject: _subjectController.text.trim().isEmpty
                  ? null
                  : _subjectController.text.trim(),
              messageId: _messageIdController.text.trim().isEmpty
                  ? null
                  : _messageIdController.text.trim(),
              nextFollowUpAt: _nextFollowUpAt,
            );
            break;
          case LeadActivityModel.typeMeeting:
            await _activityRepository.createMeetingActivity(
              leadId: leadId,
              content: _contentController.text.trim(),
              createdBy: _createdByController.text.trim(),
              durationSec: int.tryParse(_durationController.text.trim()),
              meetingType: _channelController.text.trim().isEmpty
                  ? null
                  : _channelController.text.trim(),
              nextFollowUpAt: _nextFollowUpAt,
            );
            break;
          case LeadActivityModel.typeNote:
            await _activityRepository.createNoteActivity(
              leadId: leadId,
              content: _contentController.text.trim(),
              createdBy: _createdByController.text.trim(),
              channel: _channelController.text.trim().isEmpty
                  ? null
                  : _channelController.text.trim(),
              nextFollowUpAt: _nextFollowUpAt,
            );
            break;
          default:
            // For other activity types, use the general create method
            final activity = LeadActivityModel(
              id: 0,
              leadId: leadId,
              activityType: _selectedActivityType,
              content: _contentController.text.trim(),
              meta: meta.isNotEmpty ? meta : null,
              createdBy: _createdByController.text.trim(),
              createdAt: DateTime.now(),
              nextFollowUpAt: _nextFollowUpAt,
            );
            await _activityRepository.createActivity(activity);
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        widget.onActivitySaved?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingActivity != null
                  ? 'Activity updated successfully!'
                  : 'Activity created successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving activity: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectFollowUpDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate:
          _nextFollowUpAt ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_nextFollowUpAt ?? DateTime.now()),
      );

      if (time != null) {
        setState(() {
          _nextFollowUpAt = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Widget _buildMetaFields() {
    switch (_selectedActivityType) {
      case LeadActivityModel.typeCall:
        return Column(
          children: [
            _buildTextFormField(
              controller: _durationController,
              label: "Duration (seconds)",
              icon: Icons.timer,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _buildTextFormField(
              controller: _recordingUrlController,
              label: "Recording URL",
              icon: Icons.record_voice_over,
            ),
            const SizedBox(height: 12),
            _buildTextFormField(
              controller: _directionController,
              label: "Direction (inbound/outbound)",
              icon: Icons.call_made,
            ),
          ],
        );
      case LeadActivityModel.typeEmail:
        return Column(
          children: [
            _buildTextFormField(
              controller: _toController,
              label: "To (Recipient)",
              icon: Icons.person,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            _buildTextFormField(
              controller: _subjectController,
              label: "Subject",
              icon: Icons.subject,
            ),
            const SizedBox(height: 12),
            _buildTextFormField(
              controller: _messageIdController,
              label: "Message ID",
              icon: Icons.fingerprint,
            ),
          ],
        );
      case LeadActivityModel.typeMeeting:
        return Column(
          children: [
            _buildTextFormField(
              controller: _durationController,
              label: "Duration (seconds)",
              icon: Icons.timer,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _buildTextFormField(
              controller: _channelController,
              label: "Meeting Type (video/in-person/phone)",
              icon: Icons.meeting_room,
            ),
          ],
        );
      case LeadActivityModel.typeNote:
        return _buildTextFormField(
          controller: _channelController,
          label: "Channel/Source",
          icon: Icons.source,
        );
      default:
        return _buildTextFormField(
          controller: _channelController,
          label: "Additional Info",
          icon: Icons.info,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.existingActivity != null
                    ? "Edit Activity"
                    : "Add New Activity",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Form
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Basic Information Section
                    _buildSectionHeader("Basic Information"),
                    _buildTextFormField(
                      controller: _leadIdController,
                      label: "Lead ID",
                      icon: Icons.link,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.trim().isEmpty == true)
                          return 'Lead ID is required';
                        if (int.tryParse(value!) == null)
                          return 'Enter valid Lead ID';
                        return null;
                      },
                      enabled:
                          widget.existingActivity ==
                          null, // Only editable for new activities
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownField<String>(
                      value: _selectedActivityType,
                      label: "Activity Type",
                      icon: Icons.category,
                      items: _activityTypeOptions
                          .map(
                            (type) => DropdownMenuItem(
                              value: type['value']!,
                              child: Row(
                                children: [
                                  Text(
                                    type['icon']!,
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(type['label']!),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedActivityType = value!),
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _contentController,
                      label: "Content/Description",
                      icon: Icons.description,
                      maxLines: 4,
                      validator: (value) => value?.trim().isEmpty == true
                          ? 'Content is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _createdByController,
                      label: "Created By (User ID)",
                      icon: Icons.person,
                      validator: (value) => value?.trim().isEmpty == true
                          ? 'Created by is required'
                          : null,
                    ),

                    const SizedBox(height: 24),

                    // Activity-specific Meta Fields
                    _buildSectionHeader("Activity Details"),
                    _buildMetaFields(),

                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _filenameController,
                      label: "Filename/Attachment (Optional)",
                      icon: Icons.attach_file,
                    ),

                    const SizedBox(height: 24),

                    // Follow-up Section
                    _buildSectionHeader("Follow-up (Optional)"),
                    InkWell(
                      onTap: _selectFollowUpDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _nextFollowUpAt != null
                                  ? 'Follow-up: ${_nextFollowUpAt!.day}/${_nextFollowUpAt!.month}/${_nextFollowUpAt!.year} at ${_nextFollowUpAt!.hour}:${_nextFollowUpAt!.minute.toString().padLeft(2, '0')}'
                                  : 'Select Next Follow-up Date & Time',
                              style: TextStyle(
                                color: _nextFollowUpAt != null
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                            if (_nextFollowUpAt != null) ...[
                              const Spacer(),
                              IconButton(
                                onPressed: () =>
                                    setState(() => _nextFollowUpAt = null),
                                icon: const Icon(Icons.clear, size: 20),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveActivity,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      widget.existingActivity != null
                          ? "Update Activity"
                          : "Save Activity",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
      ),
    );
  }
}
