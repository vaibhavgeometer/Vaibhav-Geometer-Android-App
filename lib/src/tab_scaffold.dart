import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/view/gallery/art_gallery_screen.dart';
import 'package:vaibhav_geometer_app/src/view/home/home_screen.dart';
import 'package:vaibhav_geometer_app/src/view/jam/jam_portal_screen.dart';
import 'package:vaibhav_geometer_app/src/view/tools/tools_screen.dart';
import 'package:vaibhav_geometer_app/src/view/unpg/unpg_portal_screen.dart';

/// Persistent bottom-tab navigation shell inspired by lichess-org/mobile's tab_scaffold.dart.
class AppTabScaffold extends StatefulWidget {
  const AppTabScaffold({super.key});

  @override
  State<AppTabScaffold> createState() => _AppTabScaffoldState();
}

class _AppTabScaffoldState extends State<AppTabScaffold> {
  int _index = 0;

  void _selectTab(int idx) => setState(() => _index = idx);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onSwitchTab: _selectTab),
      const JamPortalScreen(),
      const UnpgPortalScreen(),
      const ArtGalleryScreen(),
      const ToolsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.functions_outlined),
            selectedIcon: Icon(Icons.functions),
            label: 'IIT JAM',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'UNPG',
          ),
          NavigationDestination(
            icon: Icon(Icons.palette_outlined),
            selectedIcon: Icon(Icons.palette),
            label: 'Art',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Tools',
          ),
        ],
      ),
    );
  }
}
