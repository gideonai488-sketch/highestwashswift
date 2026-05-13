import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final slides = const [
      'Book laundry in minutes',
      'Receive up to 4 merchant bids',
      'Track rider in real-time',
      'Chat until delivered',
    ];
    return Scaffold(
      body: PageView.builder(
        itemCount: slides.length,
        itemBuilder: (_, i) => Center(child: Text(slides[i], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => context.go('/home'), label: const Text('Enter App')),
    );
  }
}
