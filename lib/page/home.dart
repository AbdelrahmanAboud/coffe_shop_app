import 'package:coffe_shop_app/page/details.dart';
import 'package:coffe_shop_app/page/favorit.dart';
import 'package:coffe_shop_app/page/order.dart';
import 'package:flutter/material.dart';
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
  bool s1 = true;
  bool s2 = false;
  bool s3 = false;
  bool s4 = false;
  int _currentIndex = 0;

  List<Data> filteredList() {
    if (s2) {
      return l.where((item) => item.type == "Macchiato").toList();
    } else if (s3) {
      return l.where((item) => item.type == "Latte").toList();
    } else if (s4) {
      return l.where((item) => item.type == "Americano").toList();
    } else {
      return l;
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
    return Scaffold(
      body: Stack(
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
                                    String searchText2 = searchText.text
                                        .toLowerCase();
                                    final index = filteredList().indexWhere(
                                      (item) => item.name
                                          .toLowerCase()
                                          .contains(searchText2),
                                    );
                                    if (index != -1) {
                                      scrollController.animateTo(
                                        (index ~/ 2) * 280.0,
                                        duration: const Duration(
                                          milliseconds: 500,
                                        ),
                                        curve: Curves.easeInOut,
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text("Not found"),
                                        ),
                                      );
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
              child: Container(
                height: 150,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/img/Banner1.png', fit: BoxFit.cover),
                    Container(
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        s1 = true;
                        s2 = false;
                        s3 = false;
                        s4 = false;
                      });
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: s1
                          ? const Color(0xFFc67c4e)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      "All Coffee",
                      style: TextStyle(color: s1 ? Colors.white : Colors.black),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        s1 = false;
                        s2 = true;
                        s3 = false;
                        s4 = false;
                      });
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: s2
                          ? const Color(0xFFc67c4e)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      "Macchiato",
                      style: TextStyle(color: s2 ? Colors.white : Colors.black),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        s1 = false;
                        s2 = false;
                        s3 = true;
                        s4 = false;
                      });
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: s3
                          ? const Color(0xFFc67c4e)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      "Latte",
                      style: TextStyle(color: s3 ? Colors.white : Colors.black),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        s1 = false;
                        s2 = false;
                        s3 = false;
                        s4 = true;
                      });
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: s4
                          ? const Color(0xFFc67c4e)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      "Americano",
                      style: TextStyle(color: s4 ? Colors.white : Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 420,
            left: 0,
            right: 0,
            bottom: 0,

            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                controller: scrollController,
                itemCount: filteredList().length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.6,
                ),
                itemBuilder: (context, index) {
                  final item = filteredList()[index];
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
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: Image.asset(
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
                                     onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderPage(
          coffeeName: l[index].name,
          imagePath: l[index].path,
          currentPrice: l[index].price,
          subname: l[index].subname,
        ),
      ),
    );
  },
                                      backgroundColor: Color(0xFFC67C4E),
                                      shape: CircleBorder(),
                                      child: Icon(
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
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OrderPage(
         coffeeName: "Caramel Macchiato",
      imagePath: "assets/img/p1.png",
        currentPrice: 4.5,
     subname: "Sweet Foam",
      )),
    );
  } else {
    setState(() {
      _currentIndex = index;
    });
  }
},

        selectedItemColor: Color(0xFFC67C4E),
        unselectedItemColor: Colors.grey,

        items: [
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
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.person),
          //   label: 'Profile',
          // ),
        ],
      ),
    );
  }
} 