import 'package:coffe_shop_app/page/auth_wrapper.dart';
import 'package:coffe_shop_app/provider/auth_provider.dart';
import 'package:coffe_shop_app/provider/cart_provider.dart';
import 'package:coffe_shop_app/provider/coffee_provider.dart';
import 'package:coffe_shop_app/provider/favorites_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CoffeeProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Coffee Shop',
      theme: ThemeData(
        primaryColor: const Color(0xFFc67c4e),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFc67c4e)),
      ),
      home: const AuthWrapper(),
    );
  }
}