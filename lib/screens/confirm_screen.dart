import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart_cubit.dart';
import '../servies/auth_servies.dart';
import '../servies/email_servies.dart';

class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key});
  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final data =
        (await FirebaseFirestore.instance.doc('users/$uid').get()).data();
    if (!mounted) return;
    if (_address.text.isEmpty) _address.text = data?['address'] ?? '';
    if (_phone.text.isEmpty) _phone.text = data?['phone'] ?? '';
  }

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _order() async {
    // Cubit ko current snapshot 'state' property bata read garincha
    // (.read() le rebuild trigger gardaina, euta patak matra value lincha)
    final cartCubit = context.read<CartCubit>();
    if (!_form.currentState!.validate() || cartCubit.state.count == 0) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final summary = cartCubit.state.items.entries
          .map((e) => '${e.key.name} x${e.value}')
          .join(', ');
      final amount = cartCubit.state.total;
      await FirebaseFirestore.instance
          .collection('users/${user.uid}/orders')
          .add({
        'items': summary,
        'amount': amount,
        'address': _address.text.trim(),
        'phone': _phone.text.trim(),
        'payment': 'COD',
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await FirebaseFirestore.instance.doc('users/${user.uid}').set({
        'address': _address.text.trim(),
        'phone': _phone.text.trim(),
      }, SetOptions(merge: true));
      final sent = await EmailService.sendOrderConfirmationEmail(
        toEmail: user.email ?? '',
        toName: await AuthService.getCurrentUserName(),
        productName: summary,
        productPrice: amount,
      );
      cartCubit.clear();
      messenger.showSnackBar(SnackBar(
          content: Text(sent
              ? 'Order placed. Email sent.'
              : 'Order placed. Email failed.')));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          TextFormField(
            controller: _address,
            decoration: const InputDecoration(
                labelText: 'Delivery address', border: OutlineInputBorder()),
            validator: (v) =>
                (v ?? '').trim().length < 5 ? 'Address halnus' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
                labelText: 'Phone', border: OutlineInputBorder()),
            validator: (v) =>
                RegExp(r'^\+?[0-9]{7,15}$').hasMatch((v ?? '').trim())
                    ? null
                    : 'Valid phone halnus',
          ),
          const ListTile(
              leading: Icon(Icons.payments), title: Text('Cash on Delivery')),
          BlocBuilder<CartCubit, CartState>(
            builder: (_, cartState) => Text(
                'Total: Rs. ${cartState.total.toStringAsFixed(2)}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _order,
            child: Text(_busy ? 'Please wait...' : 'Place Order'),
          ),
        ]),
      ),
    );
  }
}
