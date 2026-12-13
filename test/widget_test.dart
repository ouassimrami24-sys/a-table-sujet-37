// Keep the Flutter Material imports used in the course examples.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_37/domain/order.dart';
import 'package:table_37/main.dart';

void main() {
  test('accepte uniquement les QR des douze tables', () {
    expect(parseTable('table37:1'), 1);
    expect(parseTable(' table37:12 '), 12);
    for (final invalid in [
      'table37:0',
      'table37:13',
      'table37:03',
      'autre:3',
    ]) {
      expect(parseTable(invalid), isNull);
    }
  });

  test('calcule le prix selon les quantités', () {
    expect(orderTotal({'tajine': 2, 'the': 3}), 146);
  });

  testWidgets('affiche un message quand le client n’a aucune commande', (
    tester,
  ) async {
    await tester.pumpWidget(const TableApp());
    await tester.tap(
      find.widgetWithText(NavigationDestination, 'Mes commandes'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Aucune commande pour le moment.'), findsOneWidget);
  });

  testWidgets('affiche les détails du plat avant de choisir une table', (
    tester,
  ) async {
    await tester.pumpWidget(const TableApp());
    await tester.tap(find.text('Détails').first);
    await tester.pumpAndSettle();
    expect(find.textContaining(menu.first.details), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
    'transmet une commande et reflète les changements de la cuisine',
    (tester) async {
      await tester.pumpWidget(const TableApp());
      await tester.tap(find.text('Essayer la table 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ajouter Tajine de poulet'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Boissons'));
      await tester.pumpAndSettle();
      expect(find.text('Tajine de poulet'), findsNothing);
      final addTea = find.byTooltip('Ajouter Thé à la menthe');
      await tester.ensureVisible(addTea);
      await tester.pumpAndSettle();
      await tester.tap(addTea);
      await tester.pumpAndSettle();

      final cart = find.text('Voir le panier (2) · 67 DH');
      await tester.tap(cart);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Envoyer · 67 DH'));
      await tester.pumpAndSettle();
      expect(find.text('Reçue'), findsOneWidget);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Cuisine'));
      await tester.pumpAndSettle();
      for (final status in ['en préparation', 'prête', 'servie']) {
        await tester.tap(find.text('Marquer : $status'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Servie'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Mes commandes'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Servie'), findsOneWidget);
      expect(find.text('1 × Tajine de poulet'), findsOneWidget);
      expect(find.text('1 × Thé à la menthe'), findsOneWidget);
    },
  );
}
