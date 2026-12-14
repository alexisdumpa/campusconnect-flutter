import 'package:flutter/material.dart';
import '../models/student.dart';
import 'student_form_screen.dart';

class StudentDetailScreen extends StatefulWidget {
  final Student student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  late Student _currentStudent;

  @override
  void initState() {
    super.initState();
    _currentStudent = widget.student;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentStudent.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              // Navigate to form, pass the student
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentFormScreen(student: _currentStudent),
                ),
              );
              // If updated successfully, pop back to the list to refresh
              if (result == true && mounted) {
                Navigator.pop(context, true);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                _currentStudent.name.isNotEmpty
                    ? _currentStudent.name[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  fontSize: 40,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _detailRow(context, Icons.person_outline, 'Full Name',
                      _currentStudent.name),
                  const Divider(),
                  _detailRow(context, Icons.email_outlined, 'Email',
                      _currentStudent.email),
                  const Divider(),
                  _detailRow(context, Icons.school_outlined, 'Course',
                      _currentStudent.course),
                  const Divider(),
                  _detailRow(context, Icons.format_list_numbered, 'Year Level',
                      'Year ${_currentStudent.yearLevel}'),
                  const Divider(),
                  _detailRow(context, Icons.badge_outlined, 'Student Number',
                      _currentStudent.studentNumber ?? 'Not provided'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
      BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
