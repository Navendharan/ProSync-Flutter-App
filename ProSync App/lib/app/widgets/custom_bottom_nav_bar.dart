import 'dart:ui';
import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final VoidCallback onFabTapped;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.onFabTapped,
  });

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  bool _isFabPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          child: ClipRRect(
            // FIX: Increased the border radius for a more rounded look.
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.7),
                ),
                child: Row(
                  children: [
                    _buildNavItemCluster(context, [0, 1]),
                    const SizedBox(width: 70), // Space for the FAB
                    _buildNavItemCluster(context, [3, 4]),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(top: -20, child: _buildFab(context, theme)),
      ],
    );
  }

  Widget _buildNavItemCluster(BuildContext context, List<int> indices) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: indices.map((index) {
          final isSelected = widget.selectedIndex == index;
          return Expanded(
            flex: isSelected ? 1 : 1,
            child: _NavItem(
              index: index,
              isSelected: isSelected,
              onTap: widget.onItemTapped,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFab(BuildContext context, ThemeData theme) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isFabPressed = true),
      onTapUp: (_) {
        setState(() => _isFabPressed = false);
        widget.onFabTapped();
      },
      onTapCancel: () => setState(() => _isFabPressed = false),
      child: AnimatedScale(
        scale: _isFabPressed ? 1.1 : 1,
        duration: const Duration(milliseconds: 150),
        child: Container(
          height: 58,
          width: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withOpacity(0.4),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(Icons.add, color: theme.colorScheme.onPrimary, size: 40),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final bool isSelected;
  final Function(int) onTap;

  const _NavItem({
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  IconData _getIcon(int index) {
    switch (index) {
      case 0:
        return Icons.home_rounded;
      case 1:
        return Icons.flag_rounded;
      case 3:
        return Icons.groups_rounded;
      case 4:
        return Icons.person_rounded;
      default:
        return Icons.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSelected
        ? theme.colorScheme.primary
        : theme.iconTheme.color;

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_getIcon(index), color: color, size: 26),
            const SizedBox(width: 1),
            Flexible(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
