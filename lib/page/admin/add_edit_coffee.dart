import 'dart:io';
import 'package:coffe_shop_app/model/data.dart';
import 'package:coffe_shop_app/provider/coffee_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

class AddEditCoffee extends StatefulWidget {
  const AddEditCoffee({super.key});

  @override
  State<AddEditCoffee> createState() => _AddEditCoffeeState();
}

class _AddEditCoffeeState extends State<AddEditCoffee> {
  final nameController = TextEditingController();
  final subnameController = TextEditingController();
  final descController = TextEditingController();
  final typeController = TextEditingController();
  final priceController = TextEditingController();
  final ratingController = TextEditingController();

  bool isLoading = false;
  File? _imageFile;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    subnameController.dispose();
    descController.dispose();
    typeController.dispose();
    priceController.dispose();
    ratingController.dispose();
    super.dispose();
  }

  Future<void> saveCoffee() async {
    if (nameController.text.isEmpty || priceController.text.isEmpty || typeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill required fields (Name, Price, Type)")));
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final coffeeProvider = Provider.of<CoffeeProvider>(context, listen: false);
      
      String imagePath = "assets/img/p1.png"; // Fallback default
      
      if (_imageFile != null) {
        String? uploadedUrl = await coffeeProvider.uploadToCloudinary(_imageFile!);
        if (uploadedUrl != null) {
          imagePath = uploadedUrl;
        } else {
          throw Exception("Failed to upload image. Please try again.");
        }
      }

      Data newCoffee = Data(
        path: imagePath,
        name: nameController.text.trim(),
        subname: subnameController.text.trim(),
        price: double.parse(priceController.text.trim()),
        description: descController.text.trim(),
        type: typeController.text.trim(), // e.g. Macchiato, Latte, Americano
        rating: ratingController.text.isNotEmpty ? double.parse(ratingController.text.trim()) : 5.0,
        totalRatings: 1, // initialize with 1 rating
      );

      await coffeeProvider.addCoffee(newCoffee);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Coffee added successfully")));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Add Coffee"),
        backgroundColor: const Color(0xFFc67c4e),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFc67c4e), width: 2),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 40, color: Color(0xFFc67c4e)),
                          SizedBox(height: 8),
                          Text("Add Image", style: TextStyle(color: Color(0xFFc67c4e), fontWeight: FontWeight.bold)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Coffee Name (e.g. Caramel Macchiato)")),
            const SizedBox(height: 10),
            TextField(controller: subnameController, decoration: const InputDecoration(labelText: "Subname (e.g. Sweet Foam)")),
            const SizedBox(height: 10),
            TextField(controller: typeController, decoration: const InputDecoration(labelText: "Type (Macchiato / Latte / Americano)")),
            const SizedBox(height: 10),
            TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price")),
            const SizedBox(height: 10),
            TextField(controller: ratingController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Rating (0.0 - 5.0)")),
            const SizedBox(height: 10),
            TextField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: "Description")),
            const SizedBox(height: 30),
            isLoading
                ? const CircularProgressIndicator(color: Color(0xFFc67c4e))
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFc67c4e),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: saveCoffee,
                    child: const Text("Save Coffee", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
          ],
        ),
      ),
    );
  }
}
