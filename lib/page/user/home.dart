import 'package:coffe_shop_app/page/user/details.dart';
import 'package:coffe_shop_app/page/user/favorite.dart';
import 'package:coffe_shop_app/page/user/order.dart';
import 'package:coffe_shop_app/page/user/profile.dart';
import 'package:coffe_shop_app/provider/coffee_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:coffe_shop_app/model/data.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  ScrollController scrollController = ScrollController();
  TextEditingController searchText = TextEditingController();
  String selectedCategory = "All Coffee";
  int _currentIndex = 0;

  List<Data> filteredList(List<Data> sourceList) {
    if (selectedCategory != "All Coffee") {
      return sourceList.where((item) => item.type == selectedCategory).toList();
    } else {
      return sourceList;
    }
  }

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coffeeProvider = Provider.of<CoffeeProvider>(context);
    final coffeeList = filteredList(coffeeProvider.coffees);

    return Scaffold(
      body: coffeeProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e)))
          : Stack(
        children: [
          Column(
            children: [
              Container(
                height: 300,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF313131), Color(0xFF111111)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 70,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.location_on, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                "Location",
                                style: TextStyle(
                                  color: Color(0xFFA2A2A2),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 26.0),
                            child: Text(
                              "Bilzen, Tanjungbalai",
                              style: TextStyle(
                                color: Color(0xFFD8D8D8),
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: searchText,
                                  decoration: InputDecoration(
                                    hintText: "Search...",
                                    hintStyle: TextStyle(
                                      color: Colors.grey[600],
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: const Icon(Icons.search),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFc67c4e),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.search,
                                    color: Colors.white,
                                  ),
                                    onPressed: () {
                                      String searchText2 = searchText.text.toLowerCase();
                                      final index = coffeeList.indexWhere(
                                        (item) => item.name.toLowerCase().contains(searchText2),
                                      );
                                      if (index != -1) {
                                        scrollController.animateTo(
                                          (index ~/ 2) * 280.0,
                                          duration: const Duration(milliseconds: 500),
                                          curve: Curves.easeInOut,
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Not found")));
                                      }
                                    },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: Container(color: Colors.white)),
            ],
          ),
          Positioned(
            top: 220,
            left: 20,
            right: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 150,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    coffeeList.isNotEmpty && coffeeList.first.path.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: coffeeList.first.path,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e))),
                            errorWidget: (context, url, error) => Container(color: const Color(0xFF313131)),
                          )
                        : Container(color: const Color(0xFF313131)),
                    Container(
                      color: Colors.black.withValues(alpha: 0.3),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFED5151),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              "promo",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Buy one get',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'one FREE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 370,
            left: 20,
            right: 20,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Builder(
                builder: (context) {
                  List<String> categories = ["All Coffee"];
                  categories.addAll(coffeeProvider.coffees.map((e) => e.type).toSet());
                  
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: categories.map((category) {
                      bool isSelected = selectedCategory == category;

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: isSelected
                                ? const Color(0xFFc67c4e)
                                : Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(color: isSelected ? Colors.white : Colors.black),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }
              ),
            ),
          ),
          Positioned(
            top: 420,
            left: 0,
            right: 0,
            bottom: 0,
            child: coffeeList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.coffee, size: 80, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text(
                          'No coffee available yet',
                          style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ask the admin to add products',
                          style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  )
                : Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                controller: scrollController,
                itemCount: coffeeList.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.6,
                ),
                itemBuilder: (context, index) {
                  final item = coffeeList[index];
                  return GestureDetector(
                 onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Details(
          coffeeName: item.name,
          imagePath: item.path,
         description: item.description,
          subname: item.subname,
          price: item.price,
          rating: item.rating,
        ),
      ),
    );
  },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.grey[200],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            child: item.path.startsWith('http')
                                ? CachedNetworkImage(
                                    imageUrl: item.path,
                                    height: 100,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e))),
                                    errorWidget: (context, url, error) => const Icon(Icons.error),
                                  )
                                : Image.asset(
                                    item.path,
                                    height: 100,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.subname,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                   Text(
                      "\$${item.price.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                                    SizedBox(width: 30),
                                    FloatingActionButton(
                                      heroTag: 'fab_${item.id}_$index',
                                     onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderPage(
          coffeeName: item.name,
          imagePath: item.path,
          currentPrice: item.price,
          subname: item.subname,
        ),
      ),
    );
  },
                                      backgroundColor: const Color(0xFFC67C4E),
                                      shape: const CircleBorder(),
                                      child: const Icon(
                                        Icons.add,
                                        color: Color(0xffffffff),
                                        size: 24,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color(0xffffffff),
        currentIndex: _currentIndex,
onTap: (index) {
  if (index==1)
  {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesPage()));
  }
  if (index == 2) {
    if (coffeeList.isNotEmpty) {
      final item = coffeeList.first;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => OrderPage(
           coffeeName: item.name,
           imagePath: item.path,
           currentPrice: item.price,
           subname: item.subname,
        )),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No coffee available")));
    }
  } else if (index == 3) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  } else {
    setState(() {
      _currentIndex = index;
    });
  }
},

        selectedItemColor: Color(0xFFC67C4E),
        unselectedItemColor: Colors.grey,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
             label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorite',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
} 