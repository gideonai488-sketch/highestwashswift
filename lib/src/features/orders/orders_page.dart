import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/supabase_providers.dart';
import 'bids_page.dart';
import 'order_detail_page.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider).value;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in to view orders')));
    final orders = ref.watch(myOrdersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: orders.when(
        data: (rows) => ListView.builder(
          itemCount: rows.length,
          itemBuilder: (_, i) {
            final o = rows[i];
            final id = '${o['id']}';
            final status = '${o['status'] ?? 'pending'}';
            final cancelled = status == 'cancelled';
            return Card(
              child: ListTile(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailPage(order: o))),
                title: Text(o['service_name'] ?? 'Order'),
                subtitle: Text('Status: $status\nAmount: ${o['total_amount'] ?? '-'} ${o['currency'] ?? ''}'),
                trailing: Wrap(spacing: 4, children: [
                  if (!cancelled) FilledButton(onPressed: () => context.push('/track/$id'), child: const Text('Track')),
                  if (!cancelled) OutlinedButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BidsPage(orderId: id))), child: const Text('Bids')),
                  if (!cancelled && o['paid'] != true) OutlinedButton(onPressed: () => context.push('/payment/$id'), child: const Text('Pay')),
                ]),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e'),
      ),
    );
  }
}
