import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/supabase_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? Center(child: ElevatedButton(onPressed: () => context.push('/auth'), child: const Text('Sign in to continue')))
          : ListView(
              children: [
                ListTile(title: Text(user.email ?? ''), subtitle: const Text('Authenticated customer')),
                ListTile(title: const Text('Notifications'), onTap: () => context.push('/notifications')),
                ListTile(title: const Text('Messages'), onTap: () => context.push('/messages')),
                ListTile(
                  title: const Text('Sign out'),
                  onTap: () async {
                    await Supabase.instance.client.auth.signOut();
                  },
                )
              ],
            ),
    );
  }
}
