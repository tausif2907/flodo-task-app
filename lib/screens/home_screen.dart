import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/text_highlight.dart';
import 'task_form_screen.dart';

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

// Custom slide + fade page route for premium transitions
class _SlideRoute extends PageRouteBuilder {
  final Widget page;
  _SlideRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final offsetTween = Tween<Offset>(
              begin: const Offset(0.0, 0.08),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeOutCubic));
            return SlideTransition(
              position: animation.drive(offsetTween),
              child: FadeTransition(
                opacity: animation.drive(CurveTween(curve: Curves.easeIn)),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 250),
        );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          _buildFilterDropdown(context),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(context),
          Expanded(child: _buildTaskList(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            _SlideRoute(page: const TaskFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }

  Widget _buildFilterDropdown(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    return DropdownButton<TaskStatus?>(
      value: provider.statusFilter,
      hint: const Text('All Status'),
      underline: const SizedBox(),
      icon: const Icon(Icons.filter_list),
      items: [
        const DropdownMenuItem(
          value: null,
          child: Text('All'),
        ),
        ...TaskStatus.values.map((status) => DropdownMenuItem(
          value: status,
          child: Text(status.label),
        )),
      ],
      onChanged: (val) => context.read<TaskProvider>().setStatusFilter(val),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => context.read<TaskProvider>().setSearchQuery(val),
        decoration: InputDecoration(
          hintText: 'Search tasks...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: provider.searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<TaskProvider>().setSearchQuery('');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks;
    final query = provider.searchQuery;

    if (tasks.isEmpty) {
      return _EmptyState(hasFilter: provider.statusFilter != null || provider.searchQuery.isNotEmpty);
    }

    final isSearchingOrFiltering = provider.searchQuery.isNotEmpty || provider.statusFilter != null;

    if (isSearchingOrFiltering) {
      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 100, left: 16, right: 16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          final isBlocked = provider.isTaskBlocked(task);

          return TaskCard(
            key: ValueKey(task.id),
            task: task,
            query: query,
            isBlocked: isBlocked,
          );
        },
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 100, left: 16, right: 16),
      itemCount: tasks.length,
      onReorder: (oldIndex, newIndex) {
        context.read<TaskProvider>().reorderTasks(oldIndex, newIndex);
      },
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final elevationTween = Tween<double>(begin: 0, end: 12);
            return Material(
              color: Colors.transparent,
              elevation: elevationTween.evaluate(animation),
              shadowColor: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              child: child,
            );
          },
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final task = tasks[index];
        final isBlocked = provider.isTaskBlocked(task);

        return TaskCard(
          key: ValueKey(task.id),
          task: task,
          query: query,
          isBlocked: isBlocked,
        );
      },
    );
  }
}

// Enhanced empty state widget
class _EmptyState extends StatelessWidget {
  final bool hasFilter;
  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.15),
                    theme.colorScheme.primary.withValues(alpha: 0.05),
                  ],
                ),
              ),
              child: Icon(
                hasFilter ? Icons.search_off_rounded : Icons.task_alt_rounded,
                size: 56,
                color: theme.colorScheme.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              hasFilter ? 'No matching tasks' : 'No tasks yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilter
                  ? 'Try adjusting your search or filter.'
                  : 'Tap the + button below to create your first task!',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  final Task task;
  final String query;
  final bool isBlocked;

  const TaskCard({
    super.key,
    required this.task,
    required this.query,
    required this.isBlocked,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDone = task.status == TaskStatus.done;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: isBlocked ? 0 : 4,
      color: isBlocked 
        ? theme.cardTheme.color?.withValues(alpha: 0.4) 
        : theme.cardTheme.color,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: isBlocked ? null : () {
          Navigator.push(
            context,
            _SlideRoute(page: TaskFormScreen(taskToEdit: task)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: HighlightedText(
                      text: task.title,
                      query: query,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isBlocked ? Colors.grey : Colors.white,
                      ),
                      highlightStyle: theme.textTheme.titleMedium?.copyWith(
                        backgroundColor: Colors.amber.withValues(alpha: 0.3),
                        color: Colors.amber,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  _StatusBadge(status: task.status, isBlocked: isBlocked),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isBlocked ? theme.disabledColor : theme.textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: isBlocked ? Colors.grey : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat.yMMMd().format(task.dueDate),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: isBlocked ? Colors.grey : null,
                    ),
                  ),
                  if (task.recurrence != null) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.autorenew, size: 14, color: isBlocked ? Colors.grey : Colors.amber),
                    const SizedBox(width: 2),
                    Text(
                      task.recurrence!.capitalize(),
                      style: TextStyle(fontSize: 12, color: isBlocked ? Colors.grey : Colors.amber, fontWeight: FontWeight.bold),
                    ),
                  ],
                  if (task.blockedById != null && isBlocked) ...[
                    const Spacer(),
                    const Icon(Icons.lock, size: 14, color: Colors.redAccent),
                    const SizedBox(width: 4),
                    const Text(
                      'Blocked',
                      style: TextStyle(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.bold),
                    )
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TaskStatus status;
  final bool isBlocked;

  const _StatusBadge({required this.status, required this.isBlocked});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    if (isBlocked) {
      bgColor = Colors.grey.withValues(alpha: 0.2);
      textColor = Colors.grey;
    } else {
      switch (status) {
        case TaskStatus.todo:
          bgColor = Colors.blue.withValues(alpha: 0.2);
          textColor = Colors.blueAccent;
          break;
        case TaskStatus.inProgress:
          bgColor = Colors.orange.withValues(alpha: 0.2);
          textColor = Colors.orangeAccent;
          break;
        case TaskStatus.done:
          bgColor = Colors.green.withValues(alpha: 0.2);
          textColor = Colors.greenAccent;
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
