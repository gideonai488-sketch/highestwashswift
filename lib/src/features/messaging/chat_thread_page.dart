import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/supabase_providers.dart';

class ChatThreadPage extends ConsumerStatefulWidget {
  final String chatId;
  const ChatThreadPage({super.key, required this.chatId});
  @override
  ConsumerState<ChatThreadPage> createState() => _ChatThreadPageState();
}

class _ChatThreadPageState extends ConsumerState<ChatThreadPage> {
  final message = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authUserProvider).value;
    final stream = ref.read(repoProvider).messages(widget.chatId);
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(children: [
        Expanded(child: StreamBuilder<List<Map<String, dynamic>>>(stream: stream, builder: (_, s) {
          final rows = s.data ?? [];
          return ListView(children: rows.map((m) => ListTile(title: Text('${m['content'] ?? ''}'))).toList());
        })),
        Row(children: [Expanded(child: TextField(controller: message)), IconButton(onPressed: user == null ? null : () => ref.read(repoProvider).sendMessage(chatId: widget.chatId, senderId: user.id, content: message.text), icon: const Icon(Icons.send))])
      ]),
    );
  }
}
