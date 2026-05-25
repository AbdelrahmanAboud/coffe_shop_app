import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coffe_shop_app/provider/auth_provider.dart';
import 'package:coffe_shop_app/provider/coffee_provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  Future<void> _updateProfilePicture() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final coffeeProvider = Provider.of<CoffeeProvider>(context, listen: false);
      
      String? url = await coffeeProvider.uploadToCloudinary(File(pickedFile.path));
      if (url != null && authProvider.user != null) {
        await _firestore.collection('users').doc(authProvider.user!.uid).update({
          'profilePic': url,
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile picture updated!")));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("Not logged in")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text("My Profile", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFc67c4e),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('users').doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e)));
          }

          String profilePic = '';
          String name = '';
          String role = 'user';
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            profilePic = data['profilePic'] ?? '';
            name = data['name'] ?? 'User';
            role = data['role'] ?? 'user';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: Column(
              children: [
                // Premium Profile Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF313131), Color(0xFF111111)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFc67c4e).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFc67c4e), width: 3),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10),
                              ],
                            ),
                            child: ClipOval(
                              child: _isLoading 
                                ? const CircularProgressIndicator(color: Color(0xFFc67c4e))
                                : profilePic.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: profilePic,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e))),
                                        errorWidget: (context, url, error) => const Icon(Icons.person, size: 50, color: Colors.grey),
                                      )
                                    : const Icon(Icons.person, size: 50, color: Colors.grey),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _updateProfilePicture,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFc67c4e),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(user.email ?? '', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFc67c4e).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFc67c4e), width: 1),
                        ),
                        child: Text(role.toUpperCase(), style: const TextStyle(color: Color(0xFFc67c4e), fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),

                // Admin Redirection Button
                if (role.toLowerCase() == 'admin') ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
                    label: const Text("Go to Admin Dashboard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey[800],
                      minimumSize: const Size.fromHeight(55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                    },
                  ),
                  const SizedBox(height: 30),
                ],

                // My Orders Section
                Row(
                  children: [
                    const Icon(Icons.receipt_long, color: Color(0xFFc67c4e)),
                    const SizedBox(width: 10),
                    const Text("My Orders", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 15),
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('orders').where('userId', isEqualTo: user.uid).orderBy('timestamp', descending: true).snapshots(),
                  builder: (context, orderSnapshot) {
                    if (orderSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(color: Color(0xFFc67c4e)),
                      ));
                    }
                    if (!orderSnapshot.hasData || orderSnapshot.data!.docs.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(30),
                        alignment: Alignment.center,
                        child: Column(
                          children: [
                            Icon(Icons.coffee, size: 60, color: Colors.grey[300]),
                            const SizedBox(height: 15),
                            Text("No orders yet.", style: TextStyle(color: Colors.grey[500], fontSize: 16)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: orderSnapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        final order = orderSnapshot.data!.docs[index];
                        final orderData = order.data() as Map<String, dynamic>;
                        
                        String status = orderData['status'] ?? 'Pending';
                        if (status == 'Ordered' || status == 'Preparing') status = 'Pending';
                        if (status == 'On the Way') status = 'Delivering';
                        if (status == 'Delivered') status = 'Completed';

                        bool isRated = orderData['isRated'] ?? false;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: const Color(0xFFc67c4e).withOpacity(0.1), shape: BoxShape.circle),
                              child: const Icon(Icons.coffee, color: Color(0xFFc67c4e)),
                            ),
                            title: Text(orderData['coffeeName'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("\$${orderData['totalPrice']?.toStringAsFixed(2) ?? '0.00'}", style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: (status == 'Completed' ? Colors.green : (status == 'Delivering' ? Colors.blue : Colors.orange)).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(status, style: TextStyle(
                                      color: status == 'Completed' ? Colors.green : (status == 'Delivering' ? Colors.blue : Colors.orange),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    )),
                                  ),
                                ],
                              ),
                            ),
                            trailing: (status == 'Completed' && !isRated)
                                ? ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFc67c4e),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () {
                                      double currentRating = 5.0;
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                          title: const Text("Rate your Coffee", style: TextStyle(fontWeight: FontWeight.bold)),
                                          content: StatefulBuilder(
                                            builder: (context, setDialogState) {
                                              return Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text("How was your ${orderData['coffeeName']}?", textAlign: TextAlign.center),
                                                  const SizedBox(height: 20),
                                                  Slider(
                                                    value: currentRating,
                                                    min: 1.0,
                                                    max: 5.0,
                                                    divisions: 8,
                                                    activeColor: const Color(0xFFc67c4e),
                                                    label: currentRating.toStringAsFixed(1),
                                                    onChanged: (value) => setDialogState(() => currentRating = value),
                                                  ),
                                                  Text(currentRating.toStringAsFixed(1), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFc67c4e))),
                                                ],
                                              );
                                            },
                                          ),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFc67c4e), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                                              onPressed: () async {
                                                Navigator.pop(context);
                                                // Find coffee in firestore
                                                try {
                                                  final coffeeQuery = await _firestore.collection('coffees').where('name', isEqualTo: orderData['coffeeName']).get();
                                                  if (coffeeQuery.docs.isNotEmpty) {
                                                    var coffeeDoc = coffeeQuery.docs.first;
                                                    var cData = coffeeDoc.data();
                                                    double oldRating = (cData['rating'] ?? 0.0).toDouble();
                                                    int count = (cData['ratingCount'] ?? 0).toInt();
                                                    double newRating = ((oldRating * count) + currentRating) / (count + 1);
                                                    
                                                    await _firestore.collection('coffees').doc(coffeeDoc.id).update({
                                                      'rating': newRating,
                                                      'ratingCount': count + 1,
                                                    });
                                                  }
                                                  // Mark order as rated
                                                  await _firestore.collection('orders').doc(order.id).update({
                                                    'isRated': true,
                                                  });
                                                } catch (e) {
                                                  debugPrint("Rating error: $e");
                                                }
                                              },
                                              child: const Text("Submit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: const Text("Rate", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  )
                                : null,
                          ),
                        );
                      },
                    );
                  },
                ),
                
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text("Logout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFED5151),
                    minimumSize: const Size.fromHeight(55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    authProvider.logout();
                    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
