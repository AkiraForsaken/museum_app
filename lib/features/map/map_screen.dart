import 'package:flutter/material.dart';

import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FloatingScaffold(
      activeTab: NavTab.map,
      body: Center(child: Text('Map')),
    );
  }
}
