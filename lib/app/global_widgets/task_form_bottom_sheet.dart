import 'package:flutter/material.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';
import '../data/models/lead_model.dart';
import '../data/repositories/lead_repository.dart';

class TaskFormBottomSheet extends StatefulWidget {
  final TaskModel? existingTask; // For editing existing tasks
  final int? leadId; // For creating new tasks for a specific lead
  final VoidCallback? onTaskSaved; // Callback when task is saved

  const TaskFormBottomSheet({
    super.key,
    this.existingTask,
    this.leadId,
    this.onTaskSaved,
  });

  @override
  State<TaskFormBottomSheet> createState() => _TaskFormBottomSheetState();
}

class _TaskFormBottomSheetState extends State<TaskFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _taskRepository = TaskRepository();
  final _leadRepository = LeadRepository();

  // Controllers for form fields
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  // We still keep leadId internally for save(), but we show a searchable picker in UI
  late final TextEditingController _leadIdController;
  late final TextEditingController _leadDisplayController;

  late final TextEditingController _assigneeUserIdController;
  late final TextEditingController _reporterUserIdController;

  // Dropdown values
  String _selectedStatus = TaskModel.statusTodo;
  String _selectedPriority = TaskModel.priorityMedium;
  DateTime? _dueDate;

  // Lead selection (for new tasks)
  LeadModel? _selectedLead;

  // Checklist management
  List<ChecklistItem> _checklistItems = [];
  final TextEditingController _newChecklistItemController =
      TextEditingController();

  bool _isLoading = false;

  // Status options
  final List<Map<String, String>> _statusOptions = [
    {'value': TaskModel.statusTodo, 'label': 'To Do'},
    {'value': TaskModel.statusInProgress, 'label': 'In Progress'},
    {'value': TaskModel.statusDone, 'label': 'Done'},
  ];

  // Priority options
  final List<Map<String, String>> _priorityOptions = [
    {'value': TaskModel.priorityLow, 'label': 'Low'},
    {'value': TaskModel.priorityMedium, 'label': 'Medium'},
    {'value': TaskModel.priorityHigh, 'label': 'High'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final task = widget.existingTask;

    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );

    _leadIdController = TextEditingController(
      text: (task?.leadId ?? widget.leadId ?? '').toString(),
    );

    // What the user sees (lead name/company) instead of raw ID
    _leadDisplayController = TextEditingController(
      text: task != null
          ? 'Lead #${task.leadId}' // keep simple for edit mode
          : (widget.leadId != null ? 'Lead #${widget.leadId}' : ''),
    );

    _assigneeUserIdController = TextEditingController(
      text: task?.assigneeUserId ?? '',
    );
    _reporterUserIdController = TextEditingController(
      text: task?.reporterUserId ?? '',
    );

    if (task != null) {
      _selectedStatus = task.status;
      _selectedPriority = task.priority;
      _dueDate = task.dueDate;
      _checklistItems = List.from(task.checklist ?? []);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _leadIdController.dispose();
    _leadDisplayController.dispose();
    _assigneeUserIdController.dispose();
    _reporterUserIdController.dispose();
    _newChecklistItemController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final leadIdText = _leadIdController.text.trim();
      final leadId = int.tryParse(leadIdText);
      if (leadId == null) {
        throw Exception('Invalid Lead selection');
      }

      if (widget.existingTask != null) {
        // Update existing task (lead is locked per your original behavior)
        final updates = <String, dynamic>{
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          'status': _selectedStatus,
          'priority': _selectedPriority,
          'due_date': _dueDate?.toIso8601String(),
          'assignee_user_id': _assigneeUserIdController.text.trim().isEmpty
              ? null
              : _assigneeUserIdController.text.trim(),
          'reporter_user_id': _reporterUserIdController.text.trim().isEmpty
              ? null
              : _reporterUserIdController.text.trim(),
          'checklist': _checklistItems.map((item) => item.toJson()).toList(),
        };

        await _taskRepository.updateTask(widget.existingTask!.id, updates);
      } else {
        // Create new task
        await _taskRepository.createSimpleTask(
          leadId: leadId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          status: _selectedStatus,
          priority: _selectedPriority,
          dueDate: _dueDate,
          assigneeUserId: _assigneeUserIdController.text.trim().isEmpty
              ? null
              : _assigneeUserIdController.text.trim(),
          reporterUserId: _reporterUserIdController.text.trim().isEmpty
              ? null
              : _reporterUserIdController.text.trim(),
          checklist: _checklistItems.isEmpty ? null : _checklistItems,
        );
      }

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingTask != null
                  ? 'Task updated successfully!'
                  : 'Task created successfully!',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Call the callback (this will handle navigation in the wrapper)
        widget.onTaskSaved?.call();
      }
    } catch (e) {
      print('Save task error: $e'); // Debug logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving task: $e'),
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

  Future<void> _selectDueDate() async {
    try {
      final date = await showDatePicker(
        context: context,
        initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );

      if (date != null) {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_dueDate ?? DateTime.now()),
        );

        if (time != null) {
          setState(() {
            _dueDate = DateTime(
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
      print('Error selecting due date: $e');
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

  void _addChecklistItem() {
    if (_newChecklistItemController.text.trim().isNotEmpty) {
      setState(() {
        _checklistItems.add(
          ChecklistItem(
            text: _newChecklistItemController.text.trim(),
            done: false,
          ),
        );
        _newChecklistItemController.clear();
      });
    }
  }

  void _removeChecklistItem(int index) {
    setState(() {
      _checklistItems.removeAt(index);
    });
  }

  void _toggleChecklistItem(int index) {
    setState(() {
      _checklistItems[index] = _checklistItems[index].copyWith(
        done: !_checklistItems[index].done,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;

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
                isEditing ? "Edit Task" : "Add New Task",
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
                      controller: _titleController,
                      label: "Task Title",
                      icon: Icons.task_alt,
                      validator: (value) => value?.trim().isEmpty == true
                          ? 'Title is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _descriptionController,
                      label: "Description (Optional)",
                      icon: Icons.description,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),

                    // 🔎 Lead Picker (replaces Lead ID input)
                    _buildLeadPickerField(isEditing: isEditing),

                    const SizedBox(height: 24),

                    // Task Details Section
                    _buildSectionHeader("Task Details"),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField<String>(
                            value: _selectedStatus,
                            label: "Status",
                            icon: Icons.track_changes,
                            items: _statusOptions
                                .map(
                                  (status) => DropdownMenuItem(
                                    value: status['value']!,
                                    child: Text(status['label']!),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedStatus = value!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdownField<String>(
                            value: _selectedPriority,
                            label: "Priority",
                            icon: Icons.flag,
                            items: _priorityOptions
                                .map(
                                  (priority) => DropdownMenuItem(
                                    value: priority['value']!,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: _getPriorityColor(
                                              priority['value']!,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(priority['label']!),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedPriority = value!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Due Date Section
                    InkWell(
                      onTap: _selectDueDate,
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
                              _dueDate != null
                                  ? 'Due: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year} at ${_dueDate!.hour}:${_dueDate!.minute.toString().padLeft(2, '0')}'
                                  : 'Select Due Date & Time (Optional)',
                              style: TextStyle(
                                color: _dueDate != null
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                            if (_dueDate != null) ...[
                              const Spacer(),
                              IconButton(
                                onPressed: () =>
                                    setState(() => _dueDate = null),
                                icon: const Icon(Icons.clear, size: 20),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Assignment Section
                    _buildSectionHeader("Assignment (Optional)"),
                    _buildTextFormField(
                      controller: _assigneeUserIdController,
                      label: "Assignee User ID",
                      icon: Icons.person,
                    ),
                    const SizedBox(height: 12),
                    _buildTextFormField(
                      controller: _reporterUserIdController,
                      label: "Reporter User ID",
                      icon: Icons.person_outline,
                    ),

                    const SizedBox(height: 24),

                    // Checklist Section
                    _buildSectionHeader("Checklist (Optional)"),

                    // Add new checklist item
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _newChecklistItemController,
                            decoration: const InputDecoration(
                              labelText: "Add checklist item",
                              prefixIcon: Icon(Icons.add),
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: (_) => _addChecklistItem(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _addChecklistItem,
                          icon: const Icon(Icons.add_circle),
                          color: Colors.blue,
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Display checklist items
                    if (_checklistItems.isNotEmpty) ...[
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: _checklistItems.asMap().entries.map((
                            entry,
                          ) {
                            final index = entry.key;
                            final item = entry.value;
                            return ListTile(
                              leading: Checkbox(
                                value: item.done,
                                onChanged: (_) => _toggleChecklistItem(index),
                              ),
                              title: Text(
                                item.text,
                                style: TextStyle(
                                  decoration: item.done
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              trailing: IconButton(
                                onPressed: () => _removeChecklistItem(index),
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_checklistItems.where((item) => item.done).length}/${_checklistItems.length} completed',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],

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
              onPressed: _isLoading ? null : _saveTask,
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
                      widget.existingTask != null ? "Update Task" : "Save Task",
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

  // ---------- Lead Picker ----------

  Widget _buildLeadPickerField({required bool isEditing}) {
    return TextFormField(
      controller: _leadDisplayController,
      readOnly: true,
      enabled:
          !isEditing, // locked on edit (same as your previous Lead ID behavior)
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
            : (_leadIdController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear',
                      onPressed: () {
                        setState(() {
                          _selectedLead = null;
                          _leadIdController.clear();
                          _leadDisplayController.clear();
                        });
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : const Icon(Icons.search)),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      validator: (value) {
        if (widget.existingTask == null) {
          // For new tasks, lead selection is required
          if (_leadIdController.text.trim().isEmpty) {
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
                    _leadIdController.text = picked.id.toString();
                    _leadDisplayController.text = _leadLabel(picked);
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

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case TaskModel.priorityLow:
        return Colors.green;
      case TaskModel.priorityMedium:
        return Colors.orange;
      case TaskModel.priorityHigh:
        return Colors.red;
      default:
        return Colors.grey;
    }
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
