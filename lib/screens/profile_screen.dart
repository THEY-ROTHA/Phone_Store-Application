// lib/screens/profile_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? user;
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('user');
    if (raw != null) {
      user = jsonDecode(raw) as Map<String, dynamic>;
      nameCtrl.text = user!['name'] ?? '';
      emailCtrl.text = user!['email'] ?? '';
      setState(() {});
    }
  }

  Future<void> _saveProfile() async {
    setState(() => saving = true);

    // Try to call update_user.php (server must implement it). If server not present,
    // fallback to locally saving SharedPreferences.
    try {
      final res = await ApiService().updateUser(
        id: user?['id']?.toString() ?? '',
        name: nameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
        password: passCtrl.text.isEmpty ? null : passCtrl.text,
      );

      if (res['status'] == 'success') {
        // update local copy
        final prefs = await SharedPreferences.getInstance();
        final updatedUser = res['user'] ?? {'id': user?['id'], 'name': nameCtrl.text.trim(), 'email': emailCtrl.text.trim()};
        await prefs.setString('user', jsonEncode(updatedUser));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
      } else {
        // fallback local save
        final prefs = await SharedPreferences.getInstance();
        final local = {'id': user?['id'], 'name': nameCtrl.text.trim(), 'email': emailCtrl.text.trim()};
        await prefs.setString('user', jsonEncode(local));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved locally (server update failed)')));
      }
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();
      final local = {'id': user?['id'], 'name': nameCtrl.text.trim(), 'email': emailCtrl.text.trim()};
      await prefs.setString('user', jsonEncode(local));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved locally (exception)')));
    } finally {
      setState(() => saving = false);
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: kPrimaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          CircleAvatar(radius: 36, backgroundColor: kPrimaryColor, child: Text((user!['name'] ?? 'U').toString().substring(0,1).toUpperCase())),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full name')),
          const SizedBox(height: 8),
          TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 8),
          TextField(controller: passCtrl, decoration: const InputDecoration(labelText: 'New Password (leave blank to keep)'), obscureText: true),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: ElevatedButton(
                onPressed: saving ? null : _saveProfile,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                child: saving ? const CircularProgressIndicator(color: Colors.white) : const Text('Save'),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Logout'),
            ),
          ])
        ]),
      ),
    );
  }
}
