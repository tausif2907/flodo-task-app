import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? taskToEdit;

  const TaskFormScreen({super.key, this.taskToEdit});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _titleController;
  late TextEditingController _descController;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  TaskStatus _status = TaskStatus.todo;
  String? _blockedById;
  String? _recurrence;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _titleController = TextEditingController();
    _descController = TextEditingController();

    if (widget.taskToEdit != null) {
      // Editing existing task
      _titleController.text = widget.taskToEdit!.title;
      _descController.text = widget.taskToEdit!.description;
      _dueDate = widget.taskToEdit!.dueDate;
      _status = widget.taskToEdit!.status;
      _blockedById = widget.taskToEdit!.blockedById;
      _recurrence = widget.taskToEdit!.recurrence;
    } else {
      // Creating new task -> Restore draft if available
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadDraft();
      });
    }

    _titleController.addListener(_onFieldChanged);
    _descController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _titleController.removeListener(_onFieldChanged);
    _descController.removeListener(_onFieldChanged);
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If app is minimized or put in background, save Draft
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (widget.taskToEdit == null && !_isLoading) {
        _saveDraft();
      }
    }
  }

  Future<void> _loadDraft() async {
    final provider = context.read<TaskProvider>();
    final draft = provider.loadDraft();
    if (draft != null) {
      setState(() {
        _titleController.text = draft['title'] ?? '';
        _descController.text = draft['description'] ?? '';
        if (draft['dueDate'] != null) {
          _dueDate = DateTime.tryParse(draft['dueDate']) ?? _dueDate;
        }
        if (draft['status'] != null) {
          _status = TaskStatus.fromString(draft['status']);
        }
        _blockedById = draft['blockedById'];
        _recurrence = draft['recurrence'];
      });
    }
  }

  void _onFieldChanged() {
    // Saving on pop or lifecycle pause is safer than on every keystroke.
  }

  Future<void> _saveDraft() async {
    final provider = context.read<TaskProvider>();
    final draftData = {
      'title': _titleController.text,
      'description': _descController.text,
      'dueDate': _dueDate.toIso8601String(),
      'status': _status.label,
      'blockedById': _blockedById,
      'recurrence': _recurrence,
    };
    await provider.saveDraft(draftData);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = context.read<TaskProvider>();
      await provider.deleteTask(widget.taskToEdit!.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted successfully'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return; // Prevent double tap

    setState(() {
      _isLoading = true;
    });

    final provider = context.read<TaskProvider>();
    final isNew = widget.taskToEdit == null;

    final newTask = Task(
      id: isNew ? null : widget.taskToEdit!.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      dueDate: _dueDate,
      status: _status,
      blockedById: _blockedById,
      recurrence: _recurrence,
    );

    bool success;
    if (isNew) {
      success = await provider.addTask(newTask);
      if (success) await provider.clearDraft();
    } else {
      success = await provider.updateTask(newTask);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isNew ? 'Task created successfully!' : 'Task updated successfully!'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save task'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.taskToEdit == null;
    final theme = Theme.of(context);
    final provider = context.watch<TaskProvider>();
    final availableBlockers = provider.getAvailableBlockers(widget.taskToEdit?.id);

    return PopScope(
      canPop: !_isLoading,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && !_isLoading) {
          return; // Already handled
        }
        if (widget.taskToEdit == null && !_isLoading) {
          await _saveDraft();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isNew ? 'Create Task' : 'Edit Task'),
          actions: [
            if (!isNew && !_isLoading)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: _confirmDelete,
              ),
          ],
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      decoration: const InputDecoration(labelText: 'Description'),
                      maxLines: 4,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Due Date', style: theme.textTheme.bodyMedium),
                      subtitle: Text(
                        DateFormat.yMMMd().format(_dueDate),
                        style: theme.textTheme.titleMedium,
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _isLoading ? null : () => _selectDate(context),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<TaskStatus>(
                      key: ValueKey('status_$_status'),
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: TaskStatus.values.map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.label),
                      )).toList(),
                      onChanged: _isLoading ? null : (val) {
                        setState(() => _status = val!);
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String?>(
                      key: ValueKey('blocked_$_blockedById'),
                      initialValue: _blockedById,
                      decoration: const InputDecoration(labelText: 'Blocked By (Optional)'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('None'),
                        ),
                        ...availableBlockers.map((t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        )),
                      ],
                      onChanged: _isLoading ? null : (val) {
                        setState(() => _blockedById = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String?>(
                      key: ValueKey('recurrence_$_recurrence'),
                      initialValue: _recurrence,
                      decoration: const InputDecoration(labelText: 'Recurrence (Optional)'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('None')),
                        DropdownMenuItem(value: 'daily', child: Text('Daily')),
                        DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                      ],
                      onChanged: _isLoading ? null : (val) {
                        setState(() => _recurrence = val);
                      },
                    ),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isLoading ? null : _saveTask,
                      child: Text(isNew ? 'Create Task' : 'Save Task', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              Container(
                color: Colors.black.withValues(alpha: 0.5),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Saving...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
