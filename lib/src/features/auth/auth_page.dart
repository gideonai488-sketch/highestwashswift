import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_error.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();
  final code = TextEditingController();
  final name = TextEditingController();
  final city = TextEditingController();
  final area = TextEditingController();
  String country = 'Ghana';
  String countryCode = '+233';
  bool signup = false;
  bool verified = false;

  Future<void> submit() async {
    try {
      final auth = Supabase.instance.client.auth;
      if (signup) {
        final res = await auth.signUp(email: email.text, password: password.text);
        if (res.session == null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Check your email to confirm account.')));
        }
      } else {
        await auth.signInWithPassword(email: email.text, password: password.text);
        final uid = Supabase.instance.client.auth.currentUser?.id;
        if (uid != null) {
          await Supabase.instance.client.from('user_roles').upsert({'user_id': uid, 'role': 'customer'});
        }
      }
    } catch (e) {
      if (mounted) showAppError(context, e);
    }
  }

  Future<void> verifyPhone() async {
    await Supabase.instance.client.functions.invoke('verify-otp', body: {'phone': '$countryCode${phone.text}', 'code': code.text});
    await Supabase.instance.client.from('profiles').upsert({
      'id': Supabase.instance.client.auth.currentUser!.id,
      'name': name.text,
      'country': country,
      'country_code': countryCode,
      'city': city.text,
      'area': area.text,
      'phone': '$countryCode${phone.text}',
      'phone_verified': true,
    });
    setState(() => verified = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Authentication')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
          TextField(controller: password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
          SwitchListTile(value: signup, onChanged: (v) => setState(() => signup = v), title: const Text('Create account')),
          FilledButton(onPressed: submit, child: Text(signup ? 'Sign up' : 'Sign in')),
          const Divider(),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name')),
          DropdownButtonFormField<String>(value: country, items: const [DropdownMenuItem(value: 'Ghana', child: Text('Ghana (+233)')), DropdownMenuItem(value: 'Nigeria', child: Text('Nigeria (+234)'))], onChanged: (v) {setState(() {country = v!; countryCode = v == 'Nigeria' ? '+234' : '+233';});}),
          TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone number')),
          Row(children: [Expanded(child: TextField(controller: city, decoration: const InputDecoration(labelText: 'City'))), const SizedBox(width: 12), Expanded(child: TextField(controller: area, decoration: const InputDecoration(labelText: 'Area')))]),
          OutlinedButton(onPressed: () => Supabase.instance.client.functions.invoke('send-otp', body: {'phone': '$countryCode${phone.text}'}), child: const Text('Send OTP')),
          TextField(controller: code, decoration: const InputDecoration(labelText: 'OTP code')),
          FilledButton(onPressed: verifyPhone, child: const Text('Verify & Complete Profile')),
          if (verified) const ListTile(leading: Icon(Icons.verified, color: Colors.green), title: Text('Phone verified. Booking enabled.'))
        ]),
      );
}
