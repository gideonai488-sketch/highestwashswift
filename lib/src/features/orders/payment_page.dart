import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentPage extends StatefulWidget {
  final String orderId;
  const PaymentPage({super.key, required this.orderId});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? reference;
  String? status;

  Future<void> startPayment() async {
    final res = await Supabase.instance.client.functions.invoke('paystack-init', body: {'orderId': widget.orderId});
    final url = (res.data as Map)['authorization_url'] as String?;
    reference = (res.data as Map)['reference']?.toString();
    if (url != null) await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    setState(() => status = 'Payment window opened');
  }

  Future<void> verifyPayment() async {
    if (reference == null) return;
    final res = await Supabase.instance.client.functions.invoke('paystack-verify', body: {'reference': reference});
    setState(() => status = 'Verify: ${res.data}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paystack Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Public key configured in app for client checkout metadata:'),
          const SelectableText('pk_live_671fccd651daf066804466572cfd0b7c47df2471'),
          const SizedBox(height: 16),
          FilledButton(onPressed: startPayment, child: const Text('Start Paystack Checkout')),
          OutlinedButton(onPressed: verifyPayment, child: const Text('I have returned, verify payment')),
          if (status != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(status!)),
        ]),
      ),
    );
  }
}
