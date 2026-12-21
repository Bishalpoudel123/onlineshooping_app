import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'admin_screen.dart';

/// Email verify nabhai admin panel khuldaina
class AdminGate extends StatefulWidget {
  const AdminGate({super.key});
  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  bool _verified = false;
  bool _busy = true;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.currentUser!.reload();
      final user = FirebaseAuth.instance.currentUser!;
      _verified = user.emailVerified;
      // rules le naya verification dekhna token refresh garnuparcha
      if (_verified) await user.getIdToken(true);
      _message = _verified ? '' : 'Email aajhai verify bhayeko chaina.';
    } catch (e) {
      _verified = false;
      _message = 'Error: $e';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.currentUser!.sendEmailVerification();
      _message = 'Link pathaiyo. Inbox/Spam check garnus.';
    } catch (e) {
      _message = 'Error: $e';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_verified) return const AdminScreen();
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Verification')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.mark_email_unread, size: 72, color: Colors.red),
            const SizedBox(height: 16),
            Text('$email verify garnus', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(_message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: _busy ? null : _send,
                child: const Text('Verification email pathaunus')),
            TextButton(
                onPressed: _busy ? null : _check,
                child: const Text('Maile verify gare')),
          ]),
        ),
      ),
    );
  }
}
