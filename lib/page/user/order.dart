import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coffe_shop_app/page/user/delivery.dart';
import 'package:coffe_shop_app/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrderPage extends StatefulWidget {
  final String coffeeName;
  final String imagePath;
  final double currentPrice;
  final String subname;

  const OrderPage({
    super.key,
    required this.coffeeName,
    required this.imagePath,
    required this.currentPrice,
    required this.subname,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  int quantity = 1;
  bool isDelivery = true;
  double deliveryFee = 1.0;
  bool isPlacingOrder = false;
  String currentAddress = 'Kpg. Sutoyo No. 620, Bilzen, Tanjungbalai.';
  String orderNote = '';

  @override
  void initState() {
    super.initState();
    _fetchDeliveryFee();
  }

  Future<void> _fetchDeliveryFee() async {
    try {
      DocumentSnapshot settings = await FirebaseFirestore.instance.collection('settings').doc('general').get();
      if (settings.exists && mounted) {
        setState(() {
          deliveryFee = (settings.get('deliveryFee') ?? 1.0).toDouble();
        });
      }
    } catch (e) {
      debugPrint("Error fetching delivery fee: $e");
    }
  }

  void toggleDelivery(bool value) {
    setState(() {
      isDelivery = value;
    });
  }

  void incrementQuantity() {
    setState(() {
      quantity++;
    });
  }

  void decrementQuantity() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  Future<void> placeOrder(double totalPrice) async {
    setState(() {
      isPlacingOrder = true;
    });

    try {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      final userName = user?.displayName ?? 'Unknown User';
      final userId = user?.uid ?? 'Unknown';

      // Save to Firestore
      DocumentReference docRef = await FirebaseFirestore.instance.collection('orders').add({
        'userId': userId,
        'userName': userName,
        'coffeeName': widget.coffeeName,
        'subname': widget.subname,
        'quantity': quantity,
        'isDelivery': isDelivery,
        'totalPrice': totalPrice,
        'status': 'Preparing', // Change initial status to Preparing or Ordered
        'address': isDelivery ? currentAddress : 'Pick Up',
        'note': orderNote,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      if (!isDelivery) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Thank You!',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xffC67C4E),
              ),
            ),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 60, color: Color(0xffC67C4E)),
                SizedBox(height: 10),
                Text(
                  'Your order has been placed for pick-up.\n\nThanks for choosing our coffee shop!',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // close dialog
                    Navigator.of(context).pop(); // close order page
                  },
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xffC67C4E),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DeliveryPage(
              orderId: docRef.id,
              coffeeName: widget.coffeeName,
              subname: widget.subname,
              currentPrice: widget.currentPrice,
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) {
        setState(() {
          isPlacingOrder = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double price = widget.currentPrice * quantity;
    double totalPrice = price + (isDelivery ? deliveryFee : 0);

    return Scaffold(
      backgroundColor: const Color(0xffffffff),
      appBar: AppBar(
        title: const Text(
          'Order',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      isDelivery = true;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDelivery ? const Color(0xffC67C4E) : Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                    child: Text(
                      'Deliver',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDelivery ? const Color(0xffffffff) : Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      isDelivery = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !isDelivery ? const Color(0xffC67C4E) : Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                    child: Text(
                      'Pick Up',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDelivery ? const Color.fromARGB(255, 0, 0, 0) : const Color.fromARGB(255, 255, 255, 255),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            if (isDelivery)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Delivery Address',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Jl. Kpg Sutoyo',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    currentAddress,
                    style: const TextStyle(color: Color(0xffA2A2A2), fontSize: 12),
                  ),
                  if (orderNote.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      'Note: $orderNote',
                      style: const TextStyle(color: Color(0xffC67C4E), fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          TextEditingController addressController = TextEditingController(text: currentAddress);
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Edit Address"),
                              content: TextField(
                                controller: addressController,
                                decoration: const InputDecoration(hintText: "Enter new address"),
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                                TextButton(
                                  onPressed: () {
                                    setState(() => currentAddress = addressController.text);
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Save", style: TextStyle(color: Color(0xffC67C4E))),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit Address', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[200],
                          foregroundColor: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          TextEditingController noteController = TextEditingController(text: orderNote);
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Add Note"),
                              content: TextField(
                                controller: noteController,
                                decoration: const InputDecoration(hintText: "e.g. Less sugar, extra hot..."),
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                                TextButton(
                                  onPressed: () {
                                    setState(() => orderNote = noteController.text);
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Save", style: TextStyle(color: Color(0xffC67C4E))),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.note_add, size: 16),
                        label: const Text('Add Note', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[200],
                          foregroundColor: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: widget.imagePath.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: widget.imagePath,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e))),
                          errorWidget: (context, url, error) => const Icon(Icons.image, size: 60),
                        )
                      : Image.asset(
                          widget.imagePath,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 60),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.coffeeName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        widget.subname,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: decrementQuantity,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$quantity'),
                    IconButton(
                      onPressed: incrementQuantity,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('1 Discount is Applies'),
                  Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Payment Summary',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price'),
                Text('\$${price.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Delivery Fee'),
                Row(
                  children: [
                    if (isDelivery)
                      const Text(
                        '\$2.0 ',
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                        ),
                      ),
                    Text(
                      isDelivery ? '\$${deliveryFee.toStringAsFixed(1)}' : '\$0.0',
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.payment, color: Color(0xffC67C4E)),
                          SizedBox(width: 8),
                          Text('Cash/Wallet', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 30.0),
                        child: Text(
                          '\$${totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xffC67C4E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  isPlacingOrder
                      ? const Center(child: CircularProgressIndicator(color: Color(0xffC67C4E)))
                      : ElevatedButton(
                          onPressed: () => placeOrder(totalPrice),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xffC67C4E),
                            padding: const EdgeInsets.symmetric(horizontal: 120, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            'Order',
                            style: TextStyle(color: Color(0xffffffff), fontSize: 16, fontWeight: FontWeight.bold),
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