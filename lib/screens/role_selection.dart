import 'package:flutter/material.dart';
import '../constants/enum.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import 'home.dart';

class RoleSelectionScreen extends StatefulWidget {
  final void Function(Locale) setLocale;
  const RoleSelectionScreen({super.key, required this.setLocale});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserType? _selectedRole;
  bool _showDetailsScreen = false;
  bool _isPasswordVisible = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Move to next step
  void _nextScreen() {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a role")),
      );
      return;
    }
    setState(() => _showDetailsScreen = true);
  }

  // Save user & navigate
  void _proceed() async {
    // Admin password validation
    if (_selectedRole == UserType.admin &&
        _passwordController.text.trim() != "pseudocoders") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Incorrect admin password")),
      );
      return;
    }

    // Non-admin validation
    if (_selectedRole != UserType.admin &&
        (_nameController.text.isEmpty || _phoneController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter name and phone")),
      );
      return;
    }

    // Save user
    await StorageService.saveCurrentUser(
      UserModel(
        name: _selectedRole == UserType.admin ? "Admin" : _nameController.text,
        phone: _selectedRole == UserType.admin ? "" : _phoneController.text,
        role: _selectedRole!,
      ),
    );

    // Navigate to Home
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          userType: _selectedRole!,
          setLocale: widget.setLocale,
        ),
      ),
    );
  }

  // Role selection buttons
  Widget _roleButton(UserType type, String label) {
    final bool selected = _selectedRole == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = type),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6B46C1), Color(0xFF9333EA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          border: selected ? Border.all(color: Colors.orange, width: 3) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_getRoleIcon(type), color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getRoleIcon(UserType type) {
    switch (type) {
      case UserType.victim:
        return Icons.person;
      case UserType.rescuer:
        return Icons.medical_services;
      case UserType.admin:
        return Icons.admin_panel_settings;
    }
  }

  void _changeLanguage() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text("English"),
            onTap: () {
              widget.setLocale(const Locale('en'));
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text("हिंदी"),
            onTap: () {
              widget.setLocale(const Locale('hi'));
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text("मराठी"),
            onTap: () {
              widget.setLocale(const Locale('mr'));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelectionScreen() => Column(
    children: [
      _roleButton(UserType.victim, "Victim"),
      _roleButton(UserType.rescuer, "Rescuer"),
      _roleButton(UserType.admin, "Admin"),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: _nextScreen,
        style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            backgroundColor: Colors.orange),
        child: const Text("Next", style: TextStyle(fontSize: 18)),
      ),
    ],
  );

  Widget _buildDetailsScreen() => Column(
    children: [
      if (_selectedRole != UserType.admin) ...[
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
              labelText: "Name", border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneController,
          decoration: const InputDecoration(
              labelText: "Phone Number", border: OutlineInputBorder()),
          keyboardType: TextInputType.phone,
        ),
      ],
      if (_selectedRole == UserType.admin) ...[
        TextField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            labelText: "Admin Password",
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: Icon(_isPasswordVisible
                  ? Icons.visibility_off
                  : Icons.visibility),
              onPressed: () =>
                  setState(() => _isPasswordVisible = !_isPasswordVisible),
            ),
          ),
        ),
      ],
      const SizedBox(height: 20),
      ElevatedButton(
        onPressed: _proceed,
        style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            backgroundColor: Colors.orange),
        child: const Text("Proceed", style: TextStyle(fontSize: 18)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Your Role"),
        leading: _showDetailsScreen
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _showDetailsScreen = false),
        )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: _changeLanguage,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _showDetailsScreen
            ? _buildDetailsScreen()
            : _buildRoleSelectionScreen(),
      ),
    );
  }
}
