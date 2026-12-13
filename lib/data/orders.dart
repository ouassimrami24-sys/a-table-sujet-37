import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/order.dart';

Future<bool> canAccessKitchen(User user) async {
  final staff = await FirebaseFirestore.instance
      .collection('kitchenStaff')
      .doc(user.uid)
      .get(const GetOptions(source: Source.server));
  return staff.exists;
}

class FirestoreOrders implements OrderRepository {
  FirestoreOrders(this.user);
  final User user;
  CollectionReference<Map<String, dynamic>> get _orders =>
      FirebaseFirestore.instance.collection('orders');

  @override
  bool get isDemo => false;

  @override
  Stream<List<TableOrder>> watchOrders({required bool kitchen}) {
    final query = kitchen
        ? _orders
        : _orders.where('customerId', isEqualTo: user.uid);
    return query.snapshots().map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        final data = doc.data();
        return TableOrder(
          id: doc.id,
          table: data['table'] as int,
          items: Map<String, int>.from(data['items'] as Map),
          status: OrderStatus.values.byName(data['status'] as String),
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      return orders..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  @override
  Future<void> place(int table, Map<String, int> items) async {
    await _orders.add({
      'table': table,
      'items': items,
      'customerId': user.uid,
      'status': OrderStatus.received.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> advance(TableOrder order) async {
    final next = order.status.next;
    if (next == null) return;
    final ref = _orders.doc(order.id);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final current = await transaction.get(ref);
      if (current.data()?['status'] != order.status.name) {
        throw StateError('Le statut a déjà changé.');
      }
      transaction.update(ref, {'status': next.name});
    });
  }
}

class DemoOrders implements OrderRepository {
  final _orders = <TableOrder>[];
  final _updates = StreamController<List<TableOrder>>.broadcast();

  @override
  bool get isDemo => true;

  @override
  Stream<List<TableOrder>> watchOrders({required bool kitchen}) {
    return Stream.multi((controller) {
      final subscription = _updates.stream.listen(controller.add);
      controller.onCancel = subscription.cancel;
      controller.add(List.of(_orders));
    });
  }

  @override
  Future<void> place(int table, Map<String, int> items) async {
    _orders.insert(
      0,
      TableOrder(
        id: '${_orders.length + 1}',
        table: table,
        items: items,
        status: OrderStatus.received,
        createdAt: DateTime.now(),
      ),
    );
    _updates.add(List.of(_orders));
  }

  @override
  Future<void> advance(TableOrder order) async {
    final index = _orders.indexWhere((item) => item.id == order.id);
    final next = order.status.next;
    if (index < 0 || _orders[index].status != order.status || next == null) {
      throw StateError('Le statut a déjà changé.');
    }
    _orders[index] = TableOrder(
      id: order.id,
      table: order.table,
      items: order.items,
      status: next,
      createdAt: order.createdAt,
    );
    _updates.add(List.of(_orders));
  }
}
