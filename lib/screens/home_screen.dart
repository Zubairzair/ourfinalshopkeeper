// Home Screen - Main dashboard redirect
// This file exists for backward compatibility with splash_screen.dart

import 'package:flutter/material.dart';
import 'dashboard/enhanced_dashboard.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Redirect to the main navigation which includes the enhanced dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    });
    
    // Return the enhanced dashboard directly as fallback
    return const EnhancedDashboard();
  }
}