enum OrderStatus {
  received('Reçue'),
  preparing('En préparation'),
  ready('Prête'),
  served('Servie');

  const OrderStatus(this.label);
  final String label;

  OrderStatus? get next => index + 1 < values.length ? values[index + 1] : null;
}

enum MenuCategory {
  tajines('Tajines'),
  sandwiches('Sandwichs'),
  salads('Salades'),
  specialties('Spécialités'),
  drinks('Boissons');

  const MenuCategory(this.label);
  final String label;
}

typedef Dish = ({
  MenuCategory category,
  String id,
  String name,
  String description,
  String details,
  int price,
});

const menu = <Dish>[
  (
    category: MenuCategory.tajines,
    id: 'tajine',
    name: 'Tajine de poulet',
    description: 'Citron confit, olives et pain maison',
    details: 'Poulet mijoté en tajine avec des olives et du citron confit. Le citron donne une note acidulée à la sauce, servie avec du pain maison.',
    price: 55,
  ),
  (
    category: MenuCategory.sandwiches,
    id: 'kefta',
    name: 'Sandwich kefta',
    description: 'Kefta grillée, tomates et oignons',
    details: 'Kefta grillée servie dans un pain garni de tomates et d’oignons. La viande est assaisonnée avec des herbes et des épices.',
    price: 35,
  ),
  (
    category: MenuCategory.salads,
    id: 'salade',
    name: 'Salade marocaine',
    description: 'Tomates, concombre et persil',
    details: 'Tomates et concombre coupés en dés, mélangés avec du persil frais. Une salade servie froide en entrée ou en accompagnement.',
    price: 20,
  ),
  (
    category: MenuCategory.drinks,
    id: 'the',
    name: 'Thé à la menthe',
    description: 'Thé vert à la menthe fraîche',
    details: 'Thé vert infusé avec des feuilles de menthe fraîche. Servi chaud dans un verre à thé.',
    price: 12,
  ),
  (
    category: MenuCategory.tajines,
    id: 'tajine_boeuf',
    name: 'Tajine de bœuf',
    description: 'Pruneaux, amandes et sésame',
    details: 'Bœuf mijoté avec des pruneaux fondants et de la cannelle, garni d’amandes et de sésame.',
    price: 68,
  ),
  (
    category: MenuCategory.tajines,
    id: 'tajine_legumes',
    name: 'Tajine de légumes',
    description: 'Pommes de terre, carottes et courgettes',
    details: 'Légumes mijotés avec des tomates, de la coriandre et des épices douces. Servi avec du pain.',
    price: 45,
  ),
  (
    category: MenuCategory.sandwiches,
    id: 'sandwich_poulet',
    name: 'Sandwich poulet',
    description: 'Poulet grillé, crudités et sauce au yaourt',
    details: 'Poulet mariné au citron et grillé, servi dans un pain avec des crudités et une sauce au yaourt.',
    price: 34,
  ),
  (
    category: MenuCategory.sandwiches,
    id: 'sandwich_legumes',
    name: 'Sandwich légumes grillés',
    description: 'Aubergine, poivron et houmous',
    details: 'Aubergine et poivron grillés dans un pain garni de houmous et de salade fraîche.',
    price: 29,
  ),
  (
    category: MenuCategory.salads,
    id: 'salade_poulet',
    name: 'Salade au poulet',
    description: 'Poulet grillé, laitue et tomates',
    details: 'Poulet grillé sur un lit de laitue, avec des tomates et une vinaigrette au citron.',
    price: 39,
  ),
  (
    category: MenuCategory.salads,
    id: 'salade_boeuf',
    name: 'Salade au bœuf',
    description: 'Bœuf grillé, roquette et oignons',
    details: 'Lamelles de bœuf grillé sur de la roquette, avec des oignons rouges et une vinaigrette maison.',
    price: 45,
  ),
  (
    category: MenuCategory.specialties,
    id: 'harira',
    name: 'Harira',
    description: 'Soupe de tomates, lentilles et pois chiches',
    details: 'Soupe marocaine aux tomates, lentilles et pois chiches, parfumée à la coriandre. Servie chaude.',
    price: 24,
  ),
  (
    category: MenuCategory.specialties,
    id: 'couscous',
    name: 'Couscous aux sept légumes',
    description: 'Semoule, pois chiches et légumes de saison',
    details: 'Semoule cuite à la vapeur, garnie de légumes mijotés et de pois chiches, avec son bouillon.',
    price: 52,
  ),
  (
    category: MenuCategory.specialties,
    id: 'pastilla',
    name: 'Pastilla au poulet',
    description: 'Feuilles croustillantes, poulet et amandes',
    details: 'Feuilles de brick dorées garnies de poulet et d’amandes, légèrement parfumées à la cannelle.',
    price: 59,
  ),
  (
    category: MenuCategory.drinks,
    id: 'jus_orange',
    name: 'Jus d’orange pressé',
    description: 'Oranges pressées à la commande',
    details: 'Jus d’orange fraîchement pressé, servi sans sucre ajouté.',
    price: 18,
  ),
  (
    category: MenuCategory.drinks,
    id: 'citronnade',
    name: 'Citronnade maison',
    description: 'Citron frais et menthe',
    details: 'Citron pressé, eau fraîche et menthe, avec une touche de sucre.',
    price: 19,
  ),
  (
    category: MenuCategory.drinks,
    id: 'cafe',
    name: 'Café noir',
    description: 'Expresso',
    details: 'Café court servi chaud, avec du sucre à part.',
    price: 12,
  ),
];

int orderTotal(Map<String, int> items) =>
    menu.fold(0, (total, dish) => total + dish.price * (items[dish.id] ?? 0));

int? parseTable(String raw) {
  final match = RegExp(r'^table37:([1-9]|1[0-2])$').firstMatch(raw.trim());
  return match == null ? null : int.parse(match.group(1)!);
}

class TableOrder {
  TableOrder({
    required this.id,
    required this.table,
    required Map<String, int> items,
    required this.status,
    required this.createdAt,
  }) : items = Map.unmodifiable(items);

  final String id;
  final int table;
  final Map<String, int> items;
  final OrderStatus status;
  final DateTime createdAt;
}

abstract interface class OrderRepository {
  bool get isDemo;
  Stream<List<TableOrder>> watchOrders({required bool kitchen});
  Future<void> place(int table, Map<String, int> items);
  Future<void> advance(TableOrder order);
}
