import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coffe_shop_app/page/admin/add_edit_coffee.dart';
import 'package:coffe_shop_app/page/admin/manage_orders.dart';
import 'package:coffe_shop_app/provider/auth_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  int _pending = 0;
  int _delivering = 0;
  int _completed = 0;
  double _revenue = 0.0;
  bool _isLoading = true;

  final TextEditingController _deliveryFeeController = TextEditingController();
  bool _isSavingFee = false;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    try {
      // Fetch Orders Stats
      QuerySnapshot orders = await _firestore.collection('orders').get();
      int p = 0, d = 0, c = 0;
      double rev = 0.0;
      for (var doc in orders.docs) {
        var data = doc.data() as Map<String, dynamic>;
        String status = data['status'] ?? 'Pending';
        if (status == 'Pending') p++;
        else if (status == 'Delivering') d++;
        else if (status == 'Completed') {
          c++;
          rev += (data['totalAmount'] ?? 0).toDouble();
        }
      }

      // Fetch Delivery Fee
      DocumentSnapshot settings = await _firestore.collection('settings').doc('general').get();
      if (settings.exists) {
        _deliveryFeeController.text = (settings.get('deliveryFee') ?? 0).toString();
      } else {
        _deliveryFeeController.text = "1.0"; // default
      }

      setState(() {
        _pending = p;
        _delivering = d;
        _completed = c;
        _revenue = rev;
      });
    } catch (e) {
      debugPrint("Error fetching dashboard data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateDeliveryFee() async {
    if (_deliveryFeeController.text.isEmpty) return;
    setState(() => _isSavingFee = true);
    try {
      await _firestore.collection('settings').doc('general').set({
        'deliveryFee': double.parse(_deliveryFeeController.text.trim()),
      }, SetOptions(merge: true));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Delivery Fee Updated')));
      }
    } catch (e) {
      debugPrint("Error updating fee: $e");
    } finally {
      setState(() => _isSavingFee = false);
    }
  }

  @override
  void dispose() {
    _deliveryFeeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text("Admin Dashboard", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFc67c4e),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDashboardData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFc67c4e)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stat Cards
                  Row(
                    children: [
                      Expanded(child: _buildStatCard("Revenue", "\$${_revenue.toStringAsFixed(2)}", Icons.attach_money, Colors.green)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildStatCard("Total Orders", "${_pending + _delivering + _completed}", Icons.shopping_bag, Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 30),
                  
                  // Charts Section
                  const Text("Orders Overview", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Container(
                    height: 250,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: (_pending == 0 && _delivering == 0 && _completed == 0)
                      ? const Center(child: Text("No orders yet"))
                      : PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 50,
                        sections: [
                          if (_pending > 0) PieChartSectionData(color: Colors.orange, value: _pending.toDouble(), title: 'Pending\n$_pending', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          if (_delivering > 0) PieChartSectionData(color: Colors.blue, value: _delivering.toDouble(), title: 'Delivering\n$_delivering', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          if (_completed > 0) PieChartSectionData(color: Colors.green, value: _completed.toDouble(), title: 'Completed\n$_completed', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Delivery Fee Controller
                  const Text("Global Delivery Fee", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _deliveryFeeController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Fee Amount (\$)",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.local_shipping, color: Color(0xFFc67c4e)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        _isSavingFee
                            ? const CircularProgressIndicator(color: Color(0xFFc67c4e))
                            : ElevatedButton(
                                onPressed: _updateDeliveryFee,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFc67c4e),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                ),
                                child: const Text("Save", style: TextStyle(color: Colors.white)),
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Actions
                  const Text("Quick Actions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          "Add Coffee",
                          Icons.add_circle,
                          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditCoffee())).then((_) => _fetchDashboardData()),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildActionButton(
                          "Manage Orders",
                          Icons.list_alt,
                          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageOrders())).then((_) => _fetchDashboardData()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 15),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFc67c4e),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
