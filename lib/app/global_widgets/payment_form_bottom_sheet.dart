// lib/app/global_widgets/payment_form_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:crm/app/data/models/payment_model.dart';
import 'package:crm/app/data/models/lead_model.dart';
import 'package:crm/app/data/repositories/lead_repository.dart';
import 'package:crm/app/modules/payments/controllers/payment_controller.dart';

class PaymentFormBottomSheet extends StatefulWidget {
  final PaymentModel? existingPayment; // for edit
  final int? leadId; // for create
  final VoidCallback? onSaved; // callback on success

  const PaymentFormBottomSheet({
    super.key,
    this.existingPayment,
    this.leadId,
    this.onSaved,
  });

  @override
  State<PaymentFormBottomSheet> createState() => _PaymentFormBottomSheetState();
}

class _PaymentFormBottomSheetState extends State<PaymentFormBottomSheet>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Get or create controller
  PaymentController get controller => Get.find<PaymentController>();
  final _leadRepository = LeadRepository();

  // Lead selection controllers
  late final TextEditingController _leadIdCtrl;
  late final TextEditingController _leadDisplayCtrl;

  late final TextEditingController _amountCtrl;
  late final TextEditingController _referenceCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _attachmentCtrl;

  String _currency = PaymentModel.currencyINR;
  String? _method; // optional
  String _status = PaymentModel.statusCleared;
  DateTime _date = DateTime.now();

  // Tabs: 0 = Expense (outgoing), 1 = Income (incoming)
  late final TabController _tabController;
  String _type = PaymentModel.typeOutgoing;

  // Lead selection (for new payments)
  LeadModel? _selectedLead;

  bool _isLoading = false;

  final _currencies = const <String>[
    PaymentModel.currencyINR,
    PaymentModel.currencyUSD,
    PaymentModel.currencyEUR,
    PaymentModel.currencyGBP,
  ];

  final _methods = const <String>[
    PaymentModel.methodCash,
    PaymentModel.methodUpi,
    PaymentModel.methodBankTransfer,
    PaymentModel.methodCard,
    PaymentModel.methodCheque,
    PaymentModel.methodOnline,
    PaymentModel.methodWallet,
  ];

  final _statuses = const <String>[
    PaymentModel.statusCleared,
    PaymentModel.statusPending,
    PaymentModel.statusFailed,
  ];

  @override
  void initState() {
    super.initState();

    // Init tab/type from existing payment or default to Expense (outgoing)
    if (widget.existingPayment != null) {
      _type = widget.existingPayment!.type;
    } else {
      _type = PaymentModel.typeOutgoing;
    }

    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _type == PaymentModel.typeOutgoing ? 0 : 1,
    );
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {
        _type = _tabController.index == 0
            ? PaymentModel.typeOutgoing
            : PaymentModel.typeIncoming;
      });
    });

    _leadIdCtrl = TextEditingController(
      text: (widget.existingPayment?.leadId ?? widget.leadId ?? '').toString(),
    );

    // Lead display controller - shows formatted lead info instead of raw ID
    _leadDisplayCtrl = TextEditingController(
      text: widget.existingPayment != null
          ? 'Lead #${widget.existingPayment!.leadId}' // Keep simple for edit mode
          : (widget.leadId != null ? 'Lead #${widget.leadId}' : ''),
    );

    _amountCtrl = TextEditingController(
      text: widget.existingPayment?.amount.toString() ?? '',
    );
    _referenceCtrl = TextEditingController(
      text: widget.existingPayment?.referenceNo ?? '',
    );
    _notesCtrl = TextEditingController(
      text: widget.existingPayment?.notes ?? '',
    );
    _attachmentCtrl = TextEditingController(
      text: widget.existingPayment?.attachmentUrl ?? '',
    );

    _currency = widget.existingPayment?.currency ?? PaymentModel.currencyINR;
    _method = widget.existingPayment?.method;
    _status = widget.existingPayment?.status ?? PaymentModel.statusCleared;
    _date = widget.existingPayment?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _leadIdCtrl.dispose();
    _leadDisplayCtrl.dispose();
    _amountCtrl.dispose();
    _referenceCtrl.dispose();
    _notesCtrl.dispose();
    _attachmentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    try {
      final date = await showDatePicker(
        context: context,
        initialDate: _date,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (date == null) return;

      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_date),
      );
      if (time == null) return;

      setState(() {
        _date = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );
      });
    } catch (e) {
      print('Error picking date/time: $e');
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

  Future<void> _save() async {
    // Validate form first
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Get and validate lead ID
      final leadIdText = _leadIdCtrl.text.trim();
      if (leadIdText.isEmpty) {
        throw Exception('Please select a lead');
      }

      final leadId = int.tryParse(leadIdText);
      if (leadId == null) {
        throw Exception('Invalid lead selection');
      }

      // Validate amount
      final amountText = _amountCtrl.text.trim();
      if (amountText.isEmpty) {
        throw Exception('Please enter an amount');
      }

      final amount = double.tryParse(amountText);
      if (amount == null || amount <= 0) {
        throw Exception('Please enter a valid amount');
      }

      // Update controller form fields SAFELY
      try {
        controller.typeController.text = _type;
        controller.amountController.text = amount.toString();
        controller.currencyController.text = _currency;
        controller.methodController.text = _method ?? '';
        controller.referenceController.text = _referenceCtrl.text.trim();
        controller.notesController.text = _notesCtrl.text.trim();
        controller.statusController.text = _status;
        controller.dateController.text = _date.toIso8601String().split('T')[0];
      } catch (e) {
        print('Error updating controller fields: $e');
        throw Exception('Failed to prepare payment data');
      }

      // Call appropriate controller method
      bool success = false;
      if (widget.existingPayment != null) {
        // UPDATE
        success = await controller.updatePayment(
          widget.existingPayment!.id,
          leadId: leadId,
        );
      } else {
        // CREATE
        success = await controller.createPayment(leadId: leadId);
      }

      if (success && mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingPayment != null
                  ? 'Payment updated successfully!'
                  : 'Payment created successfully!',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Call the callback (this will handle navigation in the wrapper)
        widget.onSaved?.call();
      } else if (mounted) {
        // If not successful, show error
        throw Exception('Failed to save payment. Please try again.');
      }
    } catch (e) {
      print('Save error: $e'); // Debug logging
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingPayment != null;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + Tabs
          Row(
            children: [
              Expanded(
                child: Text(
                  isEdit ? 'Edit Payment' : 'Add Payment',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TabBar(
            controller: _tabController,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Theme.of(context).hintColor,
            indicatorColor: Theme.of(context).colorScheme.primary,
            tabs: const [
              Tab(icon: Icon(Icons.remove_circle_outline), text: 'Expense'),
              Tab(icon: Icon(Icons.add_circle_outline), text: 'Income'),
            ],
          ),
          const SizedBox(height: 12),

          // FORM
          Expanded(
            child: Form(
              key: _formKey,
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildForm(), // Expense (outgoing)
                  _buildForm(), // Income (incoming) — same fields, type switches via tab
                ],
              ),
            ),
          ),

          // Save Button
          SizedBox(
            width: double.infinity,
            child: Obx(() {
              final isControllerLoading =
                  controller.isCreating.value || controller.isUpdating.value;
              final isDisabled = _isLoading || isControllerLoading;

              return ElevatedButton(
                onPressed: isDisabled ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isDisabled
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isEdit ? 'Update Payment' : 'Save Payment',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    final isEdit = widget.existingPayment != null;

    return SingleChildScrollView(
      child: Column(
        children: [
          _section('Basic'),
          const SizedBox(height: 8),

          // Lead Picker (replaces Lead ID input)
          _buildLeadPickerField(isEditing: isEdit),

          const SizedBox(height: 12),
          _textField(
            controller: _amountCtrl,
            label: 'Amount',
            icon: Icons.currency_rupee,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: false,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Amount is required';
              final d = double.tryParse(v.trim());
              if (d == null || d <= 0) return 'Enter a valid amount';
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _dropdown<String>(
                  value: _currency,
                  label: 'Currency',
                  icon: Icons.payments,
                  items: _currencies
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _currency = v!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _dropdown<String>(
                  value: _status,
                  label: 'Status',
                  icon: Icons.verified,
                  items: _statuses
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(_statusLabel(s)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _status = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _dropdown<String>(
            value: _method,
            label: 'Method (optional)',
            icon: Icons.account_balance_wallet,
            items: _methods
                .map(
                  (m) =>
                      DropdownMenuItem(value: m, child: Text(_methodLabel(m))),
                )
                .toList(),
            onChanged: (v) => setState(() => _method = v),
            isOptional: true,
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickDateTime,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Date & Time: '
                      '${_date.day.toString().padLeft(2, '0')}/'
                      '${_date.month.toString().padLeft(2, '0')}/'
                      '${_date.year}  '
                      '${_date.hour.toString().padLeft(2, '0')}:'
                      '${_date.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                  const Icon(Icons.edit_calendar, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          _section('More'),
          const SizedBox(height: 8),
          _textField(
            controller: _referenceCtrl,
            label: 'Reference No. (optional)',
            icon: Icons.numbers,
          ),
          const SizedBox(height: 12),
          _textField(
            controller: _attachmentCtrl,
            label: 'Attachment URL (optional)',
            icon: Icons.attach_file,
          ),
          const SizedBox(height: 12),
          _textField(
            controller: _notesCtrl,
            label: 'Notes (optional)',
            icon: Icons.notes,
            maxLines: 3,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ---------- Lead Picker ----------

  Widget _buildLeadPickerField({required bool isEditing}) {
    return TextFormField(
      controller: _leadDisplayCtrl,
      readOnly: true,
      enabled: !isEditing, // locked on edit (same as previous Lead ID behavior)
      decoration: InputDecoration(
        labelText: "Lead",
        prefixIcon: const Icon(Icons.link),
        hintText: "Search and select a lead",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
        suffixIcon: isEditing
            ? const SizedBox.shrink()
            : (_leadIdCtrl.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear',
                      onPressed: () {
                        setState(() {
                          _selectedLead = null;
                          _leadIdCtrl.clear();
                          _leadDisplayCtrl.clear();
                        });
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : const Icon(Icons.search)),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      validator: (value) {
        if (widget.existingPayment == null) {
          // For new payments, lead selection is required
          if (_leadIdCtrl.text.trim().isEmpty) {
            return 'Lead is required';
          }
        }
        return null;
      },
      onTap: isEditing
          ? null
          : () async {
              try {
                final picked = await showSearch<LeadModel?>(
                  context: context,
                  delegate: LeadSearchDelegate(_leadRepository),
                );
                if (picked != null) {
                  setState(() {
                    _selectedLead = picked;
                    _leadIdCtrl.text = picked.id.toString();
                    _leadDisplayCtrl.text = _leadLabel(picked);
                  });
                }
              } catch (e) {
                print('Error in lead search: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error searching leads: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
    );
  }

  String _leadLabel(LeadModel lead) {
    final primary = (lead.name?.trim().isNotEmpty == true)
        ? lead.name!.trim()
        : (lead.company?.trim().isNotEmpty == true
              ? lead.company!.trim()
              : 'Lead #${lead.id}');
    final secondary = [
      if ((lead.email ?? '').trim().isNotEmpty) lead.email!.trim(),
      if ((lead.phone).trim().isNotEmpty) lead.phone.trim(),
    ].join(' • ');
    return secondary.isEmpty ? primary : '$primary • $secondary';
  }

  // ---------- Shared UI helpers ----------

  Widget _section(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _textField({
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
          vertical: 14,
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required T? value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    bool isOptional = false,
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
          vertical: 14,
        ),
      ),
      validator: (val) {
        if (!isOptional && val == null) return 'Required';
        return null;
      },
    );
  }

  String _statusLabel(String s) {
    switch (s) {
      case PaymentModel.statusCleared:
        return 'Cleared';
      case PaymentModel.statusPending:
        return 'Pending';
      case PaymentModel.statusFailed:
        return 'Failed';
      default:
        return s;
    }
  }

  String _methodLabel(String? m) {
    switch (m) {
      case PaymentModel.methodCash:
        return 'Cash';
      case PaymentModel.methodUpi:
        return 'UPI';
      case PaymentModel.methodBankTransfer:
        return 'Bank Transfer';
      case PaymentModel.methodCard:
        return 'Card';
      case PaymentModel.methodCheque:
        return 'Cheque';
      case PaymentModel.methodOnline:
        return 'Online';
      case PaymentModel.methodWallet:
        return 'Wallet';
      default:
        return m ?? 'Unknown';
    }
  }
}

// =================== Search Delegate ===================

class LeadSearchDelegate extends SearchDelegate<LeadModel?> {
  final LeadRepository repo;
  LeadSearchDelegate(this.repo);

  @override
  String get searchFieldLabel => 'Search by name, email, or company';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          tooltip: 'Clear',
          onPressed: () => query = '',
          icon: const Icon(Icons.clear),
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final Future<List<LeadModel>> future = (query.trim().isEmpty)
        ? repo.getLeads(limit: 20) // first page when no query typed
        : repo.searchLeads(query.trim());

    return FutureBuilder<List<LeadModel>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text('Error loading leads: ${snap.error}'),
            ),
          );
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text('No leads found'),
            ),
          );
        }
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final lead = items[i];
            final title = (lead.name?.trim().isNotEmpty == true)
                ? lead.name!.trim()
                : (lead.company?.trim().isNotEmpty == true
                      ? lead.company!.trim()
                      : 'Lead #${lead.id}');
            final subtitleParts = <String>[
              if ((lead.email ?? '').trim().isNotEmpty) lead.email!.trim(),
              if ((lead.phone).trim().isNotEmpty) lead.phone.trim(),
            ];
            return ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(title),
              subtitle: subtitleParts.isNotEmpty
                  ? Text(subtitleParts.join(' • '))
                  : null,
              trailing: Text(
                '#${lead.id}',
                style: const TextStyle(color: Colors.grey),
              ),
              onTap: () => close(context, lead),
            );
          },
        );
      },
    );
  }
}
