import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../models/student.dart';

class StudentFormScreen extends StatefulWidget {
  final Student?
      student; // If null, we are creating. If provided, we are editing.

  const StudentFormScreen({super.key, this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _courseCtrl;
  late TextEditingController _snumCtrl;
  int _yearLevel = 1;
  bool _isSaving = false;

  bool get _isEdit => widget.student != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.student?.name ?? '');
    _emailCtrl = TextEditingController(text: widget.student?.email ?? '');
    _courseCtrl = TextEditingController(text: widget.student?.course ?? '');
    _snumCtrl =
        TextEditingController(text: widget.student?.studentNumber ?? '');
    _yearLevel = widget.student?.yearLevel ?? 1;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _courseCtrl.dispose();
    _snumCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final data = {
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'course': _courseCtrl.text.trim(),
      'year_level': _yearLevel,
      'student_number':
          _snumCtrl.text.trim().isEmpty ? null : _snumCtrl.text.trim(),
    };

    try {
      if (_isEdit) {
        await ApiService().updateStudent(widget.student!.id, data);
      } else {
        await ApiService().createStudent(data);
      }
      if (mounted)
        Navigator.pop(context, true); // Return true to refresh the list
    } on DioException catch (e) {
      if (mounted) {
        String errorMsg = e.response?.data['message'] ?? 'Failed to save.';
        if (e.response?.statusCode == 422) {
          final errors = e.response?.data['errors'] as Map;
          errorMsg = errors.values.first[0];
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Student' : 'New Student')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email Address *',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _courseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Course *',
                  prefixIcon: Icon(Icons.school_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.trim().isEmpty ? 'Course is required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _yearLevel,
                decoration: const InputDecoration(
                  labelText: 'Year Level *',
                  prefixIcon: Icon(Icons.format_list_numbered),
                  border: OutlineInputBorder(),
                ),
                items: List.generate(
                    5,
                    (i) => DropdownMenuItem(
                        value: i + 1, child: Text('Year ${i + 1}'))),
                onChanged: (v) => setState(() => _yearLevel = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _snumCtrl,
                decoration: const InputDecoration(
                  labelText: 'Student Number (Optional)',
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_isEdit ? 'Save Changes' : 'Create Student',
                          style: const TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
