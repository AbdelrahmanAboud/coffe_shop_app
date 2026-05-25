import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../model/data.dart';

class CoffeeProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Data> _coffees = [];
  bool _isLoading = true;

  List<Data> get coffees => _coffees;
  bool get isLoading => _isLoading;

  CoffeeProvider() {
    fetchCoffees();
  }

  Future<void> fetchCoffees() async {
    _isLoading = true;
    notifyListeners();

    try {
      QuerySnapshot snapshot = await _firestore.collection('coffees').get();
      if (snapshot.docs.isNotEmpty) {
        _coffees = snapshot.docs.map((doc) {
          var data = doc.data() as Map<String, dynamic>;
          return Data(
            id: doc.id,
            path: data['path'] ?? 'assets/img/p1.png',
            name: data['name'] ?? '',
            subname: data['subname'] ?? '',
            price: (data['price'] ?? 0).toDouble(),
            description: data['description'] ?? '',
            type: data['type'] ?? '',
            rating: (data['rating'] ?? 0).toDouble(),
            totalRatings: data['totalRatings'] ?? 0,
          );
        }).toList();
      } else {
        _coffees = [];
      }
    } catch (e) {
      debugPrint("Error fetching coffees: $e");
      _coffees = [];
    }

    _isLoading = false;
    notifyListeners();
  }


  Future<void> addCoffee(Data coffee) async {
    try {
      await _firestore.collection('coffees').add({
        'path': coffee.path,
        'name': coffee.name,
        'subname': coffee.subname,
        'price': coffee.price,
        'description': coffee.description,
        'type': coffee.type,
        'rating': coffee.rating,
        'totalRatings': coffee.totalRatings,
      });
      await fetchCoffees();
    } catch (e) {
      debugPrint("Error adding coffee: $e");
      rethrow;
    }
  }

  Future<void> rateCoffee(String coffeeId, double newRating) async {
    try {
      DocumentReference docRef = _firestore.collection('coffees').doc(coffeeId);
      
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(docRef);
        if (!snapshot.exists) throw Exception("Coffee does not exist!");

        double currentRating = (snapshot.get('rating') ?? 0).toDouble();
        int totalRatings = snapshot.get('totalRatings') ?? 0;

        double newAvgRating = ((currentRating * totalRatings) + newRating) / (totalRatings + 1);
        
        transaction.update(docRef, {
          'rating': newAvgRating,
          'totalRatings': totalRatings + 1,
        });
      });
      
      await fetchCoffees(); // Refresh the list
    } catch (e) {
      debugPrint("Error rating coffee: $e");
      rethrow;
    }
  }

  Future<String?> uploadToCloudinary(File imageFile) async {
    const cloudName = "ddrjzbrwp";
    const uploadPreset = "Smart Dental Care System"; // Note: might need URL encoding if it fails
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    try {
      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      final jsonMap = jsonDecode(responseString);
      
      if (response.statusCode == 200) {
        return jsonMap['secure_url']; // This is the dynamic image URL
      } else {
        debugPrint("Cloudinary Upload Error: $responseString");
        return null;
      }
    } catch (e) {
      debugPrint("Error uploading image: $e");
      return null;
    }
  }
}
