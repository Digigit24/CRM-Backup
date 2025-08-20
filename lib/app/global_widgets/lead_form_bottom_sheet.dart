import 'package:flutter/material.dart';
import '../data/models/lead_model.dart';
import '../data/repositories/lead_repository.dart';

class LeadFormBottomSheet extends StatefulWidget {
  final LeadModel? existingLead; // For editing existing leads
  final VoidCallback? onLeadSaved; // Callback when lead is saved

  const LeadFormBottomSheet({super.key, this.existingLead, this.onLeadSaved});

  @override
  State<LeadFormBottomSheet> createState() => _LeadFormBottomSheetState();
}

class _LeadFormBottomSheetState extends State<LeadFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _leadRepository = LeadRepository();

  // Controllers for form fields
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _companyController;
  late final TextEditingController _titleController;
  late final TextEditingController _valueAmountController;
  late final TextEditingController _sourceController;
  late final TextEditingController _ownerUserIdController;
  late final TextEditingController _notesController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _countryController;
  late final TextEditingController _postalCodeController;

  // Dropdown values
  String _selectedPriority = 'MEDIUM';
  String _selectedCurrency = 'INR';
  int _selectedStatusId = 1;
  DateTime? _nextFollowUpDate;

  bool _isLoading = false;

  // Priority options
  final List<String> _priorityOptions = ['LOW', 'MEDIUM', 'HIGH'];

  // Currency options
  final List<String> _currencyOptions = ['INR', 'USD'];

  // Status options (you may want to fetch these from your database)
  final List<Map<String, dynamic>> _statusOptions = [
    {'id': 1, 'name': 'New'},
    {'id': 2, 'name': 'Contacted'},
    {'id': 3, 'name': 'Qualified'},
    {'id': 4, 'name': 'Proposal'},
    {'id': 5, 'name': 'Closed Won'},
    {'id': 6, 'name': 'Closed Lost'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final lead = widget.existingLead;

    _nameController = TextEditingController(text: lead?.name ?? '');
    _phoneController = TextEditingController(text: lead?.phone ?? '');
    _emailController = TextEditingController(text: lead?.email ?? '');
    _companyController = TextEditingController(text: lead?.company ?? '');
    _titleController = TextEditingController(text: lead?.title ?? '');
    _valueAmountController = TextEditingController(
      text: lead?.valueAmount == null ? '' : lead!.valueAmount.toString(),
    );
    _sourceController = TextEditingController(text: lead?.source ?? '');
    _ownerUserIdController = TextEditingController(
      text: lead?.ownerUserId ?? '',
    );
    _notesController = TextEditingController(text: lead?.notes ?? '');
    _cityController = TextEditingController(text: lead?.city ?? '');
    _stateController = TextEditingController(text: lead?.state ?? '');
    _countryController = TextEditingController(text: lead?.country ?? '');
    _postalCodeController = TextEditingController(text: lead?.postalCode ?? '');

    if (lead != null) {
      _selectedPriority = lead.priority;
      _selectedCurrency = lead.valueCurrency;
      _selectedStatusId = lead.statusId;
      _nextFollowUpDate = lead.nextFollowUpAt;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _titleController.dispose();
    _valueAmountController.dispose();
    _sourceController.dispose();
    _ownerUserIdController.dispose();
    _notesController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _saveLead() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final valueAmountText = _valueAmountController.text.trim();
      final valueAmount = valueAmountText.isEmpty
          ? 0.0
          : (double.tryParse(valueAmountText) ?? 0.0);

      final lead = LeadModel(
        id: widget.existingLead?.id ?? 0, // 0 for new leads
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        company: _companyController.text.trim(),
        title: _titleController.text.trim().isEmpty
            ? null
            : _titleController.text.trim(),
        statusId: _selectedStatusId,
        priority: _selectedPriority,
        valueAmount: valueAmount,
        valueCurrency: _selectedCurrency,
        source: _sourceController.text.trim().isEmpty
            ? null
            : _sourceController.text.trim(),
        ownerUserId: _ownerUserIdController.text.trim().isEmpty
            ? null
            : _ownerUserIdController.text.trim(),
        nextFollowUpAt: _nextFollowUpDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        city: _cityController.text.trim().isEmpty
            ? null
            : _cityController.text.trim(),
        state: _stateController.text.trim().isEmpty
            ? null
            : _stateController.text.trim(),
        country: _countryController.text.trim().isEmpty
            ? null
            : _countryController.text.trim(),
        postalCode: _postalCodeController.text.trim().isEmpty
            ? null
            : _postalCodeController.text.trim(),
        createdAt: widget.existingLead?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.existingLead != null) {
        await _leadRepository.updateLead(
          widget.existingLead!.id,
          lead.toJson(),
        );
      } else {
        await _leadRepository.insertLead(lead);
      }

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingLead != null
                  ? 'Lead updated successfully!'
                  : 'Lead created successfully!',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Call the callback (this will handle navigation in the wrapper)
        widget.onLeadSaved?.call();
      }
    } catch (e) {
      print('Save lead error: $e'); // Debug logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving lead: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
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
    try {
      final date = await showDatePicker(
        context: context,
        initialDate:
            _nextFollowUpDate ?? DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );

      if (date != null) {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(
            _nextFollowUpDate ?? DateTime.now(),
          ),
        );

        if (time != null) {
          setState(() {
            _nextFollowUpDate = DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            );
          });
        }
      }
    } catch (e) {
      print('Error selecting follow-up date: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting date: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
                widget.existingLead != null ? "Edit Lead" : "Add New Lead",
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
                      controller: _nameController,
                      label: "Full Name",
                      icon: Icons.person,
                      validator: (value) => value?.trim().isEmpty == true
                          ? 'Name is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _emailController,
                      label: "Email (optional)",
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      // Validate ONLY if user entered something
                      validator: (value) {
                        final v = value?.trim() ?? '';
                        if (v.isEmpty) return null;
                        final re = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$');
                        if (!re.hasMatch(v)) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _phoneController,
                      label: "Phone Number",
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      validator: (value) => value?.trim().isEmpty == true
                          ? 'Phone is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _companyController,
                      label: "Company",
                      icon: Icons.business,
                      validator: (value) => value?.trim().isEmpty == true
                          ? 'Company is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _titleController,
                      label: "Job Title (optional)",
                      icon: Icons.work,
                      // optional
                    ),

                    const SizedBox(height: 24),

                    // Lead Details Section
                    _buildSectionHeader("Lead Details"),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildDropdownField<String>(
                            value: _selectedPriority,
                            label: "Priority",
                            icon: Icons.flag,
                            items: _priorityOptions
                                .map(
                                  (priority) => DropdownMenuItem(
                                    value: priority,
                                    child: Text(priority.toUpperCase()),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedPriority = value!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _buildDropdownField<int>(
                            value: _selectedStatusId,
                            label: "Status",
                            icon: Icons.track_changes,
                            items: _statusOptions
                                .map(
                                  (status) => DropdownMenuItem(
                                    value: status['id'] as int,
                                    child: Text(status['name'] as String),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedStatusId = value!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildTextFormField(
                            controller: _valueAmountController,
                            label: "Deal Value (optional)",
                            icon: Icons.attach_money,
                            keyboardType: TextInputType.number,
                            // Validate only if filled
                            validator: (value) {
                              final v = value?.trim() ?? '';
                              if (v.isEmpty) return null;
                              if (double.tryParse(v) == null) {
                                return 'Enter valid amount';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _buildDropdownField<String>(
                            value: _selectedCurrency,
                            label: "Currency",
                            icon: Icons.currency_exchange,
                            items: _currencyOptions
                                .map(
                                  (currency) => DropdownMenuItem(
                                    value: currency,
                                    child: Text(currency),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedCurrency = value!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _sourceController,
                      label: "Lead Source (optional)",
                      icon: Icons.source,
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _ownerUserIdController,
                      label: "Owner User ID (optional)",
                      icon: Icons.person_outline,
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
                              _nextFollowUpDate != null
                                  ? 'Follow-up: ${_nextFollowUpDate!.day}/${_nextFollowUpDate!.month}/${_nextFollowUpDate!.year} at ${_nextFollowUpDate!.hour}:${_nextFollowUpDate!.minute.toString().padLeft(2, '0')}'
                                  : 'Select Follow-up Date & Time',
                              style: TextStyle(
                                color: _nextFollowUpDate != null
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                            if (_nextFollowUpDate != null) ...[
                              const Spacer(),
                              IconButton(
                                onPressed: () =>
                                    setState(() => _nextFollowUpDate = null),
                                icon: const Icon(Icons.clear, size: 20),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Address Section
                    _buildSectionHeader("Address (Optional)"),
                    _buildTextFormField(
                      controller: _cityController,
                      label: "City",
                      icon: Icons.location_city,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextFormField(
                            controller: _stateController,
                            label: "State",
                            icon: Icons.map,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextFormField(
                            controller: _postalCodeController,
                            label: "Postal Code",
                            icon: Icons.local_post_office,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _countryController,
                      label: "Country",
                      icon: Icons.public,
                    ),

                    const SizedBox(height: 24),

                    // Notes Section
                    _buildSectionHeader("Notes (Optional)"),
                    _buildTextFormField(
                      controller: _notesController,
                      label: "Additional Notes",
                      icon: Icons.note,
                      maxLines: 3,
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
              onPressed: _isLoading ? null : _saveLead,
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
                      widget.existingLead != null ? "Update Lead" : "Save Lead",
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
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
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
