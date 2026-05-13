import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});
  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final email = TextEditingController();
  final newPassword = TextEditingController();
  String info = '';

  Future<void> sendLink() async {
    await Supabase.instance.client.auth.resetPasswordForEmail(email.text, redirectTo: 'highestwash://reset-password');
    setState(() => info = 'Reset email sent');
  }

  Future<void> updatePassword() async {
    await Supabase.instance.client.auth.updateUser(UserAttributes(password: newPassword.text));
    setState(() => info = 'Password updated');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reset Password')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
      FilledButton(onPressed: sendLink, child: const Text('Send reset link')),
      TextField(controller: newPassword, decoration: const InputDecoration(labelText: 'New password'), obscureText: true),
      OutlinedButton(onPressed: updatePassword, child: const Text('Update password')),
      Text(info),
    ]),
  );
}
