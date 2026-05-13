import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/supabase_providers.dart';

class NotificationPage extends ConsumerStatefulWidget { const NotificationPage({super.key}); @override ConsumerState<NotificationPage> createState() => _NotificationPageState(); }
class _NotificationPageState extends ConsumerState<NotificationPage> {
  bool push = true, sound = true, vibrate = true, ringtoneBids = true;
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authUserProvider).value;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in first')));
    final stream = ref.read(repoProvider).notificationsStream(user.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(children: [
        SwitchListTile(value: push, onChanged: (v) => setState(() => push = v), title: const Text('Push')),
        SwitchListTile(value: sound, onChanged: (v) => setState(() => sound = v), title: const Text('Sound')),
        SwitchListTile(value: vibrate, onChanged: (v) => setState(() => vibrate = v), title: const Text('Vibrate')),
        SwitchListTile(value: ringtoneBids, onChanged: (v) => setState(() => ringtoneBids = v), title: const Text('Bid Chime')),
        FilledButton(onPressed: () => ref.read(repoProvider).notificationPrefs({'user_id': user.id, 'push': push, 'sound': sound, 'vibrate': vibrate, 'ringtone_bids': ringtoneBids}), child: const Text('Save Preferences')),
        const Divider(),
        SizedBox(height: 400, child: StreamBuilder<List<Map<String, dynamic>>>(stream: stream, builder: (_, s) {
          final rows = s.data ?? [];
          return ListView(children: rows.map((n) => ListTile(title: Text('${n['title'] ?? ''}'), subtitle: Text('${n['body'] ?? ''}'))).toList());
        }))
      ]),
    );
  }
}
