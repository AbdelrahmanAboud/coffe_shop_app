import 'package:flutter/material.dart';

import 'package:coffe_shop_app/page/favorites_list.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesList.favoriteItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorites',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFC67C4E),
        iconTheme: const IconThemeData(color: Colors.white), 
      ),
      backgroundColor: Colors.white,
      body: favorites.isEmpty
          ? const Center(
              child: Text(
                'No items added to favorites',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final item = favorites[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: Colors.white,
                  elevation: 2,
                  child: ListTile(
                    leading: Image.asset(
                      item.image,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    title: Text(
                      item.coffeeName,
                      style: const TextStyle(color: Color(0xFFC67C4E), fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      item.subname,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: Text(
                      '${item.price.toStringAsFixed(2)} EGP',
                      style: const TextStyle(color: Color(0xFFC67C4E)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
