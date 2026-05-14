import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/colors.dart';

class DebugPromoteScreen extends StatefulWidget {
  const DebugPromoteScreen({super.key});

  @override
  State<DebugPromoteScreen> createState() => _DebugPromoteScreenState();
}

class _DebugPromoteScreenState extends State<DebugPromoteScreen> {
  final _uidController = TextEditingController();
  final _emailController = TextEditingController();
  final _authService = AuthService();
  String? _message;
  bool _loading = false;

  @override
  void dispose() {
    _uidController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _promoteByUid() async {
    final uid = _uidController.text.trim();
    if (uid.isEmpty) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await _authService.promoteToAdminByUid(uid);
      setState(() {
        _message = 'Promoted user $uid to admin.';
      });
    } catch (e) {
      setState(() {
        _message = 'Failed: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _promoteByEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await _authService.promoteToAdminByEmail(email);
      setState(() {
        _message = 'Promoted user with email $email to admin.';
      });
    } catch (e) {
      setState(() {
        _message = 'Failed: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dev: Promote to Admin'),
        backgroundColor: AppColors.surface,
      ),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _uidController,
              decoration: const InputDecoration(labelText: 'User UID'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _promoteByUid,
              child: _loading ? const CircularProgressIndicator() : const Text('Promote by UID'),
            ),
            const Divider(height: 32),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'User Email'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _promoteByEmail,
              child: _loading ? const CircularProgressIndicator() : const Text('Promote by Email'),
            ),
            const SizedBox(height: 24),
            if (_message != null) Text(_message!, style: const TextStyle(color: Colors.yellow)),
          ],
        ),
      ),
    );
  }
}
