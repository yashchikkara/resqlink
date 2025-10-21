// lib/screens/report_form.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../constants/custom_button.dart';
import '../constants/enum.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  LatLng? _selectedLocation;
  HazardType? _selectedHazard;
  int _selectedSeverity = 1; // 1 = Low, 2 = Medium, 3 = High
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();
  File? _pickedImage;

  Future<void> _pickImage() async {
    try {
      final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() {
          _pickedImage = File(picked.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Error picking image: $e")),
        );
      }
    }
  }

  Future<void> _submitReport() async {
    setState(() => _isLoading = true);

    final user = StorageService.getCurrentUser() ??
        UserModel(name: 'Test User', phone: '1234567890', role: UserType.victim);

    if (_selectedLocation == null ||
        _descriptionController.text.isEmpty ||
        _selectedHazard == null) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields.')),
      );
      return;
    }

    final report = ReportModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      latitude: _selectedLocation!.latitude,
      longitude: _selectedLocation!.longitude,
      description: _descriptionController.text.trim(),
      userPhone: user.phone,
      timestamp: DateTime.now(),
      userType: user.role,
      status: ReportStatus.pending,
      hazardType: _selectedHazard!,
      mediaUrl: _pickedImage?.path, // <-- store local file path
      severity: _selectedSeverity,
    );

    await StorageService.saveReport(report);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted successfully!')),
    );

    setState(() => _isLoading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Hazard Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Description
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Hazard Type
            DropdownButtonFormField<HazardType>(
              value: _selectedHazard,
              decoration: const InputDecoration(
                labelText: 'Hazard Type',
                border: OutlineInputBorder(),
              ),
              items: HazardType.values
                  .map(
                    (h) => DropdownMenuItem(
                  value: h,
                  child: Text(h.name.toUpperCase()),
                ),
              )
                  .toList(),
              onChanged: (v) => setState(() => _selectedHazard = v),
            ),
            const SizedBox(height: 16),

            // Severity
            DropdownButtonFormField<int>(
              value: _selectedSeverity,
              decoration: const InputDecoration(
                labelText: 'Severity',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Low')),
                DropdownMenuItem(value: 2, child: Text('Medium')),
                DropdownMenuItem(value: 3, child: Text('High')),
              ],
              onChanged: (v) => setState(() => _selectedSeverity = v!),
            ),
            const SizedBox(height: 16),

            // Image picker
            _pickedImage != null
                ? Column(
              children: [
                Image.file(
                  _pickedImage!,
                  height: 150,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => setState(() => _pickedImage = null),
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text('Remove Image', style: TextStyle(color: Colors.red)),
                ),
              ],
            )
                : TextButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text('Pick Image from Gallery'),
            ),
            const SizedBox(height: 16),

            // Location picker (simplified)
            CustomButton(
              text: _selectedLocation == null
                  ? 'Select Location'
                  : 'Change Location (${_selectedLocation!.latitude.toStringAsFixed(2)}, ${_selectedLocation!.longitude.toStringAsFixed(2)})',
              onPressed: () async {
                setState(() {
                  _selectedLocation = LatLng(19.0760, 72.8777); // Example
                });
              },
            ),
            const SizedBox(height: 24),

            // Submit button
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomButton(
              text: 'Submit Report',
              onPressed: _submitReport,
              backgroundColor: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }
}
