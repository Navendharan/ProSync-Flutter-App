import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:prosync/app/widgets/custom_bottom_nav_bar.dart';
import 'package:prosync/features/add_task/screens/add_task_screen.dart';
import 'package:prosync/features/home/screens/home_screen.dart';
import 'package:prosync/features/quests/screens/quests_screen.dart';
import 'package:prosync/features/squads/screens/squads_screen.dart';
import 'package:prosync/features/profile/screens/profile_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  final GlobalKey<QuestsScreenState> _questsScreenKey = GlobalKey();

  late final List<Widget> _pageViewChildren;

  @override
  void initState() {
    super.initState();
    _pageViewChildren = <Widget>[
      HomeScreen(onProfileTapped: () => _onItemTapped(4)),
      QuestsScreen(
        key: _questsScreenKey,
        onSwipeLeft: () => _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        ),
        onSwipeRight: () => _pageController.previousPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        ),
      ),
      const SquadsScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (index == 2) return;

    if (index == 1) {
      _questsScreenKey.currentState?.resetToDailyView();
    }

    final pageIndex = index > 2 ? index - 1 : index;
    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _onFabTapped() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withOpacity(0.6)
                : Colors.white.withOpacity(0.7),
            child: DraggableScrollableSheet(
              initialChildSize: 0.75,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              expand: false,
              builder: (context, scrollController) =>
                  AddTaskScreen(scrollController: scrollController),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          // FIX: This logic ensures that whenever the user swipes to the
          // Quests page (index 1) from any subsequent page (like Squads),
          // it resets to the "Daily" view.
          if (index == 1) {
            _questsScreenKey.currentState?.resetToDailyView();
          }
          setState(() {
            _selectedIndex = index >= 2 ? index + 1 : index;
          });
        },
        children: _pageViewChildren,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        onFabTapped: _onFabTapped,
      ),
    );
  }
}
