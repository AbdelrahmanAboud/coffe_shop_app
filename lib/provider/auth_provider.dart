import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  String? _userRole;

  User? get user => _user;
  String? get userRole => _userRole;
  bool _isEmailVerifiedCustom = false;
  bool get isEmailVerifiedCustom => _isEmailVerifiedCustom;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      if (user != null) {
        _fetchUserRole(user.uid);
      } else {
        _userRole = null;
        notifyListeners();
      }
    });
  }

  Future<void> _fetchUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _userRole = doc.get('role');
        _isEmailVerifiedCustom = doc.data().toString().contains('isEmailVerified') ? doc.get('isEmailVerified') : false;
      } else {
        _userRole = 'user'; // Default role
        _isEmailVerifiedCustom = false;
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching user role: $e");
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // Wait for authStateChanges to trigger _fetchUserRole, or force it here
      _user = _auth.currentUser;
      if (_user != null) {
        await _fetchUserRole(_user!.uid);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = credential.user;

      if (_user != null) {
        // Create user doc
        await _firestore.collection('users').doc(_user!.uid).set({
          'name': name,
          'email': email,
          'role': 'user', // default role
          'isEmailVerified': false,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Generate 6-digit OTP
        String otp = (100000 + DateTime.now().microsecond % 900000).toString();
        
        // Save OTP to Firestore
        await _firestore.collection('users').doc(_user!.uid).update({
          'otp': otp,
        });

        // Send OTP via EmailJS
        await sendOTPViaEmailJS(email, name, otp);
        
        await _fetchUserRole(_user!.uid);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendOTPViaEmailJS(String email, String name, String otp) async {
    const serviceId = 'service_u1rzxxn';
    const templateId = 'template_t8p3sxp';
    const userId = 'J3QBUJ9LUs-OEmcLk'; // Public Key

    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
    try {
      final response = await http.post(
        url,
        headers: {
          'origin': 'http://localhost',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'service_id': serviceId,
          'template_id': templateId,
          'user_id': userId,
          'template_params': {
            'to_email': email,
            'to_name': name,
            'otp': otp,
          }
        }),
      );
      if (response.statusCode != 200) {
        debugPrint("Failed to send OTP: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error sending OTP: $e");
    }
  }

  Future<bool> verifyOTP(String enteredOtp) async {
    if (_user == null) return false;
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(_user!.uid).get();
      if (doc.exists && doc.data().toString().contains('otp')) {
        String savedOtp = doc.get('otp');
        if (savedOtp == enteredOtp) {
          // OTP matched! Update verified status
          await _firestore.collection('users').doc(_user!.uid).update({
            'isEmailVerified': true,
            'otp': FieldValue.delete(), // clear OTP
          });
          _isEmailVerifiedCustom = true;
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint("Error verifying OTP: $e");
      return false;
    }
  }

  Future<void> resendOTP() async {
    if (_user == null) return;
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(_user!.uid).get();
      if (doc.exists) {
        String name = doc.get('name');
        String email = doc.get('email');
        String otp = (100000 + DateTime.now().microsecond % 900000).toString();
        
        await _firestore.collection('users').doc(_user!.uid).update({
          'otp': otp,
        });

        await sendOTPViaEmailJS(email, name, otp);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<bool> isEmailVerified() async {
    if (_user != null) {
      await _user!.reload();
      _user = _auth.currentUser;
      if (_user != null && _user!.emailVerified) {
        notifyListeners(); // Force AuthWrapper to rebuild and go to Home
      }
      return _user?.emailVerified ?? false;
    }
    return false;
  }
  
  Future<void> sendEmailVerification() async {
    if (_user != null && !_user!.emailVerified) {
      await _user!.sendEmailVerification();
    }
  }
}
