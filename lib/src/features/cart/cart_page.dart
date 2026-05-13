import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_error.dart';
import '../../data/supabase_providers.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});
  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  final notes = TextEditingController();
  final qty = TextEditingController(text: '1');
  final List<String> photoPaths = [];
  bool placing = false;

  Future<void> pickPhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.camera);
    if (file != null) setState(() => photoPaths.add(file.path));
  }

  Future<void> placeOrder() async {
    final user = ref.read(authUserProvider).value;
    if (user == null || placing) return;
    setState(() => placing = true);
    try {
      final profile = await ref.read(supabaseProvider).from('profiles').select('phone_verified').eq('id', user.id).single();
      if (profile['phone_verified'] != true) {
        throw 'Phone verification is required before booking.';
      }
      final uploaded = <String>[];
      for (final p in photoPaths) {
        final path = '${user.id}/${DateTime.now().millisecondsSinceEpoch}_${p.split('/').last}';
        await Supabase.instance.client.storage.from('order-photos').upload(path, File(p));
        uploaded.add(Supabase.instance.client.storage.from('order-photos').getPublicUrl(path));
      }
      await ref.read(supabaseProvider).from('orders').insert({
        'user_id': user.id,
        'service_id': 'mixed-laundry',
        'service_name': 'Laundry Booking',
        'quantity': int.tryParse(qty.text) ?? 1,
        'notes': notes.text,
        'photos': uploaded,
        'currency': 'GHS',
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed. Waiting for bids.')));
    } catch (e) {
      if (mounted) showAppError(context, e);
    } finally {
      if (mounted) setState(() => placing = false);
    }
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
                Wrap(spacing: 8, children: photoPaths.map((p) => Chip(label: Text(p.split('/').last))).toList()),
                OutlinedButton.icon(onPressed: pickPhoto, icon: const Icon(Icons.camera_alt_outlined), label: const Text('Take photo of items')),
                const SizedBox(height: 8),
                FilledButton(onPressed: placing ? null : placeOrder, child: Text(placing ? 'Placing...' : 'Place order (broadcast bids)')),
              ],
            ),
    );
  }
}
