// Keep the Flutter Material imports used in the course examples.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/order.dart';
import 'cart.dart';
import 'orders_page.dart';
import 'scan_page.dart';

class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.repository,
    this.kitchenOnly = false,
    this.signOut,
  });

  final OrderRepository repository;
  final bool kitchenOnly;
  final Future<void> Function()? signOut;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  MenuCategory _category = MenuCategory.tajines;
  Cart get _cart => context.read<Cart>();
  int? _table;
  int _tab = 0;
  bool _sending = false;

  Future<void> _scan() async {
    final table = await Navigator.of(context)
        .push<int>(MaterialPageRoute(builder: (_) => const ScanPage()));
    if (mounted && table != null) _selectTable(table);
  }

  Future<void> _selectTable(int table) async {
    if (table == _table || _sending) return;
    if (_table != null && _cart.items.isNotEmpty) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Changer de table ?'),
          content: const Text('Le panier actuel sera vidé.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Changer'),
            ),
          ],
        ),
      );
      if (!mounted || confirm != true) return;
      _cart.clear();
    }
    setState(() => _table = table);
  }

  Future<void> _place() async {
    final table = _table;
    if (_sending || table == null || _cart.items.isEmpty) return;
    setState(() => _sending = true);
    try {
      await widget.repository.place(table, _cart.items);
      if (!mounted) return;
      setState(() {
        _cart.clear();
        _tab = 1;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Commande envoyée en cuisine.')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commande non envoyée. Réessayez.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _review() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Panier · Table $_table',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              for (final dish in menu)
                if (_cart.items[dish.id] case final quantity?)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('$quantity × ${dish.name}'),
                    trailing: Text('${quantity * dish.price} DH'),
                  ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _place();
                },
                child: Text('Envoyer · ${orderTotal(_cart.items)} DH'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCodes() {
    Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const TableCodes()));
  }

  void _showDishDetails(Dish dish) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dish.name),
        content: Text('${dish.details}\n\n${dish.price} DH'),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _menu() {
    final colors = Theme.of(context).colorScheme;
    final items = _cart.items;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _table == null ? 'À quelle table êtes-vous ?' : 'Table $_table',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (_table == null)
                const Text('Scannez le QR posé sur votre table.'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _sending ? null : _scan,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: Text(
                      _table == null ? 'Scanner le QR' : 'Changer de table',
                    ),
                  ),
                  if (widget.repository.isDemo && _table == null)
                    TextButton(
                      onPressed: () => _selectTable(3),
                      child: const Text('Essayer la table 3'),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('La carte', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final category in MenuCategory.values)
              ChoiceChip(
                label: Text(category.label),
                selected: category == _category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        for (final dish in menu.where(
          (dish) => dish.category == _category,
        )) ...[
          const Divider(height: 24),
          Text(dish.name, style: Theme.of(context).textTheme.titleMedium),
          Text(dish.description),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${dish.price} DH',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _showDishDetails(dish),
                child: const Text('Détails'),
              ),
              IconButton(
                tooltip: 'Retirer ${dish.name}',
                onPressed: (items[dish.id] ?? 0) == 0 || _sending
                    ? null
                    : () => _cart.setQuantity(dish.id, items[dish.id]! - 1),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('${items[dish.id] ?? 0}'),
              IconButton(
                tooltip: 'Ajouter ${dish.name}',
                onPressed:
                    _table == null || _sending || (items[dish.id] ?? 0) >= 20
                    ? null
                    : () =>
                          _cart.setQuantity(dish.id, (items[dish.id] ?? 0) + 1),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final kitchen = widget.kitchenOnly || _tab == 2;
    return Scaffold(
      appBar: AppBar(
        title: Text(kitchen ? 'Cuisine' : 'À table'),
        backgroundColor: Colors.transparent,
        actions: [
          if (widget.repository.isDemo)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Chip(label: Text('Démo')),
            ),
          if (kitchen || widget.repository.isDemo)
            IconButton(
              onPressed: _showCodes,
              icon: const Icon(Icons.qr_code),
              tooltip: 'QR des tables',
            ),
          if (widget.signOut != null)
            IconButton(
              onPressed: _sending ? null : widget.signOut,
              icon: const Icon(Icons.logout),
              tooltip: 'Se déconnecter',
            ),
        ],
      ),
      body: SafeArea(
        child: kitchen || _tab == 1
            ? OrdersPage(
                key: ValueKey(kitchen),
                repository: widget.repository,
                kitchen: kitchen,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _menu()),
                  if (_sending) const LinearProgressIndicator(),
                  if (_cart.items.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: FilledButton(
                        onPressed: _sending ? null : _review,
                        child: Text(
                          'Voir le panier (${cart.count}) · ${orderTotal(_cart.items)} DH',
                        ),
                      ),
                    ),
                ],
              ),
      ),
      bottomNavigationBar: widget.kitchenOnly
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (index) => setState(() => _tab = index),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.restaurant_menu),
                  label: 'Carte',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Mes commandes',
                ),
                if (widget.repository.isDemo)
                  const NavigationDestination(
                    icon: Icon(Icons.soup_kitchen_outlined),
                    label: 'Cuisine',
                  ),
              ],
            ),
    );
  }
}
