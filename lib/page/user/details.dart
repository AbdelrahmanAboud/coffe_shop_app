import 'package:coffe_shop_app/page/user/favorite_item.dart';
import 'package:coffe_shop_app/page/user/order.dart';
import 'package:coffe_shop_app/provider/favorites_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Details extends StatefulWidget {
  final String coffeeName;
  final String imagePath;
  final double price;
  final double rating;
  final String description;
  final String subname;

  const Details({
    super.key,
    required this.coffeeName,
    required this.imagePath,
    required this.price,
    required this.rating,
    required this.description,
    required this.subname,
  });

  @override
  State<Details> createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  late double currentPrice;

  bool small = true;
  bool medium = false;
  bool large = false;

  @override
  void initState() {
    super.initState();
    currentPrice = widget.price;
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    bool isFavorite = favoritesProvider.isFavorite(widget.coffeeName, widget.subname);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: () {
              final favItem = FavoriteItem(
                coffeeName: widget.coffeeName,
                subname: widget.subname,
                price: widget.price,
                image: widget.imagePath,
              );
              favoritesProvider.toggleFavorite(favItem);
            },
            icon: isFavorite
                ? const Icon(Icons.favorite, color: Colors.red)
                : const Icon(Icons.favorite_border_outlined),
          ),
        ],
        title: const Center(child: Text('Detail')),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: widget.imagePath.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: widget.imagePath,
                        width: MediaQuery.of(context).size.width * 0.85,
                        height: 200,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e))),
                        errorWidget: (context, url, error) => const Icon(Icons.image, size: 200),
                      )
                    : Image.asset(
                        widget.imagePath,
                        width: MediaQuery.of(context).size.width * 0.85,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 200),
                      ),
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.coffeeName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "ice/hot",
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      const SizedBox(width: 5),
                      Text(
                        widget.rating.toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Text("(230)", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  const Divider(
                    color: Colors.grey,
                    thickness: 1.5,
                    indent: 20,
                    endIndent: 20,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(minHeight: 60),
                    child: Text(
                      widget.description,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: Color(0xffA2A2A2)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Size",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: small ? const Color(0xFFEDD6C8) : Colors.white,
                          side: small ? const BorderSide(color: Color(0xFFC67C4E)) : BorderSide.none,
                          padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        onPressed: () {
                          setState(() {
                            small = true;
                            medium = false;
                            large = false;
                            currentPrice = widget.price;
                          });
                        },
                        child: Text(
                          "S",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: small ? const Color(0xFFC67C4E) : Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: medium ? const Color(0xFFEDD6C8) : Colors.white,
                          side: medium ? const BorderSide(color: Color(0xFFC67C4E)) : BorderSide.none,
                          padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        onPressed: () {
                          setState(() {
                            small = false;
                            medium = true;
                            large = false;
                            currentPrice = widget.price * 1.2;
                          });
                        },
                        child: Text(
                          "M",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: medium ? const Color(0xFFC67C4E) : Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: large ? const Color(0xFFEDD6C8) : Colors.white,
                          side: large ? const BorderSide(color: Color(0xFFC67C4E)) : BorderSide.none,
                          padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        onPressed: () {
                          setState(() {
                            small = false;
                            medium = false;
                            large = true;
                            currentPrice = widget.price * 1.5;
                          });
                        },
                        child: Text(
                          "L",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: large ? const Color(0xFFC67C4E) : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Column(
                    children: [
                      const Text(
                        "price",
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xff909090),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          "\$ ${currentPrice.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xffC67C4E),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 90),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50.0, vertical: 40.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffC67C4E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => OrderPage(
                              coffeeName: widget.coffeeName,
                              imagePath: widget.imagePath,
                              currentPrice: currentPrice,
                              subname: widget.subname,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "Buy Now",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xffffffff),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
