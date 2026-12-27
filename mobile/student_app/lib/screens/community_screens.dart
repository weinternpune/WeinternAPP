import 'package:flutter/material.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../ui/kit.dart';
import '../widgets/common.dart';
import 'class_screens.dart';
import 'test_screens.dart';

// 71 Community Feed (posts are kept in memory). TODO(prd): community API with moderation
class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});
  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  static const _tabs = ['All', 'Discussions', 'Questions', 'Events'];
  int tab = 0;
  final posts = <Map<String, dynamic>>[
    {'n': 'Rohan Sharma', 'meta': '2h ago • Web Development', 'text': 'Just completed my first project using React! Feeling proud and excited for the next one.\n#Learning #React #WebDev', 'likes': 124, 'replies': 18, 'type': 'Discussions', 'liked': false},
    {'n': 'Priya Singh', 'meta': '4h ago • Data Science', 'text': 'Need advice for machine learning. Python or R? Please share your thoughts!', 'likes': 96, 'replies': 32, 'type': 'Questions', 'liked': false},
  ];

  void _create() {
    final c = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Field(c, 'Share something with the community...', lines: 4),
          PrimaryButton(label: 'Post', onPressed: () {
            if (c.text.trim().isEmpty) return;
            setState(() => posts.insert(0, {'n': (auth.user?['name'] as String?) ?? 'You', 'meta': 'Just now', 'text': c.text.trim(), 'likes': 0, 'replies': 0, 'type': 'Discussions', 'liked': false}));
            Navigator.pop(context);
          }),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = posts.where((p) => tab == 0 || p['type'] == _tabs[tab]).toList();
    return Pg(
      'Community Feed',
      bottom: PrimaryButton(label: '+  Create Post', onPressed: _create),
      body: Column(children: [
        LinkRow([
          ('Forums', Icons.forum_outlined, () => go(context, const ForumsScreen())),
          ('Study Groups', Icons.groups_outlined, () => go(context, const StudyGroupsScreen())),
          ('Peer Mentoring', Icons.people_outline, () => go(context, const PeerMentoringScreen())),
          ('Alumni', Icons.school_outlined, () => go(context, const AlumniScreen())),
          ('Events', Icons.event_outlined, () => go(context, const CommunityEventsScreen())),
          ('Leaderboard', Icons.leaderboard_outlined, () => go(context, const LeaderboardScreen())),
          ('Guidelines', Icons.verified_user_outlined, () => go(context, const GuidelinesScreen())),
        ]),
        const SearchBox(hint: 'Search posts, people, topics...'),
        PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(
          child: Lst([
            for (final p in shown)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Av('${p['n']}'), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${p['n']}', style: const TextStyle(fontWeight: FontWeight.w700)), Text('${p['meta']}', style: const TextStyle(fontSize: 11, color: AppColors.muted))]))]),
                  const SizedBox(height: 8),
                  Text('${p['text']}', style: const TextStyle(height: 1.4)),
                  const SizedBox(height: 8),
                  Row(children: [
                    GestureDetector(onTap: () => setState(() { p['liked'] = !(p['liked'] as bool); p['likes'] = (p['likes'] as int) + (p['liked'] as bool ? 1 : -1); }), child: Row(children: [Icon(p['liked'] == true ? Icons.favorite : Icons.favorite_border, size: 18, color: kRed), const SizedBox(width: 4), Text('${p['likes']}')])),
                    const SizedBox(width: 16),
                    Row(children: [const Icon(Icons.chat_bubble_outline, size: 17, color: AppColors.muted), const SizedBox(width: 4), Text('${p['replies']}')]),
                    const Spacer(),
                    Mini('Reply', () => toast(context, 'Replies coming soon'), outlined: true),
                  ]),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

// 72 Discussion Forums (demo)
class ForumsScreen extends StatefulWidget {
  const ForumsScreen({super.key});
  @override
  State<ForumsScreen> createState() => _ForumsScreenState();
}

class _ForumsScreenState extends State<ForumsScreen> {
  int tab = 0;
  static const _tabs = ['All', 'Academics', 'Projects', 'Career'];
  static const _f = [('Web Development', '2.4k posts • 121 members', 'Academics', kBlue), ('Data Science & ML', '1.8k posts • 98 members', 'Academics', kPurple), ('AI & Machine Learning', '1.5k posts • 82 members', 'Projects', AppColors.tealDark), ('Career Guidance', '1.2k posts • 540 members', 'Career', kOrange), ('General Discussion', '980 posts • 420 members', 'All', kRed)];
  @override
  Widget build(BuildContext context) => Pg(
        'Discussion Forums',
        body: Column(children: [
          PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(child: Lst([for (final f in _f.where((f) => tab == 0 || f.$3 == _tabs[tab] || f.$3 == 'All')) Tile(title: f.$1, sub: f.$2, icon: Icons.forum_outlined, color: f.$4, onTap: () => go(context, const CommunityFeedScreen()))])),
        ]),
      );
}

// 73 Study Groups (local state)
class StudyGroupsScreen extends StatefulWidget {
  const StudyGroupsScreen({super.key});
  @override
  State<StudyGroupsScreen> createState() => _StudyGroupsScreenState();
}

class _StudyGroupsScreenState extends State<StudyGroupsScreen> {
  int tab = 0;
  final joined = <String>{'React Developers'};
  final groups = <(String, String)>[('React Developers', '124 members • Active 2h ago'), ('Data Science Learners', '98 members • Active 4h ago'), ('Python Enthusiasts', '166 members • Active 1h ago'), ('Placement Preparation', '212 members • Active 5h ago')];
  final name = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final list = tab == 0 ? groups.where((g) => joined.contains(g.$1)).toList() : groups;
    return Pg(
      'Study Groups',
      body: Column(children: [
        PillTabs(const ['My Groups', 'Discover', 'Create'], tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(
          child: tab == 2
              ? Lst([Field(name, 'Group name'), PrimaryButton(label: 'Create Group', onPressed: () { if (name.text.trim().isEmpty) return; setState(() { groups.add((name.text.trim(), '1 member • Just now')); joined.add(name.text.trim()); name.clear(); tab = 0; }); })])
              : Lst([for (final g in list) Tile(title: g.$1, sub: g.$2, icon: Icons.groups_outlined, trailing: Mini(joined.contains(g.$1) ? 'Joined' : 'Join', () => setState(() => joined.add(g.$1)), outlined: joined.contains(g.$1)))]),
        ),
      ]),
    );
  }
}

// 74 Peer Mentoring (demo)
class PeerMentoringScreen extends StatefulWidget {
  const PeerMentoringScreen({super.key});
  @override
  State<PeerMentoringScreen> createState() => _PeerMentoringScreenState();
}

class _PeerMentoringScreenState extends State<PeerMentoringScreen> {
  int tab = 0;
  final sent = <String>{};
  static const _m = [('Amit Verma', 'Full Stack Developer'), ('Neha Sharma', 'Data Scientist'), ('Rahul Mehta', 'UI/UX Designer')];
  @override
  Widget build(BuildContext context) => Pg(
        'Peer Mentoring',
        body: Lst([
          const HeroCard(child: Text('Learn from peers\nGrow together', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800))),
          const SizedBox(height: 12),
          PillTabs(const ['Find Mentor', 'Become Mentee'], tab, (i) => setState(() => tab = i)),
          const H('Recommended Mentors'),
          for (final m in _m) Tile(title: m.$1, sub: m.$2, icon: Icons.person_outline, trailing: Mini(sent.contains(m.$1) ? 'Requested' : 'Connect', () => setState(() => sent.add(m.$1)), outlined: sent.contains(m.$1))),
        ]),
      );
}

// 75 Alumni Network (demo)
class AlumniScreen extends StatefulWidget {
  const AlumniScreen({super.key});
  @override
  State<AlumniScreen> createState() => _AlumniScreenState();
}

class _AlumniScreenState extends State<AlumniScreen> {
  int tab = 0;
  static const _a = [('Sneha Patel', 'Software Engineer • TCS', '2021 Batch'), ('Karan Singh', 'Data Analyst • Deloitte', '2020 Batch'), ('Anjali Verma', 'Product Manager • Google', '2019 Batch'), ('Rohit Kumar', 'Full Stack Developer • Amazon', '2018 Batch')];
  @override
  Widget build(BuildContext context) => Pg(
        'Alumni Network',
        body: Column(children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 12), child: HeroCard(child: Text('Connect with 5,000+ WEINTERN Alumni\nBuild your network and explore opportunities.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
          PillTabs(const ['All Alumni', 'By Industry', 'By Batch'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(child: Lst([for (final a in _a) Tile(title: a.$1, sub: '${a.$2}\n${a.$3}', icon: Icons.person_outline, onTap: () => toast(context, 'Profile coming soon'))])),
        ]),
      );
}

// 76 Community Events (demo)
class CommunityEventsScreen extends StatefulWidget {
  const CommunityEventsScreen({super.key});
  @override
  State<CommunityEventsScreen> createState() => _CommunityEventsScreenState();
}

class _CommunityEventsScreenState extends State<CommunityEventsScreen> {
  int tab = 0;
  final reg = <String>{};
  static const _e = [('NOV', '12', 'Tech Talk: Future of AI', 'Online • 5:00 PM - 6:00 PM'), ('NOV', '18', 'Career Guidance Webinar', 'Online • 4:00 PM - 5:00 PM'), ('NOV', '25', 'Hackathon 2026', 'Online • 10:00 AM')];
  @override
  Widget build(BuildContext context) => Pg(
        'Community Events',
        body: Column(children: [
          PillTabs(const ['Upcoming', 'Past'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(
            child: tab == 1
                ? const Center(child: Text('No past events'))
                : Lst([
                    for (final e in _e)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                        child: Column(children: [
                          Row(children: [
                            Container(width: 52, padding: const EdgeInsets.symmetric(vertical: 6), decoration: BoxDecoration(color: AppColors.tint, borderRadius: BorderRadius.circular(10)), child: Column(children: [Text(e.$1, style: const TextStyle(fontSize: 11, color: AppColors.tealDark)), Text(e.$2, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))])),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.$3, style: const TextStyle(fontWeight: FontWeight.w700)), Text(e.$4, style: const TextStyle(fontSize: 12, color: AppColors.muted))])),
                          ]),
                          const SizedBox(height: 10),
                          PrimaryButton(label: reg.contains(e.$3) ? 'Registered' : 'Register', outlined: reg.contains(e.$3), onPressed: () => setState(() => reg.add(e.$3))),
                        ]),
                      ),
                  ]),
          ),
        ]),
      );
}

// 77 Notification Center. LIVE: GET /notifications
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>>? items;
  String? error;
  int tab = 0;
  static const _tabs = ['All', 'Classes', 'Tasks', 'Updates'];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/notifications') as List;
      if (mounted) setState(() { items = r.map((e) => Map<String, dynamic>.from(e as Map)).toList(); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  IconData _icon(String k) => switch (k) {
        'class' => Icons.videocam_outlined,
        'task' => Icons.assignment_outlined,
        'grade' => Icons.grading,
        'enroll' => Icons.school_outlined,
        'internship' => Icons.work_outline,
        _ => Icons.notifications_none,
      };

  bool _show(Map<String, dynamic> n) {
    final k = '${n['kind']}';
    return tab == 0 || (tab == 1 && k == 'class') || (tab == 2 && (k == 'task' || k == 'grade')) || (tab == 3 && k != 'class' && k != 'task' && k != 'grade');
  }

  Future<void> _open(Map<String, dynamic> n) async {
    try { await api.patch('/notifications/${n['id']}/read', {}); } catch (_) {}
    if (mounted) setState(() => n['read'] = true);
    final k = '${n['kind']}';
    if (!mounted) return;
    if (k == 'class') go(context, const LiveClassesScreen());
    if (k == 'task' || k == 'grade') go(context, const AssignmentsScreen());
  }

  @override
  Widget build(BuildContext context) {
    final shown = (items ?? []).where(_show).toList();
    return Pg(
      'Notifications',
      actions: [TextButton(onPressed: () async { try { await api.patch('/notifications/read-all', {}); } catch (_) {} load(); }, child: const Text('Mark all read'))],
      body: Column(children: [
        PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(
          child: RefreshIndicator(
            onRefresh: load,
            child: items == null
                ? ListView(children: [Padding(padding: const EdgeInsets.all(40), child: Center(child: error != null ? Text(error!) : const CircularProgressIndicator()))])
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: shown.isEmpty
                        ? [const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Nothing here yet')))]
                        : [for (final n in shown) Tile(title: '${n['title']}', sub: '${n['body']}\n${fmtDay(DateTime.parse(n['createdAt'] as String).toLocal())} • ${fmtTime(DateTime.parse(n['createdAt'] as String).toLocal())}', icon: _icon('${n['kind']}'), onTap: () => _open(n), trailing: n['read'] == true ? null : Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.teal, shape: BoxShape.circle)))],
                  ),
          ),
        ),
      ]),
    );
  }
}
// 78 Leaderboard (demo)
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  int tab = 0;
  static const _all = [('Sneha Patel', 1250), ('Rohan Sharma', 1120), ('Anjali Verma', 980), ('Karan Mehta', 920), ('Neha Singh', 870), ('Rahul Yadav', 810), ('Pooja Sharma', 760)];
  Widget _pod(int rank, (String, int) u, double h) => Expanded(
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Av(u.$1, r: rank == 1 ? 28 : 22),
          const SizedBox(height: 4),
          Container(height: h, margin: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(color: rank == 1 ? const Color(0xFFFFF1D0) : AppColors.tint, borderRadius: BorderRadius.circular(12)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('$rank', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), Text(u.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)), Text('${u.$2} pts', style: const TextStyle(fontSize: 11, color: AppColors.muted))])),
        ]),
      );
  @override
  Widget build(BuildContext context) {
    final d = tab == 0 ? 0 : (tab == 1 ? 120 : 600); // demo: other periods just add points
    final list = [for (final u in _all) (u.$1, u.$2 + d)];
    return Pg(
      'Leaderboard',
      body: Column(children: [
        PillTabs(const ['Weekly', 'Monthly', 'All Time'], tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 12),
        SizedBox(height: 190, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [_pod(2, list[1], 100), _pod(1, list[0], 130), _pod(3, list[2], 90)]))),
        Expanded(child: Lst([for (var i = 3; i < list.length; i++) Tile(title: list[i].$1, sub: '${list[i].$2} pts', icon: Icons.person_outline, trailing: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800)))])),
      ]),
    );
  }
}

// 79 Community Guidelines
class GuidelinesScreen extends StatelessWidget {
  const GuidelinesScreen({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'Community Guidelines',
        bottom: PrimaryButton(label: 'I Agree', onPressed: () { toast(context, 'Thanks for helping keep the community safe'); Navigator.pop(context); }),
        body: Lst([
          const SizedBox(height: 6),
          const Icon(Icons.verified_user, size: 70, color: AppColors.tealDark),
          const Center(child: Padding(padding: EdgeInsets.all(8), child: Text("Let's Keep Our Community\nSafe & Positive", textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)))),
          const SizedBox(height: 8),
          for (final g in [('Be Respectful', 'No hate, bullying or harassment.'), ('Keep it Relevant', 'Stay on topic and avoid spam.'), ('Protect Privacy', "Don't share personal information."), ('Follow the Rules', 'Report any inappropriate content.')]) Tile(title: g.$1, sub: g.$2, icon: Icons.check_circle_outline),
        ]),
      );
}

// 80 Help & Support (demo)
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'Help & Support',
        body: Lst([
          const HeroCard(child: Text("We're here to help!\nGet quick support for any queries or issues you face.", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
          const SizedBox(height: 12),
          const SearchBox(hint: 'Search for help...'),
          Tile(title: 'FAQs', sub: 'Find answers to common questions', icon: Icons.help_outline, onTap: () => go(context, const FaqScreen())),
          Tile(title: 'Contact Support', sub: 'Talk to our support team', icon: Icons.phone_outlined, color: kBlue, onTap: () => toast(context, 'support@weintern.com')), // TODO(prd): real contact details
          Tile(title: 'Raise a Ticket', sub: 'Report specific issues', icon: Icons.confirmation_number_outlined, color: kOrange, onTap: () => go(context, const RaiseTicketScreen())),
          Tile(title: 'Live Chat', sub: 'Chat with us in real-time', icon: Icons.chat_outlined, color: kPurple, onTap: () => toast(context, 'Live chat coming soon')),
        ]),
      );
}

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'FAQs',
        body: Lst([
          for (final f in [('How do I enroll in a course?', 'Open a course and tap Enroll Now. Paid courses are unlocked after payment is verified.'), ('How do I join a live class?', 'Open Classes and tap Join when the class is live.'), ('Where can I find my certificates?', 'Certificates appear in your Profile once a course is completed.')])
            Card(child: ExpansionTile(title: Text(f.$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)), childrenPadding: const EdgeInsets.all(14), children: [Text(f.$2)])),
        ]),
      );
}

class RaiseTicketScreen extends StatefulWidget {
  const RaiseTicketScreen({super.key});
  @override
  State<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends State<RaiseTicketScreen> {
  final subject = TextEditingController();
  final desc = TextEditingController();
  @override
  Widget build(BuildContext context) => Pg(
        'Raise a Ticket',
        bottom: PrimaryButton(label: 'Submit Ticket', onPressed: () { if (subject.text.trim().isEmpty) return; toast(context, 'Ticket created'); Navigator.pop(context); }), // TODO(prd): POST /support/tickets
        body: Lst([Field(subject, 'Subject'), Field(desc, 'Describe the issue', lines: 5)]),
      );
}
