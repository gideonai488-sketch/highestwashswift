import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/supabase_providers.dart';

class BidsPage extends ConsumerWidget {
  final String orderId;
  const BidsPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.read(repoProvider).bidsStream(orderId);
    return Scaffold(
      appBar: AppBar(title: const Text('Live Merchant Bids')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, s) {
          final rows = s.data ?? [];
          if (rows.isEmpty) return const Center(child: Text('Waiting for bids...'));
          return ListView(
            children: rows.map((b) => Card(child: ListTile(
              title: Text('${b['merchant_name'] ?? 'Merchant'} • ★${b['merchant_rating'] ?? '-'}'),
              subtitle: Text('ETA ${b['eta_minutes']} min\n${b['message'] ?? ''}'),
              trailing: FilledButton(
                onPressed: () => ref.read(repoProvider).acceptBid(orderId, '${b['id']}'),
                child: Text('${b['amount']} ${b['currency']}'),
              ),
            ))).toList(),
          );
        },
      ),
    );
  }
}
