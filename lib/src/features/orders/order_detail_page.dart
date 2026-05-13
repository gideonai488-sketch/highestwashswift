import 'package:flutter/material.dart';

class OrderDetailPage extends StatelessWidget {
  final Map<String, dynamic> order;
  const OrderDetailPage({super.key, required this.order});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order ${order['id']}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ListTile(title: const Text('Status'), subtitle: Text('${order['status'] ?? 'pending'}')),
        ListTile(title: const Text('Service'), subtitle: Text('${order['service_name'] ?? ''}')),
        ListTile(title: const Text('Payment'), subtitle: Text('${order['total_amount'] ?? '-'} ${order['currency'] ?? ''}')),
        const ListTile(title: Text('Tracking and timeline integrate with order_tracking + hw_order_status_events')),
      ]),
    );
  }
}
