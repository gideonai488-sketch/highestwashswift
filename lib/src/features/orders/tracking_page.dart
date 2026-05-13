import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TrackingPage extends StatelessWidget {
  final String orderId;
  const TrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final stream = Supabase.instance.client.from('order_tracking').stream(primaryKey: ['id']).eq('order_id', orderId).order('created_at');
    return Scaffold(
      appBar: AppBar(title: const Text('Track Order')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (_, s) {
          final rows = s.data ?? [];
          return ListView(children: rows.map((r) => ListTile(
            title: Text('${r['stage'] ?? 'update'} • ${r['created_at'] ?? ''}'),
            subtitle: Text('Lat: ${r['lat'] ?? '-'} Lng: ${r['lng'] ?? '-'}\n${r['note'] ?? ''}'),
          )).toList());
        },
      ),
    );
  }
}
