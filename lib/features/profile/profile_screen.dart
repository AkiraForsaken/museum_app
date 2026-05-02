import 'package:flutter/material.dart';

import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FloatingScaffold(
      activeTab: NavTab.profile,
      body: Center(child: Text('Profile')),
    );
  }
}
