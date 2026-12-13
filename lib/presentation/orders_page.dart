// Keep the Material import used in the course examples.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../domain/order.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({
    super.key,
    required this.repository,
    required this.kitchen,
  });

  final OrderRepository repository;
  final bool kitchen;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late final _orders = widget.repository.watchOrders(kitchen: widget.kitchen);
  final _updating = <String>{};

  Future<void> _advance(TableOrder order) async {
    setState(() => _updating.add(order.id));
    try {
      await widget.repository.advance(order);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Mise à jour impossible. Vérifiez le statut et le réseau.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _updating.remove(order.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TableOrder>>(
      stream: _orders,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Commandes indisponibles. Vérifiez vos accès et le réseau.',
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = snapshot.data!;
        if (orders.isEmpty) {
          return const Center(child: Text('Aucune commande pour le moment.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            final time = MaterialLocalizations.of(context).formatTimeOfDay(
              TimeOfDay.fromDateTime(order.createdAt),
              alwaysUse24HourFormat: true,
            );
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Table ${order.table} · $time',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Chip(label: Text(order.status.label)),
                      ],
                    ),
                    for (final dish in menu)
                      if (order.items[dish.id] case final quantity?)
                        Text('$quantity × ${dish.name}'),
                    const SizedBox(height: 8),
                    Text('Total · ${orderTotal(order.items)} DH'),
                    if (order.status.next case final next?
                        when widget.kitchen) ...[
                      const SizedBox(height: 8),
                      FilledButton.tonal(
                        onPressed: _updating.contains(order.id)
                            ? null
                            : () => _advance(order),
                        child: Text('Marquer : ${next.label.toLowerCase()}'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
