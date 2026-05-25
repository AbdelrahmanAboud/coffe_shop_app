import 'package:coffe_shop_app/page/admin/admin_dashboard.dart';
import 'package:coffe_shop_app/page/user/home.dart';
import 'package:coffe_shop_app/page/started.dart';
import 'package:coffe_shop_app/page/otp_verification.dart';
import 'package:coffe_shop_app/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // If not logged in
    if (authProvider.user == null) {
      return const Started();
    }

    // If logged in but email not verified via OTP
    if (!authProvider.isEmailVerifiedCustom) {
      return const OtpVerificationScreen();
    }

    // If logged in and email verified, check role
    if (authProvider.userRole == null) {
      // Still loading role
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFc67c4e)),
        ),
      );
    }

    if (authProvider.userRole?.toLowerCase() == 'admin') {
      return const AdminDashboard();
    } else {
      return const HomePage();
    }
  }
}
