import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chat_thread_page.dart';
import '../../data/supabase_providers.dart';

class MessagesPage extends ConsumerWidget {
  const MessagesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(chatsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: chats.when(
        data: (rows) => ListView(children: rows.map((c) => ListTile(
          title: Text('Order ${c['order_id']}'),
          subtitle: Text('Merchant: ${c['merchant_id'] ?? '-'} Rider: ${c['rider_id'] ?? '-'}'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatThreadPage(chatId: '${c['id']}'))),
        )).toList()),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e'),
      ),
    );
  }
}
