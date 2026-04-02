import 'package:flutter/material.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upgrade to Pro')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Unlock Daystack Pro', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _featureLine('Unlimited recovery days'),
            _featureLine('Full sound library (10 premium sounds)'),
            _featureLine('Advanced stats & best day insights'),
            _featureLine('Cloud backup & sync'),
            _featureLine('Ad-free experience'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: () {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchasing mocked.')));
                },
                style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary),
                child: const Text('Start 7-day free trial\nthen \$2.99/month', textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restoring mocked.')));
                },
                child: const Text('Restore Purchases'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _featureLine(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
