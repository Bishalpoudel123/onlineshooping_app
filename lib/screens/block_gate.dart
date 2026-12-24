import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart_cubit.dart';
import '../servies/auth_servies.dart';
import 'login.dart';

class BlockGate extends StatefulWidget {
  final Widget child;
  const BlockGate({super.key, required this.child});
  @override
  State<BlockGate> createState() => _BlockGateState();
}

class _BlockGateState extends State<BlockGate> {
  final _me = FirebaseFirestore.instance
      .doc('users/${FirebaseAuth.instance.currentUser!.uid}')
      .snapshots();

  Future<void> _logout() async {
    final navigator = Navigator.of(context);
    await AuthService.signOut();
    context.read<CartCubit>().clear();
    navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const Login()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _me,
      builder: (context, snap) {
        if (snap.data?.data()?['blocked'] != true) return widget.child;
        // khuleka aru screen haru banda garne
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(this.context).popUntil((r) => r.isFirst);
        });
        return Scaffold(
          body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.block, size: 80, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Tapaiko account block gariyeko cha.'),
              const SizedBox(height: 16),
              FilledButton(onPressed: _logout, child: const Text('Logout')),
            ]),
          ),
        );
      },
    );
  }
}
