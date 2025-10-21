
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageSelectionScreen extends StatelessWidget {
  final Function(Locale) setLocale;

  const LanguageSelectionScreen({super.key, required this.setLocale});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Language')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLanguageButton(context, 'English', 'en'),
            const SizedBox(height: 20),
            _buildLanguageButton(context, 'हिंदी', 'hi'),
            const SizedBox(height: 20),
            _buildLanguageButton(context, 'Español', 'es'),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageButton(BuildContext context, String language, String code) {
    return ElevatedButton(
      onPressed: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('language', code);
        setLocale(Locale(code));
      },
      child: Text(
        language,
        style: const TextStyle(fontSize: 18),
      ),
    );
  }
}