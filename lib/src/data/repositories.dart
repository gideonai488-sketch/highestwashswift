import 'package:supabase_flutter/supabase_flutter.dart';

class HwRepo {
  HwRepo(this.client);
  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> services() async =>
      (await client.from('services').select().eq('active', true).order('sort_order') as List).cast<Map<String, dynamic>>();

  Future<List<Map<String, dynamic>>> categories() async {
    final list = await services();
    final m = <String, Map<String, dynamic>>{};
    for (final s in list) {
      m[s['category']?.toString() ?? 'Other'] = s;
    }
    return m.entries.map((e) => {'name': e.key, 'emoji': e.value['emoji']}).toList();
  }

  Future<List<Map<String, dynamic>>> trending() async {
    final res = await client.functions.invoke('trending-services');
    return (res.data as List?)?.cast<Map<String, dynamic>>() ?? [];
  }

  Future<List<Map<String, dynamic>>> myOrders(String userId) async =>
      (await client.from('orders').select().eq('user_id', userId).order('created_at', ascending: false) as List).cast<Map<String, dynamic>>();

  Future<List<Map<String, dynamic>>> bids(String orderId) async =>
      (await client.from('bids').select().eq('order_id', orderId).order('created_at', ascending: false) as List).cast<Map<String, dynamic>>();

  Stream<List<Map<String, dynamic>>> bidsStream(String orderId) => client
      .from('bids')
      .stream(primaryKey: ['id'])
      .eq('order_id', orderId)
      .order('created_at')
      .map((e) => e.cast<Map<String, dynamic>>());

  Stream<List<Map<String, dynamic>>> notificationsStream(String userId) => client
      .from('notifications')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at')
      .map((e) => e.cast<Map<String, dynamic>>());

  Future<List<Map<String, dynamic>>> chats(String userId) async =>
      (await client.from('chats').select().eq('customer_id', userId).order('created_at', ascending: false) as List).cast<Map<String, dynamic>>();

  Stream<List<Map<String, dynamic>>> messages(String chatId) => client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('chat_id', chatId)
      .order('created_at')
      .map((e) => e.cast<Map<String, dynamic>>());

  Future<void> sendMessage({required String chatId, required String senderId, required String content}) async {
    await client.from('messages').insert({'chat_id': chatId, 'sender_id': senderId, 'content': content});
  }

  Future<void> acceptBid(String orderId, String bidId) async =>
      client.functions.invoke('accept-bid', body: {'orderId': orderId, 'bidId': bidId});

  Future<void> notificationPrefs(Map<String, dynamic> body) async {
    await client.from('notification_prefs').upsert(body);
  }
}
