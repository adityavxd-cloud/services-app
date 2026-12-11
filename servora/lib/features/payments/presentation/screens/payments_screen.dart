import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/payment_providers.dart';

/// Payment history: all transactions with method, status, invoice link.
class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(paymentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment history')),
      body: payments.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(child: Text('Could not load payments')),
        data: (list) => list.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        size: 56,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text('No payments yet',
                        style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _PaymentTile(payment: list[i]),
              ),
      ),
    );
  }
}

class _PaymentTile extends ConsumerWidget {
  const _PaymentTile({required this.payment});
  final dynamic payment;

  Color _statusColor(String? s) => switch ((s ?? '').toLowerCase()) {
        'success' || 'paid' => Colors.green,
        'refunded' => Colors.blue,
        'failed' => Colors.red,
        _ => Colors.orange,
      };

  IconData _methodIcon(String? m) => switch ((m ?? '').toLowerCase()) {
        'upi' => Icons.qr_code_2_rounded,
        'card' => Icons.credit_card_rounded,
        'netbanking' => Icons.account_balance_rounded,
        'cash' => Icons.payments_outlined,
        _ => Icons.payment_rounded,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _statusColor(payment.status);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(_methodIcon(payment.method),
              color: Theme.of(context).colorScheme.primary, size: 20),
        ),
        title: Text(
          payment.amount != null
              ? '₹${payment.amount!.toStringAsFixed(0)}'
              : 'Payment',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            (payment.method ?? 'online').toUpperCase(),
            if (payment.transactionId != null)
              'TXN ${payment.transactionId}',
          ].join('  ·  '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(payment.status ?? 'pending',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ),
          ],
        ),
        onTap: () async {
          final url = await ref
              .read(paymentRepositoryProvider)
              .fetchInvoiceUrl(payment.bookingId);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(url != null
                  ? 'Invoice: $url'
                  : 'Invoice will be emailed to you')));
        },
      ),
    );
  }
}
