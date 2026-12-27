import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'home_design.dart';
import 'mk.dart';
import 'screens_batches.dart';
import 'screens_classes.dart';
import 'screens_profile.dart';
import 'services.dart';

/// Mentor home, built to match the reference image.
/// Tab indexes for onGoTab: 1 = My Batches, 2 = Classes, 3 = Tasks, 4 = Profile.
class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key, required this.onGoTab, this.executive = false});
  final void Function(int) onGoTab;
  final bool executive; // screen 08 "Executive Home": same data, compact layout
  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  Map<String, dynamic>? d;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/teaching/mentor/dashboard');
      if (mounted) setState(() { d = Map<String, dynamic>.from(r as Map); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  // ---- helpers
  String get _name => (auth.user?['name'] as String?) ?? 'Mentor';
  String get _initials => _name.trim().split(RegExp(r'\s+')).take(2).map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();
  int get _pending => (d?['pendingTasks'] as int?) ?? 0;

  String _greet() {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  static String _time(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour >= 12 ? 'PM' : 'AM'}';
  }

  static String _day(DateTime t) {
    final now = DateTime.now();
    final diff = DateTime(t.year, t.month, t.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${t.day} ${m[t.month - 1]}';
  }

  static String _abbr(String title) {
    final w = title.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (w.isEmpty) return '?';
    if (w.length == 1) return w[0].substring(0, w[0].length < 4 ? w[0].length : 4).toUpperCase();
    return w.take(4).map((s) => s[0].toUpperCase()).join();
  }

  void _join(Map<String, dynamic> u) {
    // TODO(prd): open the live-class provider (Zoom/Meet SDK or url_launcher)
    mkGo(context, LiveClassroomScreen(session: u));
  }

  // ---- sections
  Widget _stats() {
    final x = d!;
    Widget card(IconData i, Color c, Color t, String key, String label, int tab) =>
        Expanded(child: HdStatCard(icon: i, color: c, tint: t, value: '${x[key]}', label: label, onTap: () => widget.onGoTab(tab)));
    return Column(children: [
      Row(children: [
        card(Icons.groups_rounded, const Color(0xFF033288), const Color(0xFFE6EDFA), 'activeBatches', 'Active Batches', 1),
        const SizedBox(width: 10),
        card(Icons.school_rounded, const Color(0xFF038676), const Color(0xFFDDF6F4), 'totalStudents', 'Total Students', 1),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        card(Icons.calendar_month_rounded, const Color(0xFFFBB726), const Color(0xFFFCEDCC), 'classesToday', 'Classes Today', 2),
        const SizedBox(width: 10),
        card(Icons.assignment_turned_in_rounded, const Color(0xFF4B2FB8), const Color(0xFFEDDEFB), 'pendingTasks', 'Pending Tasks', 3),
      ]),
    ]);
  }

  Widget _upcoming() {
    final u = d!['upcoming'] as Map<String, dynamic>?;
    return HdUpcoming(
      onViewAll: () => widget.onGoTab(2),
      child: u == null ? const Padding(padding: EdgeInsets.all(14), child: Text('No upcoming classes yet.', style: TextStyle(color: Hd.muted))) : _upcomingBody(u),
    );
  }

  Widget _upcomingBody(Map<String, dynamic> u) {
    final st = DateTime.parse(u['startsAt'] as String).toLocal();
    final en = DateTime.parse(u['endsAt'] as String).toLocal();
    final course = (u['courseTitle'] as String?) ?? '';
    final isReact = '$course ${u['topic']}'.toLowerCase().contains('react');
    final wide = MediaQuery.of(context).size.width >= 380 && !widget.executive;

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
          Text(_day(st), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Hd.label)),
          const SizedBox(width: 7),
          Container(width: 1, height: 13, color: Hd.border),
          const SizedBox(width: 7),
          const Icon(Icons.access_time, size: 13, color: Hd.ink),
          const SizedBox(width: 4),
          Text('${_time(st)} – ${_time(en)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Hd.label)),
        ]),
      ),
      const SizedBox(height: 5),
      Row(children: [
        const Icon(Icons.groups_rounded, size: 14, color: Hd.ink),
        const SizedBox(width: 4),
        Text('${u['students']} Students', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Hd.label)),
      ]),
    ]);

    final join = HdJoinButton(label: 'Join Class', width: wide ? 100 : double.infinity, height: wide ? 34 : 40, onTap: () => _join(u));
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
      ('Schedule\nClass', Icons.edit_calendar_rounded, const Color(0xFFD6EBFE), const Color(0xFF022089), () => mkGo(context, const ScheduleClassScreen())),
      ('Mark\nAttendance', Icons.assignment_turned_in_rounded, const Color(0xFFD3F4ED), const Color(0xFF04544D), () => widget.onGoTab(2)),
      ('My Batches', Icons.groups_rounded, const Color(0xFFFEEECD), const Color(0xFF280B00), () => widget.onGoTab(1)),
      ('View Tasks', Icons.checklist_rounded, const Color(0xFFE6D4FC), const Color(0xFF21015E), () => widget.onGoTab(3)),
    ];
    return Row(children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(child: HdQuickTile(label: items[i].$1, icon: items[i].$2, bg: items[i].$3, fg: items[i].$4, onTap: items[i].$5)),
      ],
    ]);
  }

  Widget _batches() {
    final list = (d!['batches'] as List).cast<Map<String, dynamic>>();
    if (list.isEmpty) return const Padding(padding: EdgeInsets.all(8), child: Text('No batches assigned yet.', style: TextStyle(color: Hd.muted)));
    return Column(children: [
      for (final b in list.take(3))
        GestureDetector(
          onTap: () => mkGo(context, BatchDetailsScreen(batch: b, index: list.indexOf(b))),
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
                  Text(_abbr('${b['title']}'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 3),
                  Container(width: 26, height: 2.5, color: Hd.amber),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${b['title']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Hd.ink)),
                  const SizedBox(height: 3),
                  Row(children: [
                    const Icon(Icons.groups_rounded, size: 14, color: Hd.ink),
                    const SizedBox(width: 5),
                    Text('${b['students']} Students', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: Hd.label)),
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
    if (error != null) {
      return [
        const SizedBox(height: 30),
        Center(child: Text(error!, textAlign: TextAlign.center)),
        const SizedBox(height: 12),
        Center(child: FilledButton(onPressed: load, child: const Text('Try again'))),
      ];
    }
    if (d == null) return const [SizedBox(height: 80), Center(child: CircularProgressIndicator())];
    return [
      const HdSection('Your Teaching Dashboard', top: 10),
      _stats(),
      const SizedBox(height: 12),
      _upcoming(),
      HdSection('Quick Actions', action: 'Explore All', onAction: () => mkGo(context, const ExecutiveHomeScreen())),
      _quickActions(),
      HdSection('My Batches', action: 'View All', onAction: () => widget.onGoTab(1)),
      _batches(),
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
              greeting: '${_greet()}, Mentor! 👋',
              name: _name,
              initials: _initials,
              badge: _pending,
              onBell: () => mkGo(context, const NotificationsScreen()),
              onAvatar: () => widget.onGoTab(4),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: _body())),
          ],
        ),
      ),
    );
  }
}
