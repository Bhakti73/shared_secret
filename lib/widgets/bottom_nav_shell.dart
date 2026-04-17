import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';

class BottomNavShell extends StatefulWidget {
  final Widget child;

  const BottomNavShell({super.key, required this.child});

  @override
  State<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends State<BottomNavShell> {
  int _currentIndex = 0;

  void _onItemTapped(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 0: context.go('/'); break;
      case 1: context.go('/files'); break;
      case 3: context.go('/view'); break;
      case 4: context.go('/settings'); break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    _currentIndex = _getIndexFromPath(location);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomAppBar(
        color: bgSurface,
        elevation: 0,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(Icons.home_outlined, 'Home', 0),
              _buildNavItem(Icons.folder_outlined, 'Files', 1),
              const SizedBox(width: 48),
              _buildNavItem(Icons.visibility_outlined, 'View', 3),
              _buildNavItem(Icons.settings_outlined, 'Settings', 4),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/create'),
        backgroundColor: accentRed,
        elevation: 0,
        child: const Icon(Icons.add, color: textPrimary),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 22,
            color: isSelected ? accentRed : textDim,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.mono(
              size: 8,
              color: isSelected ? accentRed : textDim,
            ),
          ),
        ],
      ),
    );
  }

  int _getIndexFromPath(String path) {
    if (path.startsWith('/files')) return 1;
    if (path.startsWith('/view')) return 3;
    if (path.startsWith('/settings')) return 4;
    return 0;
  }
}
