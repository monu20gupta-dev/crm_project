import 'package:flutter/material.dart';
import '../data/enquiry_api_service.dart';

class EnquiryDetailPage extends StatefulWidget {
  final Map<String, dynamic> enquiry;
  final Map<String, dynamic> user;

  const EnquiryDetailPage({
    super.key,
    required this.enquiry,
    required this.user,
  });
  @override
  State<EnquiryDetailPage> createState() => _EnquiryDetailPageState();
}

class _EnquiryDetailPageState extends State<EnquiryDetailPage> {
  final EnquiryApiService _apiService = EnquiryApiService();

  late Map<String, dynamic> enquiry;
  bool _isUpdating = false;
  bool _isLogsLoading = true;
  bool _isTasksLoading = true;

  List<dynamic> _activityLogs = [];
  List<dynamic> _tasks = [];

  final TextEditingController _taskTitleController = TextEditingController();
  final TextEditingController _taskDueDateController = TextEditingController();

  DateTime? _selectedTaskDueDate;

  List<dynamic> _users = [];
  bool _isUsersLoading = true;
  int? _selectedAssignedUserId;

  String _selectedLeadTemperature = 'cold';

  String _selectedTaskPriority = 'medium';

  String _selectedOutcome = '';

  @override
  void initState() {
    super.initState();
    enquiry = Map<String, dynamic>.from(widget.enquiry);
    _selectedAssignedUserId = enquiry['assigned_to'] as int?;
    _selectedLeadTemperature = (enquiry['lead_temperature'] ?? 'cold')
        .toString();
    _loadActivityLogs();
    _loadTasks();
    _loadUsers();
    _selectedOutcome = (enquiry['outcome'] ?? '').toString();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _apiService.getUsers();
      if (!mounted) return;
      setState(() {
        _users = users;
        _isUsersLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUsersLoading = false;
      });
    }
  }

  Future<void> _updateOutcome() async {
    if (_selectedOutcome.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select outcome')));
      return;
    }

    try {
      final response = await _apiService.updateOutcome(
        enquiryId: enquiry['id'] as int,
        outcome: _selectedOutcome,
        user: widget.user,
      );

      if (!mounted) return;

      setState(() {
        enquiry = Map<String, dynamic>.from(response['data']);
        _selectedOutcome = (response['data']['outcome'] ?? '').toString();
        _selectedLeadTemperature =
            (response['data']['lead_temperature'] ?? 'cold').toString();
      });

      await _loadTasks();
      await _loadActivityLogs();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Outcome updated')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _assignEnquiry() async {
    if (_selectedAssignedUserId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a user')));
      return;
    }

    try {
      final response = await _apiService.assignEnquiry(
        enquiryId: enquiry['id'] as int,
        assignedTo: _selectedAssignedUserId!,
        user: widget.user,
      );

      if (!mounted) return;

      setState(() {
        enquiry = Map<String, dynamic>.from(response['data']);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Enquiry assigned')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to assign enquiry: $e')));
    }
  }

  Future<void> _loadActivityLogs() async {
    try {
      final logs = await _apiService.getActivityLogs(enquiry['id'] as int);
      if (!mounted) return;
      setState(() {
        _activityLogs = logs;
        _isLogsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLogsLoading = false;
      });
    }
  }

  Future<void> _updateLeadTemperature() async {
    try {
      final response = await _apiService.updateLeadTemperature(
        enquiryId: enquiry['id'] as int,
        leadTemperature: _selectedLeadTemperature,
        user: widget.user,
      );

      if (!mounted) return;

      setState(() {
        enquiry = Map<String, dynamic>.from(response['data']);
        _selectedLeadTemperature =
            (response['data']['lead_temperature'] ?? 'cold').toString();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message'] ?? 'Lead temperature updated successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update lead temperature: $e')),
      );
    }
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await _apiService.getTasks(enquiry['id'] as int);
      if (!mounted) return;
      setState(() {
        _tasks = tasks;
        _isTasksLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isTasksLoading = false;
      });
    }
  }

  Future<void> _updateStatus(String status) async {
    try {
      setState(() {
        _isUpdating = true;
      });

      final response = await _apiService.updateEnquiryStatus(
        enquiryId: enquiry['id'] as int,
        status: status,
        user: widget.user,
      );

      if (!mounted) return;

      setState(() {
        enquiry = Map<String, dynamic>.from(response['data']);
      });

      await _apiService.createActivityLog(
        enquiryId: enquiry['id'] as int,
        outcome: status,
        note: 'Status changed to $status',
      );

      await _loadActivityLogs();
      await _loadTasks();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Status updated')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update status: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _createTask() async {
    if (_taskTitleController.text.trim().isEmpty ||
        _selectedTaskDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter task title and due date')),
      );
      return;
    }

    try {
      await _apiService.createTask(
        enquiryId: enquiry['id'] as int,
        title: _taskTitleController.text.trim(),
        dueDate: _selectedTaskDueDate!.toIso8601String(),
        priority: _selectedTaskPriority,
      );

      _taskTitleController.clear();
      _taskDueDateController.clear();
      _selectedTaskDueDate = null;
      _selectedTaskPriority = 'medium';

      await _loadTasks();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task created successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create task: $e')));
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'new':
        return Colors.blue;
      case 'contacted':
        return Colors.orange;
      case 'converted':
        return Colors.green;
      case 'lost':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(dynamic value) {
    if (value == null) return '-';

    try {
      final dateTime = DateTime.parse(value.toString()).toLocal();
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = dateTime.month.toString().padLeft(2, '0');
      final year = dateTime.year.toString();
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');

      return '$day-$month-$year $hour:$minute';
    } catch (e) {
      return value.toString();
    }
  }

  Widget _buildField(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        '$label: ${value ?? '-'}',
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildStatusButton({
    required String label,
    required String value,
    required Color color,
  }) {
    return ElevatedButton(
      onPressed: _isUpdating ? null : () => _updateStatus(value),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      child: Text(label),
    );
  }

  @override
  void dispose() {
    _taskTitleController.dispose();
    _taskDueDateController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final currentStatus = (enquiry['status'] ?? '').toString();

    Widget enquiryCard = Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Enquiry Details',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(currentStatus).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentStatus.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(currentStatus),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildField('Name', enquiry['student_name']),
            _buildField('Phone', enquiry['phone']),
            _buildField('Email', enquiry['email']),
            _buildField('Course', enquiry['course_name']),
            _buildField('Source', enquiry['source_name']),
            _buildField('Status', enquiry['status']),
            _buildField('Created At', _formatDateTime(enquiry['created_at'])),

            const SizedBox(height: 24),
            const Text(
              'Lead Temperature',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedLeadTemperature,
                    decoration: const InputDecoration(
                      labelText: 'Temperature',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'hot', child: Text('Hot')),
                      DropdownMenuItem(value: 'warm', child: Text('Warm')),
                      DropdownMenuItem(value: 'cold', child: Text('Cold')),
                      DropdownMenuItem(value: 'lost', child: Text('Lost')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedLeadTemperature = value ?? 'cold';
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _updateLeadTemperature,
                  child: const Text('Update'),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Text(
              'Outcome',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedOutcome.isEmpty ? null : _selectedOutcome,
                    decoration: const InputDecoration(
                      labelText: 'Select Outcome',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Interested',
                        child: Text('Interested'),
                      ),
                      DropdownMenuItem(
                        value: 'Very Interested',
                        child: Text('Very Interested'),
                      ),
                      DropdownMenuItem(
                        value: 'Call Later',
                        child: Text('Call Later'),
                      ),
                      DropdownMenuItem(
                        value: 'Not Reachable',
                        child: Text('Not Reachable'),
                      ),
                      DropdownMenuItem(
                        value: 'Not Interested',
                        child: Text('Not Interested'),
                      ),
                      DropdownMenuItem(
                        value: 'Admitted Elsewhere',
                        child: Text('Admitted Elsewhere'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedOutcome = value ?? '';
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _updateOutcome,
                  child: const Text('Update'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Assign Enquiry',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _isUsersLoading
                ? const CircularProgressIndicator()
                : Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _selectedAssignedUserId,
                          decoration: const InputDecoration(
                            labelText: 'Assign To',
                            border: OutlineInputBorder(),
                          ),
                          items: _users.map((user) {
                            return DropdownMenuItem<int>(
                              value: user['id'] as int,
                              child: Text('${user['name']} (${user['role']})'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedAssignedUserId = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _assignEnquiry,
                        child: const Text('Assign'),
                      ),
                    ],
                  ),
            const SizedBox(height: 24),
            const Text(
              'Update Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildStatusButton(
                  label: 'Contacted',
                  value: 'contacted',
                  color: Colors.orange,
                ),
                _buildStatusButton(
                  label: 'Converted',
                  value: 'converted',
                  color: Colors.green,
                ),
                _buildStatusButton(
                  label: 'Lost',
                  value: 'lost',
                  color: Colors.red,
                ),
              ],
            ),
            if (_isUpdating) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );

    Widget activityLogsCard = Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activity Logs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _isLogsLoading
                ? const Center(child: CircularProgressIndicator())
                : _activityLogs.isEmpty
                ? const Text('No activity logs found')
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _activityLogs.length,
                    itemBuilder: (context, index) {
                      final log = _activityLogs[index];
                      return ListTile(
                        leading: const Icon(Icons.history),
                        title: Text((log['outcome'] ?? '').toString()),
                        subtitle: Text((log['note'] ?? '').toString()),
                        trailing: Text(
                          _formatDateTime(log['created_at']),
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );

    Widget createTaskCard = Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create Task',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Task Title
            TextField(
              controller: _taskTitleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Due Date
            TextField(
              controller: _taskDueDateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Due Date',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2100),
                );

                if (pickedDate == null || !mounted) return;

                final pickedTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );

                if (pickedTime == null) return;

                final combined = DateTime(
                  pickedDate.year,
                  pickedDate.month,
                  pickedDate.day,
                  pickedTime.hour,
                  pickedTime.minute,
                );

                setState(() {
                  _selectedTaskDueDate = combined;
                  _taskDueDateController.text = _formatDateTime(
                    combined.toIso8601String(),
                  );
                });
              },
            ),
            const SizedBox(height: 12),

            // Priority Dropdown
            DropdownButtonFormField<String>(
              value: _selectedTaskPriority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: const [
                DropdownMenuItem(value: 'high', child: Text('High')),
                DropdownMenuItem(value: 'medium', child: Text('Medium')),
                DropdownMenuItem(value: 'low', child: Text('Low')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedTaskPriority = value ?? 'medium';
                });
              },
            ),
            const SizedBox(height: 12),

            // Button
            ElevatedButton(
              onPressed: _createTask,
              child: const Text('Create Task'),
            ),
          ],
        ),
      ),
    );

    Widget _buildPriorityBadge(String priority) {
      Color color;

      switch (priority) {
        case 'high':
          color = Colors.red;
          break;
        case 'medium':
          color = Colors.orange;
          break;
        case 'low':
          color = Colors.blue;
          break;
        default:
          color = Colors.grey;
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          priority.toUpperCase(),
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    Widget tasksCard = Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tasks',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _isTasksLoading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                ? const Text('No tasks found')
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      final dueDate = DateTime.parse(task['due_date']);
                      final now = DateTime.now();

                      final isOverdue =
                          task['status'] != 'completed' &&
                          dueDate.isBefore(now);
                      return ListTile(
                        leading: const Icon(Icons.task),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text((task['title'] ?? '').toString()),
                            ),
                            if (isOverdue)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'OVERDUE',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Due: ${_formatDateTime(task['due_date'])}'),
                            const SizedBox(height: 4),
                            _buildPriorityBadge(
                              (task['priority'] ?? 'medium').toString(),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text((task['status'] ?? '').toString()),
                            const SizedBox(width: 8),
                            if ((task['status'] ?? '').toString() !=
                                'completed')
                              ElevatedButton(
                                onPressed: () async {
                                  try {
                                    await _apiService.updateTaskStatus(
                                      taskId: task['id'] as int,
                                      status: 'completed',
                                    );
                                    await _loadTasks();
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Task marked completed'),
                                      ),
                                    );
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Failed to update task: $e',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Complete'),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Enquiry Details')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1100;

          if (isWide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: enquiryCard),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        activityLogsCard,
                        const SizedBox(height: 16),
                        createTaskCard,
                        const SizedBox(height: 16),
                        tasksCard,
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                enquiryCard,
                const SizedBox(height: 16),
                activityLogsCard,
                const SizedBox(height: 16),
                createTaskCard,
                const SizedBox(height: 16),
                tasksCard,
              ],
            ),
          );
        },
      ),
    );
  }
}
