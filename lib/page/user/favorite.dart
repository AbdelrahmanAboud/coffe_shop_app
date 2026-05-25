import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffe_shop_app/provider/favorites_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final favorites = favoritesProvider.items;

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
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.image.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: item.image,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const SizedBox(width: 50, height: 50, child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) => const Icon(Icons.image, size: 50),
                            )
                          : Image.asset(
                              item.image,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 50),
                            ),
                    ),
                    title: Text(
                      item.coffeeName,
                      style: const TextStyle(color: Color(0xFFC67C4E), fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      item.subname,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        favoritesProvider.toggleFavorite(item);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
