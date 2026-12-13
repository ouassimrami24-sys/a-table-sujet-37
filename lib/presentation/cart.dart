import 'package:flutter/foundation.dart';

class Cart extends ChangeNotifier {
  final _items = <String, int>{};

  Map<String, int> get items => Map.unmodifiable(_items);
  int get count => _items.values.fold(0, (sum, quantity) => sum + quantity);

  void setQuantity(String dish, int quantity) {
    if (quantity == 0) {
      _items.remove(dish);
    } else {
      _items[dish] = quantity;
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
