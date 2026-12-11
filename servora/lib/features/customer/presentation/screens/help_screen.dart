import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Help & support: FAQs, contact options, legal pages.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    ('How do bookings work?',
        'Pick a service, choose address, date and slot, then confirm. '
            'Our admin team assigns a verified provider and you get notified '
            'at every step.'),
    ('How do I pay?',
        'You can pay online via UPI, cards or net banking (Razorpay), or '
            'choose cash payment to the provider after the service.'),
    ('Can I cancel a booking?',
        'Yes — cancel anytime before the provider is on the way. '
            'Refunds for online payments are processed per policy.'),
    ('How do I track my booking?',
        'Open My Bookings to see live status: requested, admin review, '
            'provider assigned, on the way, in progress and completed.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Frequently asked questions',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final (q, a) in _faqs)
            Card(
              child: ExpansionTile(
                title: Text(q,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                childrenPadding:
                    const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [Align(alignment: Alignment.centerLeft, child: Text(a))],
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.mail_outline_rounded),
                  title: const Text('Email support'),
                  subtitle: const Text('support@servora.app'),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => launchUrl(Uri.parse('mailto:support@servora.app')),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.chat_bubble_outline_rounded),
                  title: const Text('WhatsApp support'),
                  subtitle: const Text('+91 90000 00000'),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => launchUrl(
                      Uri.parse('https://wa.me/919000000000')),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy policy'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _page(context, 'Privacy policy',
                      'We collect only the data needed to provide services: '
                          'your name, phone, location and booking details. '
                          'Data is never sold to third parties.'),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms & conditions'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _page(context, 'Terms & conditions',
                      'By using Servora you agree to our service terms, '
                          'cancellation and refund policy.'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _page(BuildContext context, String title, String body) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Text(body, style: const TextStyle(height: 1.6)),
        ),
      ),
    ));
  }
}
