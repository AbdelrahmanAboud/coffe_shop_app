import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String coffeeName;
  final String subname;
  final double price;
  final String imagePath;
  int quantity;

  CartItem({
    required this.id,
    required this.coffeeName,
    required this.subname,
    required this.price,
    required this.imagePath,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'coffeeName': coffeeName,
      'subname': subname,
      'price': price,
      'imagePath': imagePath,
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(String id, Map<String, dynamic> map) {
    return CartItem(
      id: id,
      coffeeName: map['coffeeName'] ?? '',
      subname: map['subname'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imagePath: map['imagePath'] ?? '',
      quantity: map['quantity'] ?? 1,
    );
  }
}

class CartProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<CartItem> _items = [];
  bool _isLoading = false;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;

  CartProvider() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        fetchCart();
      } else {
        _items = [];
        notifyListeners();
      }
    });
  }

  Future<void> fetchCart() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .get();

      _items = snapshot.docs.map((doc) => CartItem.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      debugPrint("Error fetching cart: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addToCart(CartItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Check if exists
    final index = _items.indexWhere((i) => i.coffeeName == item.coffeeName && i.subname == item.subname);
    if (index >= 0) {
      // increase quantity
      _items[index].quantity += item.quantity;
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(_items[index].id)
          .update({'quantity': _items[index].quantity});
    } else {
      // add new
      final docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .add(item.toMap());
      _items.add(CartItem(
        id: docRef.id,
        coffeeName: item.coffeeName,
        subname: item.subname,
        price: item.price,
        imagePath: item.imagePath,
        quantity: item.quantity,
      ));
    }
    notifyListeners();
  }

  Future<void> removeFromCart(String id) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).collection('cart').doc(id).delete();
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> clearCart() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final batch = _firestore.batch();
    for (var item in _items) {
      batch.delete(_firestore.collection('users').doc(user.uid).collection('cart').doc(item.id));
    }
    await batch.commit();
    _items.clear();
    notifyListeners();
  }

  double get totalPrice {
    return _items.fold(0, (total, item) => total + (item.price * item.quantity));
  }
}

