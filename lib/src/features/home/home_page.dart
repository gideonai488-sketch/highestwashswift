import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/supabase_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingProvider);
    final categories = ref.watch(categoriesProvider);
    final services = ref.watch(servicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Highest Wash')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(trendingProvider);
          ref.invalidate(categoriesProvider);
          ref.invalidate(servicesProvider);
        },
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Book laundry pickup in minutes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(decoration: InputDecoration(hintText: 'Search service', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
          const SizedBox(height: 16),
          const Text('Trending Service of the Day', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: trending.when(
              data: (items) => PageView(children: items.map((s) => Card(child: ListTile(title: Text(s['name'] ?? ''), subtitle: Text(s['description'] ?? ''), trailing: const Icon(Icons.arrow_forward), onTap: () => context.push('/service/${s['id']}')))).toList()),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('$e'),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Categories', style: TextStyle(fontWeight: FontWeight.w700)),
          categories.when(data: (cats) => Wrap(spacing: 8, children: cats.map((c) => Chip(label: Text('${c['emoji'] ?? '🧺'} ${c['name']}'))).toList()), loading: () => const SizedBox.shrink(), error: (_, __) => const SizedBox.shrink()),
          const SizedBox(height: 8),
          const Text('Quick services', style: TextStyle(fontWeight: FontWeight.w700)),
          services.when(data: (items) => Column(children: items.take(4).map((s) => ListTile(title: Text(s['name']), subtitle: Text('${s['turnaround']} • ${s['unit']}'), onTap: () => context.push('/service/${s['id']}'))).toList()), loading: () => const Center(child: CircularProgressIndicator()), error: (e, _) => Text('$e')),
        ]),
      ),
    );
  }
}
