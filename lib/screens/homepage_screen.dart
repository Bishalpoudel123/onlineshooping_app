import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart_cubit.dart';
import '../models/product.dart';
import 'detail_screen.dart';

class HomepageScreen extends StatefulWidget {
  const HomepageScreen({super.key});
  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  String _query = '';
  bool _lowFirst = true;
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Products'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
                tooltip: 'Sort by price',
                icon:
                    Icon(_lowFirst ? Icons.arrow_upward : Icons.arrow_downward),
                onPressed: () => setState(() => _lowFirst = !_lowFirst)),
          ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder()),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream:
                FirebaseFirestore.instance.collection('products').snapshots(),
            builder: (context, snap) {
              if (snap.hasError) return Center(child: Text('${snap.error}'));
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = snap.data!.docs
                  .map((d) => ProductCart.fromMap(d.id, d.data()))
                  .toList();
              final list = all
                  .where((p) =>
                      (_category == 'All' || p.category == _category) &&
                      p.name.toLowerCase().contains(_query.toLowerCase()))
                  .toList()
                ..sort((a, b) => _lowFirst
                    ? a.price.compareTo(b.price)
                    : b.price.compareTo(a.price));
              return Column(children: [
                Wrap(spacing: 8, children: [
                  for (final c in {'All', ...all.map((p) => p.category)})
                    ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ]),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Colors.red, Colors.deepOrange]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('ShopNepal\nCash on Delivery available',
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisExtent: 250,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final p = list[i];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => DetailScreen(product: p))),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Image.network(p.image,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                          Icons.broken_image,
                                          size: 60)),
                                ),
                                ListTile(
                                  title: Text(p.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  subtitle:
                                      Text('Rs. ${p.price.toStringAsFixed(0)}'),
                                  trailing: IconButton(
                                      icon: const Icon(Icons.add_shopping_cart,
                                          color: Colors.red),
                                      // cart.change(p, 1) ko sattama:
                                      // context.read<CartCubit>() le CartCubit
                                      // instance pauchha (BlocProvider bata,
                                      // jun main.dart ma app ko top ma raakhieko cha)
                                      onPressed: () => context
                                          .read<CartCubit>()
                                          .change(p, 1)),
                                ),
                              ]),
                        ),
                      );
                    },
                  ),
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}
