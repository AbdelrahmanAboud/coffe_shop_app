import 'favorite_item.dart';

class FavoritesList {
  static List<FavoriteItem> favoriteItems = [];

  static bool isFavorite(String coffeeName, String subname) {
    return favoriteItems.any((item) =>
        item.coffeeName == coffeeName && item.subname == subname);
  }

  static void toggleFavorite(FavoriteItem item) {
    final existingIndex = favoriteItems.indexWhere((f) =>
        f.coffeeName == item.coffeeName && f.subname == item.subname);

    if (existingIndex != -1) {
      favoriteItems.removeAt(existingIndex); // remove
    } else {
      favoriteItems.add(item); // add
    }
  }
}
