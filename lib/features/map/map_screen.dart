import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
import '../../widgets/bottom_nav_bar.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const BottomNavBar(activeTab: NavTab.map), // ← map
      body: const Center(child: Text('Map')),
    );
  }
}