import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../page/user/favorite_item.dart';

class FavoritesProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<FavoriteItem> _items = [];
  bool _isLoading = false;

  List<FavoriteItem> get items => _items;
  bool get isLoading => _isLoading;

  FavoritesProvider() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        fetchFavorites();
      } else {
        _items = [];
        notifyListeners();
      }
    });
  }

  Future<void> fetchFavorites() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      _items = snapshot.docs.map((doc) {
        final data = doc.data();
        return FavoriteItem(
          coffeeName: data['coffeeName'] ?? '',
          subname: data['subname'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          image: data['image'] ?? '',
        );
      }).toList();
    } catch (e) {
      debugPrint("Error fetching favorites: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isFavorite(String coffeeName, String subname) {
    return _items.any((item) => item.coffeeName == coffeeName && item.subname == subname);
  }

  Future<void> toggleFavorite(FavoriteItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final existingIndex = _items.indexWhere((f) =>
        f.coffeeName == item.coffeeName && f.subname == item.subname);

    if (existingIndex != -1) {
      // Remove
      _items.removeAt(existingIndex);
      notifyListeners();
      
      final query = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .where('coffeeName', isEqualTo: item.coffeeName)
          .where('subname', isEqualTo: item.subname)
          .get();
      
      for (var doc in query.docs) {
        await doc.reference.delete();
      }
    } else {
      // Add
      _items.add(item);
      notifyListeners();

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .add({
        'coffeeName': item.coffeeName,
        'subname': item.subname,
        'price': item.price,
        'image': item.image,
      });
    }
  }
}

