import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/supabase_providers.dart';

class ServiceDetailPage extends ConsumerWidget {
  final String serviceId;
  const ServiceDetailPage({super.key, required this.serviceId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Service Details')),
      body: services.when(
        data: (rows) {
          final s = rows.firstWhere((e) => e['id'] == serviceId);
          final details = (s['details'] as List?)?.cast<String>() ?? [];
          return ListView(padding: const EdgeInsets.all(16), children: [Text(s['name']), Text(s['description'] ?? ''), ...details.map((d) => ListTile(leading: const Icon(Icons.check), title: Text(d))), ElevatedButton(onPressed: () => context.push('/cart'), child: const Text('Add to cart'))]);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e'),
      ),
    );
  }
}
