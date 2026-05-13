import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/supabase_providers.dart';

class ServicesPage extends ConsumerWidget {
  const ServicesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('All Services')),
      body: services.when(
        data: (items) => GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .9),
          itemCount: items.length,
          itemBuilder: (_, i) => Card(
            child: InkWell(onTap: () => context.push('/service/${items[i]['id']}'), child: Padding(padding: const EdgeInsets.all(8), child: Column(children: [Text(items[i]['emoji'] ?? '🧺', style: const TextStyle(fontSize: 34)), Text(items[i]['name'] ?? ''), Text('${items[i]['base_price']} / ${items[i]['unit']}')]))),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e'),
      ),
    );
  }
}
