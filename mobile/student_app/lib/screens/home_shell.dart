import 'package:flutter/material.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../ui/home_design.dart';
import '../ui/kit.dart';
import 'build_screens.dart';
import 'career_screens.dart';
import 'class_screens.dart';
import 'community_screens.dart';
import 'learn_screens.dart';
import 'test_screens.dart';

/// Signed-in area. Five tabs: Home, Learn, Classes, Career, Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;
  int _homeV = 0; // bumping it reloads the dashboard when you return to Home

  @override
  void initState() {
    super.initState();
    auth.addListener(_onAuth);
  }

  @override
  void dispose() {
    auth.removeListener(_onAuth);
    super.dispose();
  }

  void _onAuth() {
    if (!auth.signedIn && mounted) Navigator.pushNamedAndRemoveUntil(context, Routes.welcome, (r) => false);
  }

  void _go(int i) => setState(() {
        if (i == 0) _homeV++;
        _i = i;
      });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locale,
      builder: (context, _) => Scaffold(
        body: IndexedStack(index: _i, children: [
          HomeTab(key: ValueKey(_homeV), onGoTab: _go),
          const CourseListingScreen(embedded: true),
          const LiveClassesScreen(embedded: true),
          const InternshipsScreen(embedded: true),
          const ProfileHome(),
        ]),
        bottomNavigationBar: HdBottomBar(
          index: _i,
          onTap: _go,
          items: [
            (Icons.home_rounded, locale.t('home')),
            (Icons.menu_book_rounded, locale.t('learn')),
            (Icons.calendar_month_rounded, locale.t('classes')),
            (Icons.work_rounded, locale.t('career')),
            (Icons.person_rounded, locale.t('profile')),
          ],
        ),
      ),
    );
  }
}

/// Student home. LIVE data: /courses/mine, /teaching/sessions, /teaching/courses/:id/assignments
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onGoTab});
  final void Function(int) onGoTab;
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  List<Map<String, dynamic>> mine = [];
  List<Map<String, dynamic>> sessions = [];
  int pending = 0;
  int unread = 0;
  bool loaded = false;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final m = await api.get('/courses/mine') as List;
      final s = await api.get('/teaching/sessions') as List;
      try { for (final x in await api.get('/student/submissions') as List) { submittedAssignments.add(x['assignment']['id'] as String); } } catch (_) {}
      try { unread = (await api.get('/notifications/unread-count') as Map)['count'] as int; } catch (_) {}
      final mm = m.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      var p = 0;
      for (final e in mm) {
        final a = await api.get('/teaching/courses/${e['course']['id']}/assignments') as List;
        p += a.where((x) => !submittedAssignments.contains(x['id'])).length;
      }
      if (mounted) {
        setState(() {
          mine = mm;
          sessions = s.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          pending = p;
          loaded = true;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() { error = e.toString(); loaded = true; });
    }
  }

  // ---- helpers
  String get _name => (auth.user?['name'] as String?) ?? 'Student';
  String get _initials => _name.trim().split(RegExp(r'\s+')).take(2).map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();

  String _greet() {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  static String _abbr(String title) {
    final w = title.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (w.isEmpty) return '?';
    if (w.length == 1) return w[0].substring(0, w[0].length < 4 ? w[0].length : 4).toUpperCase();
    return w.take(4).map((s) => s[0].toUpperCase()).join();
  }

  Map<String, dynamic>? get _next {
    final now = DateTime.now();
    final up = sessions.where((s) => DateTime.parse(s['endsAt'] as String).isAfter(now)).toList();
    up.sort((a, b) => (a['startsAt'] as String).compareTo(b['startsAt'] as String));
    return up.isEmpty ? null : up.first;
  }

  int get _today {
    final n = DateTime.now();
    return sessions.where((s) {
      final t = DateTime.parse(s['startsAt'] as String).toLocal();
      return t.year == n.year && t.month == n.month && t.day == n.day;
    }).length;
  }

  int get _completed => mine.where((e) => (e['progressPct'] as int) >= 100).length;

  // ---- sections
  Widget _stats() {
    Widget card(IconData i, Color c, Color t, String v, String label, VoidCallback f) => Expanded(child: HdStatCard(icon: i, color: c, tint: t, value: v, label: label, onTap: f));
    return Column(children: [
      Row(children: [
        card(Icons.menu_book_rounded, const Color(0xFF033288), const Color(0xFFE6EDFA), '${mine.length}', 'Enrolled Courses', () => widget.onGoTab(1)),
        const SizedBox(width: 10),
        card(Icons.school_rounded, const Color(0xFF038676), const Color(0xFFDDF6F4), '$_completed', 'Completed', () => widget.onGoTab(1)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        card(Icons.calendar_month_rounded, const Color(0xFFFBB726), const Color(0xFFFCEDCC), '$_today', 'Classes Today', () => widget.onGoTab(2)),
        const SizedBox(width: 10),
        card(Icons.assignment_turned_in_rounded, const Color(0xFF4B2FB8), const Color(0xFFEDDEFB), '$pending', 'Pending Tasks', () => go(context, const AssignmentsScreen())),
      ]),
    ]);
  }

  Widget _upcoming() {
    final u = _next;
    return HdUpcoming(
      onViewAll: () => widget.onGoTab(2),
      child: u == null ? const Padding(padding: EdgeInsets.all(14), child: Text('No upcoming classes yet.', style: TextStyle(color: Hd.muted))) : _upcomingBody(u),
    );
  }

  Widget _upcomingBody(Map<String, dynamic> u) {
    final st = DateTime.parse(u['startsAt'] as String).toLocal();
    final en = DateTime.parse(u['endsAt'] as String).toLocal();
    final course = '${u['course']['title']}';
    final isReact = '$course ${u['topic']}'.toLowerCase().contains('react');
    final wide = MediaQuery.of(context).size.width >= 380;

    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text('${u['topic']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Hd.ink)),
      const SizedBox(height: 4),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: const Color(0xFFBEF1E9), borderRadius: BorderRadius.circular(8)),
        child: Text(course, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF0B1F2A))),
      ),
      const SizedBox(height: 7),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.calendar_today_outlined, size: 13, color: Hd.ink),
          const SizedBox(width: 4),
          Text(fmtDay(st), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Hd.label)),
          const SizedBox(width: 7),
          Container(width: 1, height: 13, color: Hd.border),
          const SizedBox(width: 7),
          const Icon(Icons.access_time, size: 13, color: Hd.ink),
          const SizedBox(width: 4),
          Text('${fmtTime(st)} – ${fmtTime(en)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Hd.label)),
        ]),
      ),
      const SizedBox(height: 5),
      Row(children: [
        const Icon(Icons.timer_outlined, size: 13, color: Hd.ink),
        const SizedBox(width: 4),
        Text('${en.difference(st).inMinutes} min', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Hd.label)),
      ]),
    ]);

    final join = HdJoinButton(label: 'Join Class', width: wide ? 100 : double.infinity, height: wide ? 34 : 40, onTap: () => go(context, ClassDetailsScreen(session: u)));
    final divider = Container(width: 1, height: 62, color: Hd.border);
    final tile = HdCourseTile(label: course, react: isReact);

    if (wide) {
      return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [tile, const SizedBox(width: 12), divider, const SizedBox(width: 12), Expanded(child: info), const SizedBox(width: 8), join]);
    }
    return Column(children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [tile, const SizedBox(width: 12), divider, const SizedBox(width: 12), Expanded(child: info)]),
      const SizedBox(height: 10),
      join,
    ]);
  }

  Widget _quickActions() {
    final items = <(String, IconData, Color, Color, VoidCallback)>[
      ('Tests', Icons.quiz_rounded, const Color(0xFFD6EBFE), const Color(0xFF022089), () => go(context, const TestsScreen())),
      ('Assignments', Icons.assignment_rounded, const Color(0xFFD3F4ED), const Color(0xFF04544D), () => go(context, const AssignmentsScreen())),
      ('Practice', Icons.psychology_rounded, const Color(0xFFFEEECD), const Color(0xFF280B00), () => go(context, const PracticeDoubtScreen())),
      ('Projects', Icons.rocket_launch_rounded, const Color(0xFFE6D4FC), const Color(0xFF21015E), () => go(context, const ProjectsScreen())),
    ];
    return Row(children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(child: HdQuickTile(label: items[i].$1, icon: items[i].$2, bg: items[i].$3, fg: items[i].$4, onTap: items[i].$5)),
      ],
    ]);
  }

  Widget _courses() {
    if (mine.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: hdShadow),
        child: Row(children: [
          const Expanded(child: Text('You have not enrolled in a course yet.', style: TextStyle(color: Hd.muted, fontSize: 13))),
          GestureDetector(onTap: () => widget.onGoTab(1), child: const Text('Explore', style: TextStyle(fontWeight: FontWeight.w800, color: Hd.blue))),
        ]),
      );
    }
    return Column(children: [
      for (final e in mine.take(3))
        GestureDetector(
          onTap: () => go(context, CourseDetailsScreen(courseId: e['course']['id'] as String)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: hdShadow),
            child: Row(children: [
              Container(
                width: 57,
                height: 42,
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF06285C), Color(0xFF011B44)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(10)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(_abbr('${e['course']['title']}'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 3),
                  Container(width: 26, height: 2.5, color: Hd.amber),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${e['course']['title']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Hd.ink)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.trending_up_rounded, size: 14, color: Hd.ink),
                    const SizedBox(width: 5),
                    Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: (e['progressPct'] as int) / 100, minHeight: 5, backgroundColor: const Color(0xFFE3EDFC), color: Hd.tealBar))),
                    const SizedBox(width: 8),
                    Text('${e['progressPct']}%', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: Hd.label)),
                  ]),
                ]),
              ),
              const SizedBox(width: 10),
              Container(width: 30, height: 30, decoration: const BoxDecoration(color: Color(0xFFDBECFD), shape: BoxShape.circle), child: const Icon(Icons.arrow_forward, size: 17, color: Hd.navy)),
            ]),
          ),
        ),
    ]);
  }

  List<Widget> _body() {
    if (!loaded) return const [SizedBox(height: 80), Center(child: CircularProgressIndicator())];
    return [
      if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: kRed))),
      const HdSection('Your Learning Dashboard', top: 10),
      _stats(),
      const SizedBox(height: 12),
      _upcoming(),
      HdSection('Quick Actions', action: 'Explore All', onAction: () => go(context, const ExploreAllScreen())),
      _quickActions(),
      HdSection('My Courses', action: 'View All', onAction: () => widget.onGoTab(1)),
      _courses(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Hd.bgTop, Hd.bgBottom])),
      child: RefreshIndicator(
        onRefresh: load,
        edgeOffset: 40,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            HdHeader(
              greeting: '${_greet()}, Student! 👋',
              name: _name,
              initials: _initials,
              badge: unread,
              onBell: () => go(context, const NotificationsScreen()),
              onAvatar: () => widget.onGoTab(4),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: _body())),
          ],
        ),
      ),
    );
  }
}

/// Every screen in one place (opened from "Explore All").
class ExploreAllScreen extends StatelessWidget {
  const ExploreAllScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final shortcuts = <(String, IconData, Color, Widget Function())>[
      ('Tests', Icons.quiz_outlined, AppColors.tealDark, () => const TestsScreen()),
      ('Assignments', Icons.assignment_outlined, kBlue, () => const AssignmentsScreen()),
      ('Practice', Icons.psychology_outlined, kPurple, () => const PracticeDoubtScreen()),
      ('Coding', Icons.code, kOrange, () => const CodingPlaygroundScreen()),
      ('Projects', Icons.rocket_launch_outlined, kBlue, () => const ProjectsScreen()),
      ('Portfolio', Icons.badge_outlined, AppColors.tealDark, () => const PortfolioScreen()),
      ('Notes', Icons.sticky_note_2_outlined, kOrange, () => const NotesScreen()),
      ('Materials', Icons.folder_open, kRed, () => const MaterialsScreen()),
      ('Recordings', Icons.play_circle_outline, kPurple, () => const RecordingsScreen()),
      ('Attendance', Icons.fact_check_outlined, AppColors.tealDark, () => const AttendanceScreen()),
      ('Calendar', Icons.calendar_month_outlined, kBlue, () => const CalendarScreen()),
      ('Community', Icons.forum_outlined, kBlue, () => const CommunityFeedScreen()),
      ('Leaderboard', Icons.leaderboard_outlined, kOrange, () => const LeaderboardScreen()),
      ('Notifications', Icons.notifications_none, kRed, () => const NotificationsScreen()),
      ('Bookmarks', Icons.bookmark_border, kPurple, () => const BookmarksScreen()),
      ('Wishlist', Icons.favorite_border, kRed, () => const WishlistScreen()),
      ('Categories', Icons.grid_view_rounded, AppColors.tealDark, () => const CategoriesScreen()),
      ('Resume', Icons.description_outlined, kBlue, () => const ResumeBuilderScreen()),
      ('Jobs', Icons.work_outline, kOrange, () => const JobListingsScreen()),
      ('Help', Icons.help_outline, AppColors.tealDark, () => const HelpSupportScreen()),
    ];
    return Pg(
      'Explore',
      body: Lst([
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 8,
          childAspectRatio: 0.85,
          children: [
            for (final s in shortcuts)
              GestureDetector(
                onTap: () => go(context, s.$4()),
                child: Column(children: [IconThumb(s.$2, s.$3, size: 52), const SizedBox(height: 6), Text(s.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))]),
              ),
          ],
        ),
      ]),
    );
  }
}

class ProfileHome extends StatelessWidget {
  const ProfileHome({super.key});
  @override
  Widget build(BuildContext context) {
    final u = auth.user;
    final name = (u?['name'] as String?) ?? 'Student';
    return Pg(
      locale.t('profile'),
      back: false,
      body: Lst([
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: Row(children: [Av(name, r: 28), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)), Text('${u?['email'] ?? ''}', style: const TextStyle(color: AppColors.muted, fontSize: 12))]))]),
        ),
        const SizedBox(height: 12),
        Tile(title: 'My Portfolio', icon: Icons.badge_outlined, onTap: () => go(context, const PortfolioScreen())),
        Tile(title: 'GitHub', sub: 'Connect your account', icon: Icons.code, color: kPurple, onTap: () => go(context, const GitHubScreen())),
        Tile(title: 'Community', icon: Icons.forum_outlined, color: kBlue, onTap: () => go(context, const CommunityFeedScreen())),
        Tile(title: 'Leaderboard', icon: Icons.leaderboard_outlined, color: kOrange, onTap: () => go(context, const LeaderboardScreen())),
        Tile(title: 'Notifications', icon: Icons.notifications_none, color: kRed, onTap: () => go(context, const NotificationsScreen())),
        Tile(title: 'Community Guidelines', icon: Icons.verified_user_outlined, onTap: () => go(context, const GuidelinesScreen())),
        Tile(title: 'Help & Support', icon: Icons.help_outline, color: kBlue, onTap: () => go(context, const HelpSupportScreen())),
        Tile(title: locale.t('switchLang'), icon: Icons.translate, color: kOrange, onTap: locale.toggle),
        Tile(title: locale.t('logout'), icon: Icons.logout, color: kRed, onTap: auth.logout),
      ]),
    );
  }
}
