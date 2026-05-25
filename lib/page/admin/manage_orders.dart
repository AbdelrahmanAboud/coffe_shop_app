import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageOrders extends StatelessWidget {
  const ManageOrders({super.key});

  Color _getStatusColor(String status) {
    if (status == 'Completed') return Colors.green;
    if (status == 'Delivering') return Colors.blue;
    return Colors.orange; // Pending
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text("Manage Orders", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFc67c4e),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No orders found."));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            padding: const EdgeInsets.all(15),
            itemBuilder: (context, index) {
              final doc = orders[index];
              final data = doc.data() as Map<String, dynamic>;
              String currentStatus = data['status'] ?? 'Pending';
              
              // Map old statuses to new ones if necessary
              if (currentStatus == 'Ordered' || currentStatus == 'Preparing') currentStatus = 'Pending';
              if (currentStatus == 'On the Way') currentStatus = 'Delivering';
              if (currentStatus == 'Delivered') currentStatus = 'Completed';

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              data['coffeeName'] ?? "Unknown Coffee", 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: _getStatusColor(currentStatus).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              currentStatus,
                              style: TextStyle(color: _getStatusColor(currentStatus), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          const Icon(Icons.person, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(data['userName'] ?? 'Unknown', style: const TextStyle(color: Colors.black87)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Expanded(child: Text(data['address'] ?? 'Pickup', style: const TextStyle(color: Colors.black87), maxLines: 2)),
                        ],
                      ),
                      if (data['note'] != null && data['note'].toString().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.note, size: 20, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(child: Text("Note: ${data['note']}", style: const TextStyle(color: Colors.black87, fontStyle: FontStyle.italic))),
                          ],
                        ),
                      ],
                      const SizedBox(height: 15),
                      const Divider(),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total: \$${data['totalPrice']?.toStringAsFixed(2) ?? '0.00'}", 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFc67c4e)),
                          ),
                          DropdownButton<String>(
                            value: currentStatus,
                            underline: const SizedBox(),
                            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFc67c4e)),
                            items: ['Pending', 'Delivering', 'Completed']
                                .map((status) => DropdownMenuItem(
                                  value: status, 
                                  child: Text(status, style: const TextStyle(fontWeight: FontWeight.w600)),
                                ))
                                .toList(),
                            onChanged: (newStatus) {
                              if (newStatus != null) {
                                FirebaseFirestore.instance.collection('orders').doc(doc.id).update({
                                  'status': newStatus,
                                  if (newStatus == 'Completed') 'totalAmount': data['totalPrice'] ?? 0.0 // Ensure totalAmount is saved for Revenue
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
