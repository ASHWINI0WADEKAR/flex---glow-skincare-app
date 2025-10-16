import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'reminder_service.dart';

class ReminderPage extends StatefulWidget {
  @override
  _ReminderPageState createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  List<Map<String, dynamic>> _reminders = [];
  
  @override
  void initState() {
    super.initState();
    _loadReminders();
  }
  
  _loadReminders() async {
    final reminders = await ReminderService.getReminders();
    setState(() {
      _reminders = reminders;
    });
  }
  
  _addReminder() {
    showDialog(
      context: context,
      builder: (context) => _ReminderDialog(
        onSave: (reminder) {
          setState(() {
            _reminders.add(reminder);
          });
          _saveReminder(reminder);
        },
      ),
    );
  }
  
  _editReminder(Map<String, dynamic> reminder) {
    showDialog(
      context: context,
      builder: (context) => _ReminderDialog(
        initialReminder: reminder,
        onSave: (updatedReminder) {
          setState(() {
            _reminders.removeWhere((r) => r['key'] == reminder['key']);
            _reminders.add(updatedReminder);
          });
          _saveReminder(updatedReminder);
        },
      ),
    );
  }
  
  _saveReminder(Map<String, dynamic> reminder) async {
    try {
      await ReminderService.saveReminder(reminder['key'], reminder);
      
      // Get frequency information
      final frequencyPerDay = reminder['frequencyPerDay'] ?? 1;
      final intervalHours = reminder['intervalHours'] ?? 4;
      
      if (frequencyPerDay > 1) {
        // Schedule multiple reminders throughout the day
        final timeParts = reminder['time'].split(':');
        final now = DateTime.now();
        final startTime = DateTime(now.year, now.month, now.day, 
            int.parse(timeParts[0]), int.parse(timeParts[1]));
        
        await ReminderService.scheduleMultipleDailyReminders(
          baseId: reminder['key'].hashCode,
          title: reminder['title'],
          body: reminder['body'],
          startTime: startTime,
          countPerDay: frequencyPerDay,
          intervalHours: intervalHours,
        );
      } else {
        // Schedule single daily reminder
        final time = TimeOfDay(
          hour: int.parse(reminder['time'].split(':')[0]),
          minute: int.parse(reminder['time'].split(':')[1]),
        );
        
        final now = DateTime.now();
        var scheduledTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
        
        if (scheduledTime.isBefore(now)) {
          scheduledTime = scheduledTime.add(Duration(days: 1));
        }
        
        await ReminderService.scheduleReminder(
          id: reminder['key'].hashCode,
          title: reminder['title'],
          body: reminder['body'],
          scheduledTime: scheduledTime,
        );
      }
      
      if (mounted) {
        String message = 'Reminder set for ${reminder['time']}';
        if (frequencyPerDay > 1) {
          message += ' ($frequencyPerDay times per day)';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error saving reminder: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to set reminder'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  // Categorize reminders by time of day
  String _getTimeCategory(String timeString) {
    final hour = int.parse(timeString.split(':')[0]);
    if (hour >= 5 && hour < 12) {
      return 'Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Afternoon';
    } else {
      return 'Evening';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    // Group reminders by time category
    final morningReminders = _reminders.where((r) => _getTimeCategory(r['time']) == 'Morning').toList();
    final afternoonReminders = _reminders.where((r) => _getTimeCategory(r['time']) == 'Afternoon').toList();
    final eveningReminders = _reminders.where((r) => _getTimeCategory(r['time']) == 'Evening').toList();
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5E6D3),
              Color(0xFFE8D5C4),
              Color(0xFFDDBEA9),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back, color: Color(0xFF8B5A3C)),
                      style: IconButton.styleFrom(
                        backgroundColor: Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      "Skincare Reminders",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: _addReminder,
                      icon: Icon(Icons.add, color: Color(0xFF8B5A3C)),
                      style: IconButton.styleFrom(
                        backgroundColor: Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Reminders List organized by time of day
              Expanded(
                child: _reminders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_none,
                              size: 80,
                              color: Color(0xFF8B5A3C).withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No Reminders Set",
                              style: TextStyle(
                                color: Color(0xFF6F4E37),
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Tap + to add your first skincare reminder",
                              style: TextStyle(
                                color: Color(0xFF8B5A3C),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (morningReminders.isNotEmpty) ...[
                              _buildTimeSection('Morning Skincare Time', Icons.wb_sunny, morningReminders, Color(0xFFFFD54F)),
                              const SizedBox(height: 20),
                            ],
                            if (afternoonReminders.isNotEmpty) ...[
                              _buildTimeSection('Afternoon Skincare Time', Icons.wb_twilight, afternoonReminders, Color(0xFFFFB74D)),
                              const SizedBox(height: 20),
                            ],
                            if (eveningReminders.isNotEmpty) ...[
                              _buildTimeSection('Evening Skincare Time', Icons.nights_stay, eveningReminders, Color(0xFF64B5F6)),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildTimeSection(String title, IconData icon, List<Map<String, dynamic>> reminders, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...reminders.map((reminder) {
          final frequencyPerDay = reminder['frequencyPerDay'] ?? 1;
          final intervalHours = reminder['intervalHours'] ?? 4;
          
          return Container(
            margin: EdgeInsets.only(bottom: 12),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0xFFFAF7F2).withOpacity(0.95),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFFCB997E).withOpacity(0.2),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder['title'],
                        style: TextStyle(
                          color: Color(0xFF6F4E37),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reminder['body'],
                        style: TextStyle(
                          color: Color(0xFF8B5A3C),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        frequencyPerDay > 1 
                          ? "Starting at ${reminder['time']} ($intervalHours hrs interval)"
                          : "Daily at ${reminder['time']}",
                        style: TextStyle(
                          color: Color(0xFF8B5A3C),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (frequencyPerDay > 1) ...[
                        const SizedBox(height: 2),
                        Text(
                          "$frequencyPerDay times per day",
                          style: TextStyle(
                            color: Color(0xFF8B5A3C),
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _editReminder(reminder),
                  icon: Icon(Icons.edit, color: Colors.blue),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _reminders.removeWhere((r) => r['key'] == reminder['key']);
                    });
                    ReminderService.cancelReminder(reminder['key'].hashCode);
                  },
                  icon: Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}

class _ReminderDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;
  final Map<String, dynamic>? initialReminder;
  
  _ReminderDialog({required this.onSave, this.initialReminder});
  
  @override
  _ReminderDialogState createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _frequencyPerDay = 1; // How many times per day
  int _intervalHours = 4; // Hours between reminders
  
  final List<Map<String, String>> _presetReminders = [
    {'title': 'Morning Skincare', 'body': 'Time for your morning skincare routine!'},
    {'title': 'Face Wash', 'body': 'Don\'t forget to wash your face!'},
    {'title': 'Evening Skincare', 'body': 'Time for your evening skincare routine!'},
    {'title': 'Apply Moisturizer', 'body': 'Keep your skin hydrated!'},
    {'title': 'Sunscreen Reminder', 'body': 'Apply sunscreen before going out!'},
    {'title': 'Face Yoga', 'body': 'Time for your face yoga exercises!'},
  ];
  
  @override
  void initState() {
    super.initState();
    if (widget.initialReminder != null) {
      _titleController.text = widget.initialReminder!['title'];
      _bodyController.text = widget.initialReminder!['body'];
      final timeParts = widget.initialReminder!['time'].split(':');
      _selectedTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      );
      _frequencyPerDay = widget.initialReminder!['frequencyPerDay'] ?? 1;
      _intervalHours = widget.initialReminder!['intervalHours'] ?? 4;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Color(0xFFFAF7F2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.initialReminder == null ? "Add Reminder" : "Edit Reminder",
        style: TextStyle(
          color: Color(0xFF6F4E37),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Preset Reminders
            Text(
              "Quick Select:",
              style: TextStyle(
                color: Color(0xFF8B5A3C),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _presetReminders.map((preset) {
                return ActionChip(
                  label: Text(preset['title']!),
                  onPressed: () {
                    _titleController.text = preset['title']!;
                    _bodyController.text = preset['body']!;
                  },
                  backgroundColor: Color(0xFF8B5A3C).withOpacity(0.1),
                  labelStyle: TextStyle(color: Color(0xFF8B5A3C)),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: "Reminder Title",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyController,
              decoration: InputDecoration(
                labelText: "Reminder Message",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            
            // Frequency selector
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF8B5A3C).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    "Frequency",
                    style: TextStyle(
                      color: Color(0xFF8B5A3C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text("1x", style: TextStyle(color: Color(0xFF6F4E37))),
                      Slider(
                        value: _frequencyPerDay.toDouble(),
                        min: 1,
                        max: 6,
                        divisions: 5,
                        onChanged: (value) {
                          setState(() {
                            _frequencyPerDay = value.toInt();
                          });
                        },
                      ),
                      Text("${_frequencyPerDay}x per day", style: TextStyle(color: Color(0xFF6F4E37))),
                    ],
                  ),
                  if (_frequencyPerDay > 1) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Interval: $_intervalHours hours",
                      style: TextStyle(
                        color: Color(0xFF8B5A3C),
                        fontSize: 12,
                      ),
                    ),
                    Slider(
                      value: _intervalHours.toDouble(),
                      min: 1,
                      max: 12,
                      divisions: 11,
                      onChanged: (value) {
                        setState(() {
                          _intervalHours = value.toInt();
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Time Picker
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF8B5A3C).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    "Reminder Time",
                    style: TextStyle(
                      color: Color(0xFF8B5A3C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime,
                      );
                      if (time != null) {
                        setState(() {
                          _selectedTime = time;
                        });
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFFCB997E)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.access_time, color: Color(0xFF8B5A3C)),
                          const SizedBox(width: 8),
                          Text(
                            _selectedTime.format(context),
                            style: TextStyle(
                              color: Color(0xFF6F4E37),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel", style: TextStyle(color: Color(0xFF8B5A3C))),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleController.text.isNotEmpty && _bodyController.text.isNotEmpty) {
              final reminder = {
                'key': widget.initialReminder?['key'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
                'title': _titleController.text,
                'body': _bodyController.text,
                'time': '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                'frequencyPerDay': _frequencyPerDay,
                'intervalHours': _intervalHours,
              };
              widget.onSave(reminder);
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF8B5A3C),
            foregroundColor: Colors.white,
          ),
          child: Text(widget.initialReminder == null ? "Save" : "Update"),
        ),
      ],
    );
  }
}
