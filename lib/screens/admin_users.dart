import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../servies/admin_service.dart';

class AdminUsers extends StatefulWidget {
  const AdminUsers({super.key});
  @override
  State<AdminUsers> createState() => _AdminUsersState();
}

class _AdminUsersState extends State<AdminUsers> {
  final _users = AdminService.users();
  final _admins = AdminService.admins();
  String _query = '';
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _lastUsers = [];

  Future<void> _run(String title, Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Yes')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await action();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _addByEmail() async {
    var email = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin ko email'),
        content: TextField(
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'jasto: ram@gmail.com'),
            onChanged: (v) => email = v.trim()),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (!email.contains('@') || email.contains('/')) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Valid email halnus')));
      return;
    }

    final lower = email.toLowerCase();

    // Yo email le app ma pahila nai account banaieko cha ki check garne —
    // navaye admin doc banaera kehi faida hudaina (tyo email le kahilei
    // login nai garna sakdaina jabasamma account exist gardaina).
    final match = _lastUsers
        .where((d) => '${d.data()['email'] ?? ''}'.toLowerCase() == lower);

    if (match.isEmpty) {
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Account fela parena'),
          content: Text('$email le ta app ma account banaieko dekhiena.\n\n'
              'Pahila tyo manchhe lai app ma Sign Up garna lagaunus, '
              'ani feri "Email bata admin thapne" bata add garnus.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Thik cha')),
          ],
        ),
      );
      return;
    }

    final name = '${match.first.data()['name'] ?? email}';
    await _run('$name ($email) lai admin banaune?',
        () => AdminService.addAdmin(email));
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(
              hintText: 'Name wa email search', prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => _query = v.toLowerCase()),
        ),
      ),
      Expanded(
        child: StreamBuilder<Map<String, String>>(
          stream: _admins,
          builder: (_, admins) => StreamBuilder(
            stream: _users,
            builder: (_, users) {
              final error = admins.error ?? users.error;
              if (error != null) return Center(child: Text('$error'));
              if (!admins.hasData || !users.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final roles = admins.data!;
              final myRole = roles[AdminService.myEmail];
              final iAmAdmin = myRole != null; // admin wa super, duvai
              final iAmSuper = myRole == 'super';
              _lastUsers = users.data!.docs;
              final docs = users.data!.docs.where((d) =>
                  '${d.data()['name']} ${d.data()['email']}'
                      .toLowerCase()
                      .contains(_query));
              return ListView(children: [
                // Ab jun koi admin (super nabhaye pani) le naya admin add garna sakcha
                if (iAmAdmin)
                  ListTile(
                    leading: const Icon(Icons.person_add),
                    title: const Text('Email bata admin thapne'),
                    onTap: _addByEmail,
                  ),
                for (final d in docs)
                  _tile(
                      d.id,
                      d.data(),
                      roles['${d.data()['email']}'.toLowerCase()],
                      iAmAdmin,
                      iAmSuper),
              ]);
            },
          ),
        ),
      ),
    ]);
  }

  Widget _tile(String uid, Map<String, dynamic> u, String? role, bool iAmAdmin,
      bool iAmSuper) {
    final blocked = u['blocked'] == true;
    final name = '${u['name'] ?? 'User'}';
    final canBlock = role == null;
    // Jun koi admin le normal admin add/remove garna sakcha; tara
    // 'super' role lai matra super admin le nai touch garna milos
    // (aafai lai super bata hataune galti ya normal admin le super
    // hataune jasto risk roknu ko lagi).
    final canRole =
        (role == 'super' ? iAmSuper : iAmAdmin) && (role != null || !blocked);
    return ListTile(
      leading: Icon(blocked ? Icons.block : Icons.person,
          color: blocked ? Colors.red : null),
      title: Text(name),
      subtitle: Text([
        '${u['email'] ?? ''}',
        if (role != null) role == 'super' ? 'Super admin' : 'Admin',
        if (blocked) 'Blocked',
      ].join('  •  ')),
      trailing: !canBlock && !canRole
          ? null
          : PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'block') {
                  _run('$name lai ${blocked ? 'unblock' : 'block'} garne?',
                      () => AdminService.setBlocked(uid, !blocked));
                } else if (role == null) {
                  _run('$name lai admin banaune?',
                      () => AdminService.addAdmin('${u['email']}'));
                } else {
                  _run('$name lai admin bata hataune?',
                      () => AdminService.removeAdmin('${u['email']}'));
                }
              },
              itemBuilder: (_) => [
                if (canBlock)
                  PopupMenuItem(
                      value: 'block',
                      child: Text(blocked ? 'Unblock' : 'Block')),
                if (canRole)
                  PopupMenuItem(
                      value: 'role',
                      child:
                          Text(role == null ? 'Make admin' : 'Remove admin')),
              ],
            ),
    );
  }
}
