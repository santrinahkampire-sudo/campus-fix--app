import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/issue_repository.dart';
import '../widgets/brand_header.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key, required this.onSubmitted});
  final VoidCallback onSubmitted;
  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _location = TextEditingController();
  final _description = TextEditingController();
  String? _category;
  XFile? _photo;
  bool _sending = false;

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 78, maxWidth: 1600);
    if (image != null) setState(() => _photo = image);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await IssueRepository().submit(category: _category!, location: _location.text, description: _description.text, photoPath: _photo?.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report submitted successfully')));
      _formKey.currentState!.reset();
      _location.clear();
      _description.clear();
      setState(() {
        _category = null;
        _photo = null;
      });
      widget.onSubmitted();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save report: $error')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const BrandHeader(compact: true)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('NEW REPORT', style: TextStyle(color: Color(0xFF0E6DE5), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              const Text('Report an issue', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const Text('Tell us what needs attention and where.', style: TextStyle(color: Color(0xFF718096))),
              const SizedBox(height: 26),
              // ignore: deprecated_member_use
              DropdownButtonFormField<String>(value: _category, decoration: const InputDecoration(labelText: 'Category', hintText: 'Select an issue type'), items: ['Electrical', 'Plumbing', 'Wi-Fi', 'Furniture', 'Other'].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(), onChanged: (value) => setState(() => _category = value), validator: (value) => value == null ? 'Select a category' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _location, decoration: const InputDecoration(labelText: 'Location', hintText: 'Building, floor or room', suffixIcon: Icon(Icons.location_on_outlined)), validator: (value) => value == null || value.trim().isEmpty ? 'Enter the location' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _description, maxLines: 5, decoration: const InputDecoration(labelText: 'Description', hintText: "Describe what's wrong and any helpful details..."), validator: (value) => value == null || value.trim().length < 10 ? 'Add a short description' : null),
              const SizedBox(height: 16),
              OutlinedButton.icon(onPressed: _pickPhoto, icon: const Icon(Icons.add_a_photo_outlined), label: Text(_photo == null ? 'Add photo' : 'Photo added · Tap to replace'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(66), alignment: Alignment.centerLeft, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))),
              if (_photo != null) ...[const SizedBox(height: 10), ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(_photo!.path), height: 150, fit: BoxFit.cover))],
              const SizedBox(height: 24),
              FilledButton(onPressed: _sending ? null : _submit, child: Text(_sending ? 'Submitting...' : 'Submit report')),
            ],
          ),
        ),
      ),
    );
  }
}