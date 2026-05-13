import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'repositories.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);
final repoProvider = Provider<HwRepo>((ref) => HwRepo(ref.read(supabaseProvider)));
final authUserProvider = StreamProvider<User?>((ref) => ref.read(supabaseProvider).auth.onAuthStateChange.map((e) => e.session?.user));

final servicesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.read(repoProvider).services());
final trendingProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.read(repoProvider).trending());
final categoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.read(repoProvider).categories());

final myOrdersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final user = ref.watch(authUserProvider).value;
  if (user == null) return [];
  return ref.read(repoProvider).myOrders(user.id);
});

final chatsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final user = ref.watch(authUserProvider).value;
  if (user == null) return [];
  return ref.read(repoProvider).chats(user.id);
});
