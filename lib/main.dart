
import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'services/api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TaskMateApp());
}

class TaskMateApp extends StatelessWidget {
  const TaskMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskMate',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const AuthCheckScreen(),
    );
  }
}

// CHECK LOGIN SESSION
class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  bool isChecking = true;
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final token = await ApiService.getToken();

    if (!mounted) return;

    setState(() {
      isLoggedIn = token != null && token.isNotEmpty;
      isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isChecking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return isLoggedIn
        ? const DashboardScreen()
        : const LoginScreen();
  }
}

// TASK MODEL
class Task {
  final String id;
  String title;
  String description;
  String priority;
  bool completed;
  DateTime dueDateTime;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.completed,
    required this.dueDateTime,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['_id'].toString(),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'Medium',
      completed: json['completed'] ?? false,
      dueDateTime: DateTime.parse(json['dueDateTime']).toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'completed': completed,
      'dueDateTime': dueDateTime.toUtc().toIso8601String(),
    };
  }
}

// DATA RETURNED BY ADD/EDIT DIALOG
class TaskFormData {
  final String title;
  final String description;
  final String priority;
  final DateTime dueDateTime;

  const TaskFormData({
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDateTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'dueDateTime': dueDateTime.toUtc().toIso8601String(),
    };
  }
}

// ADD/EDIT TASK DIALOG
class TaskEditorDialog extends StatefulWidget {
  final Task? task;

  const TaskEditorDialog({super.key, this.task});

  @override
  State<TaskEditorDialog> createState() => _TaskEditorDialogState();
}

class _TaskEditorDialogState extends State<TaskEditorDialog> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;

  late String selectedPriority;
  late DateTime selectedDate;
  late TimeOfDay selectedTime;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.task?.title ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    selectedPriority = widget.task?.priority ?? 'Medium';

    selectedDate = widget.task?.dueDateTime ??
        DateTime.now().add(const Duration(days: 1));

    selectedTime = widget.task != null
        ? TimeOfDay.fromDateTime(widget.task!.dueDateTime)
        : const TimeOfDay(hour: 17, minute: 0);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (!mounted || picked == null) return;

    setState(() {
      selectedDate = picked;
    });
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (!mounted || picked == null) return;

    setState(() {
      selectedTime = picked;
    });
  }

  void submitForm() {
    final title = titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter task title'),
        ),
      );
      return;
    }

    final dueDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    final formData = TaskFormData(
      title: title,
      description: descriptionController.text.trim(),
      priority: selectedPriority,
      dueDateTime: dueDateTime,
    );

    Navigator.of(context).pop(formData);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Task' : 'Add New Task'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: selectedPriority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
              items: ['Low', 'Medium', 'High']
                  .map(
                    (priority) => DropdownMenuItem<String>(
                      value: priority,
                      child: Text(priority),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedPriority = value;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month),
              title: const Text('Due Date'),
              subtitle: Text(formatDate(selectedDate)),
              onTap: pickDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time),
              title: const Text('Due Time'),
              subtitle: Text(selectedTime.format(context)),
              onTap: pickTime,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: submitForm,
          child: Text(isEditing ? 'Save Changes' : 'Add Task'),
        ),
      ],
    );
  }
}

// DASHBOARD
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Task> tasks = [];

  final TextEditingController searchController =
      TextEditingController();

  String selectedFilter = 'All';
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // FETCH TASKS FROM MONGODB
  Future<void> loadTasks() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.getTasks();

      if (!mounted) return;

      if (result['tasks'] != null) {
        final List<dynamic> taskList = result['tasks'];

        setState(() {
          tasks = taskList
              .map(
                (item) => Task.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();
        });
      } else {
        throw Exception(
          result['message'] ?? 'Unable to load tasks',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load tasks: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  int get totalTasks => tasks.length;

  int get completedTasks =>
      tasks.where((task) => task.completed).length;

  int get pendingTasks =>
      tasks.where((task) => !task.completed).length;

  int get overdueTasks => tasks.where((task) {
        return !task.completed &&
            task.dueDateTime.isBefore(DateTime.now());
      }).length;

  int get upcomingTasks => tasks.where((task) {
        return !task.completed &&
            !task.dueDateTime.isBefore(DateTime.now());
      }).length;

  List<Task> get filteredTasks {
    return tasks.where((task) {
      final matchesSearch = task.title
          .toLowerCase()
          .contains(searchController.text.trim().toLowerCase());

      bool matchesFilter = true;

      if (selectedFilter == 'Pending') {
        matchesFilter = !task.completed;
      } else if (selectedFilter == 'Completed') {
        matchesFilter = task.completed;
      } else if (selectedFilter == 'Overdue') {
        matchesFilter = !task.completed &&
            task.dueDateTime.isBefore(DateTime.now());
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ADD OR EDIT TASK
  Future<void> showTaskDialog({Task? task}) async {
    if (isSaving || !mounted) return;

    final formData = await showDialog<TaskFormData>(
      context: context,
      builder: (_) => TaskEditorDialog(task: task),
    );

    if (!mounted || formData == null) return;

    setState(() {
      isSaving = true;
    });

    try {
      final result = task == null
          ? await ApiService.createTask(formData.toJson())
          : await ApiService.updateTask(
              task.id,
              formData.toJson(),
            );

      if (!mounted) return;

      if (result['task'] == null) {
        throw Exception(
          result['message'] ?? 'Task operation failed',
        );
      }

      await loadTasks();

      if (!mounted) return;

      showMessage(
        task == null
            ? 'Task added successfully'
            : 'Task updated successfully',
      );
    } catch (e) {
      showMessage('Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // COMPLETE OR REOPEN TASK
  Future<void> toggleTask(Task task) async {
    try {
      final result = await ApiService.updateTask(
        task.id,
        {'completed': !task.completed},
      );

      if (!mounted) return;

      if (result['task'] == null) {
        throw Exception(
          result['message'] ?? 'Update failed',
        );
      }

      await loadTasks();
    } catch (e) {
      showMessage('Unable to update task: $e');
    }
  }

  // DELETE TASK
  Future<void> deleteTask(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text(
          'Are you sure you want to delete this task?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    try {
      final result = await ApiService.deleteTask(task.id);

      if (!mounted) return;

      if (result['message'] != 'Task deleted successfully') {
        throw Exception(
          result['message'] ?? 'Delete failed',
        );
      }

      await loadTasks();

      if (!mounted) return;

      showMessage('Task deleted successfully');
    } catch (e) {
      showMessage('Unable to delete task: $e');
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TaskMate',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // MY PROFILE BUTTON
          IconButton(
            tooltip: 'My Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
            icon: const Icon(Icons.account_circle),
          ),
          IconButton(
            tooltip: 'Refresh Tasks',
            onPressed: isLoading ? null : loadTasks,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to TaskMate!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Manage your daily tasks easily.',
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: loadTasks,
                      child: ListView(
                        children: [
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.7,
                            children: [
                              StatCard(
                                title: 'Total Tasks',
                                count: totalTasks,
                                color: Colors.indigo,
                              ),
                              StatCard(
                                title: 'Completed',
                                count: completedTasks,
                                color: Colors.green,
                              ),
                              StatCard(
                                title: 'Pending',
                                count: pendingTasks,
                                color: Colors.orange,
                              ),
                              StatCard(
                                title: 'Overdue',
                                count: overdueTasks,
                                color: Colors.red,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          StatCard(
                            title: 'Upcoming Tasks',
                            count: upcomingTasks,
                            color: Colors.blue,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'My Tasks',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: 'Search tasks...',
                              prefixIcon:
                                  const Icon(Icons.search),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  searchController.clear();
                                  setState(() {});
                                },
                              ),
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (_) {
                              setState(() {});
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: selectedFilter,
                            decoration: const InputDecoration(
                              labelText: 'Filter Tasks',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              'All',
                              'Pending',
                              'Completed',
                              'Overdue',
                            ]
                                .map(
                                  (filter) =>
                                      DropdownMenuItem<String>(
                                    value: filter,
                                    child: Text(filter),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  selectedFilter = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          if (filteredTasks.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'No matching tasks found.',
                                ),
                              ),
                            ),
                          ...filteredTasks.map(
                            (task) => TaskCard(
                              task: task,
                              onToggle: () => toggleTask(task),
                              onEdit: () =>
                                  showTaskDialog(task: task),
                              onDelete: () => deleteTask(task),
                              formatDate: formatDate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isLoading || isSaving
            ? null
            : () => showTaskDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}

// STATISTICS CARD
class StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(
                Icons.task_alt,
                color: color,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// TASK CARD
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String Function(DateTime) formatDate;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = !task.completed &&
        task.dueDateTime.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: task.completed,
                  onChanged: (_) => onToggle(),
                ),
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      decoration: task.completed
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit,
                    color: Colors.blue,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            if (task.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 46),
                child: Text(task.description),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 46),
              child: Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  Chip(
                    label: Text(task.priority),
                    visualDensity: VisualDensity.compact,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(formatDate(task.dueDateTime)),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        TimeOfDay.fromDateTime(task.dueDateTime)
                            .format(context),
                      ),
                    ],
                  ),
                  if (isOverdue)
                    const Text(
                      'OVERDUE',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (task.completed)
                    const Text(
                      'COMPLETED',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
