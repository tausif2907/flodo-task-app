import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/storage_service.dart';

class TaskProvider with ChangeNotifier {
  final StorageService _storageService;

  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  
  String _searchQuery = '';
  TaskStatus? _statusFilter;
  Timer? _debounce;
  
  bool _isLoading = false;

  TaskProvider(this._storageService) {
    _loadTasks();
  }

  List<Task> get tasks => _filteredTasks;
  String get searchQuery => _searchQuery;
  TaskStatus? get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;

  void _loadTasks() {
    _tasks = _storageService.loadTasks();
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _applyFilters();
    });
  }

  void setStatusFilter(TaskStatus? status) {
    _statusFilter = status;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredTasks = _tasks.where((task) {
      final matchesStatus = _statusFilter == null || task.status == _statusFilter;
      final matchesSearch = _searchQuery.isEmpty || 
                            task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            task.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesStatus && matchesSearch;
    }).toList();
    
    // Sort by custom sortOrder natively
    _filteredTasks.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    notifyListeners();
  }

  Future<bool> addTask(Task task) async {
    if (_isLoading) return false;
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    final taskWithOrder = task.copyWith(sortOrder: _tasks.length);
    _tasks.add(taskWithOrder);
    await _storageService.saveTasks(_tasks);
    
    _isLoading = false;
    _applyFilters();
    return true;
  }

  Future<bool> updateTask(Task task) async {
    if (_isLoading) return false;
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final oldTask = _tasks[index];
      _tasks[index] = task;

      // Recurring Logic: If newly marked as Done and is recurring
      if (oldTask.status != TaskStatus.done && task.status == TaskStatus.done && task.recurrence != null) {
        final daysToAdd = task.recurrence == 'daily' ? 1 : 7;
        final nextDueDate = task.dueDate.add(Duration(days: daysToAdd));
        
        final recurringDuplicate = Task(
          title: task.title,
          description: task.description,
          dueDate: nextDueDate,
          status: TaskStatus.todo,
          recurrence: task.recurrence,
          sortOrder: _tasks.length,
          // Spawns unblocked
        );
        _tasks.add(recurringDuplicate);
      }

      await _storageService.saveTasks(_tasks);
    }

    _isLoading = false;
    _applyFilters();
    return true;
  }

  Future<void> deleteTask(String id) async {
    // Delete doesn't strictly need a 2 second delay but we can do it instantly for better UX
    _tasks.removeWhere((t) => t.id == id);
    
    // Also remove any 'blockedBy' references to this task
    for (int i = 0; i < _tasks.length; i++) {
        if (_tasks[i].blockedById == id) {
            _tasks[i] = _tasks[i].copyWith(clearBlockedBy: true);
        }
    }

    await _storageService.saveTasks(_tasks);
    _applyFilters();
  }

  void reorderTasks(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final Task item = _filteredTasks.removeAt(oldIndex);
    _filteredTasks.insert(newIndex, item);

    for (int i = 0; i < _filteredTasks.length; i++) {
      final updatedTask = _filteredTasks[i].copyWith(sortOrder: i);
      _filteredTasks[i] = updatedTask;
      
      final globalIndex = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (globalIndex != -1) {
        _tasks[globalIndex] = updatedTask;
      }
    }
    
    _storageService.saveTasks(_tasks);
    notifyListeners();
  }

  List<Task> getAvailableBlockers(String? currentTaskId) {
    // A task can be blocked by another task that is NOT itself
    return _tasks.where((t) => t.id != currentTaskId).toList();
  }

  bool isTaskBlocked(Task task) {
    if (task.blockedById == null) return false;
    try {
      final blocker = _tasks.firstWhere((t) => t.id == task.blockedById);
      return blocker.status != TaskStatus.done;
    } catch (_) {
      return false; // Blocker task might have been deleted
    }
  }

  // Draft Management
  Future<void> saveDraft(Map<String, dynamic> draftData) async {
    await _storageService.saveDraft(draftData);
  }

  Map<String, dynamic>? loadDraft() {
    return _storageService.loadDraft();
  }

  Future<void> clearDraft() async {
    await _storageService.clearDraft();
  }
}
