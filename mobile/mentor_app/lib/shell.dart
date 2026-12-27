import 'package:flutter/material.dart';
import 'home_dashboard.dart';
import 'home_design.dart';
import 'mk.dart';
import 'screens_batches.dart';
import 'screens_classes.dart';
import 'screens_profile.dart';
import 'screens_tasks.dart';

class MentorShell extends StatefulWidget {
  const MentorShell({super.key});
  @override
  State<MentorShell> createState() => _MentorShellState();
}

class _MentorShellState extends State<MentorShell> {
  int _homeVersion = 0; // bumping it reloads the dashboard when you come back to Home

  void _go(int i) {
    if (i == 0) setState(() => _homeVersion++);
    MentorNav.tab.value = i;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MentorNav.tab,
      builder: (context, i, _) => Scaffold(
        body: IndexedStack(index: i, children: [
          HomeDashboard(key: ValueKey(_homeVersion), onGoTab: _go),
          const MyBatchesScreen(),
          const ClassesScheduleScreen(),
          const TasksManagementScreen(),
          const MentorProfileScreen(),
        ]),
        bottomNavigationBar: HdBottomBar(index: i, onTap: _go, items: kMentorNavItems),
      ),
    );
  }
}
