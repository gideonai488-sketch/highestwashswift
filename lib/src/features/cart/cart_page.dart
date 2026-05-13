import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/supabase_providers.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});
  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  final notes = TextEditingController();
  final qty = TextEditingController(text: '1');
  final List<String> photos = [];

  Future<void> pickPhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.camera);
    if (file != null) setState(() => photos.add(file.path));
  }

  Future<void> placeOrder() async {
    final user = ref.read(authUserProvider).value;
    if (user == null) return;
    await ref.read(supabaseProvider).from('orders').insert({
      'user_id': user.id,
      'service_id': 'mixed-laundry',
      'service_name': 'Laundry Booking',
      'quantity': int.tryParse(qty.text) ?? 1,
      'notes': notes.text,
      'photos': photos,
      'currency': 'GHS',
    });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed. Waiting for bids.')));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authUserProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Cart / Checkout')),
      body: user == null
          ? const Center(child: Text('Please sign in first.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(controller: qty, decoration: const InputDecoration(labelText: 'Quantity')),
                TextField(controller: notes, decoration: const InputDecoration(labelText: 'Notes for merchant/rider')),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: photos.map((p) => Chip(label: Text(p.split('/').last))).toList()),
                OutlinedButton.icon(onPressed: pickPhoto, icon: const Icon(Icons.camera_alt_outlined), label: const Text('Take photo of items')),
                const SizedBox(height: 8),
                FilledButton(onPressed: placeOrder, child: const Text('Place order (broadcast bids)')),
              ],
            ),
    );
  }
}
