import 'package:flutter/material.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../ui/kit.dart';
import '../widgets/common.dart';
import 'build_screens.dart';
import 'community_screens.dart';

// 61 Internship Opportunities (also the Career tab). LIVE: GET /internships, POST /internships/:id/apply
class InternshipsScreen extends StatefulWidget {
  const InternshipsScreen({super.key, this.embedded = false});
  final bool embedded;
  @override
  State<InternshipsScreen> createState() => _InternshipsScreenState();
}

class _InternshipsScreenState extends State<InternshipsScreen> {
  static const _tabs = ['All', 'Remote', 'On-site', 'Hybrid'];
  List<Map<String, dynamic>>? items;
  String? error;
  int tab = 0;
  String q = '';
  final applied = <String>{};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/internships') as List;
      if (mounted) setState(() { items = r.map((e) => Map<String, dynamic>.from(e as Map)).toList(); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  Future<void> _apply(Map<String, dynamic> i) async {
    try {
      await api.post('/internships/${i['id']}/apply');
      if (mounted) { setState(() => applied.add(i['id'] as String)); toast(context, 'Application submitted'); }
    } catch (e) {
      if (mounted) toast(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = (items ?? []).where((i) => (tab == 0 || '${i['workMode']}'.toLowerCase().replaceAll('-', '') == _tabs[tab].toLowerCase().replaceAll('-', '')) && (q.isEmpty || '${i['title']} ${i['org']}'.toLowerCase().contains(q.toLowerCase()))).toList();
    return Pg(
      widget.embedded ? 'Career' : 'Internship Opportunities',
      back: !widget.embedded,
      body: Column(children: [
        if (widget.embedded)
          LinkRow([
            ('Jobs', Icons.work_outline, () => go(context, const JobListingsScreen())),
            ('Applications', Icons.assignment_turned_in_outlined, () => go(context, const MyApplicationsScreen())),
            ('Resume', Icons.description_outlined, () => go(context, const ResumeBuilderScreen())),
            ('Resume score', Icons.speed, () => go(context, const ResumeAnalyticsScreen())),
            ('Resources', Icons.menu_book_outlined, () => go(context, const CareerResourcesScreen())),
            ('Mentorship', Icons.people_outline, () => go(context, const MentorshipProgramScreen())),
            ('Events', Icons.event_outlined, () => go(context, const CareerEventsScreen())),
            ('Placement', Icons.track_changes, () => go(context, const PlacementSupportScreen())),
            ('Code review', Icons.rate_review_outlined, () => go(context, const CodeReviewScreen())),
            ('Mentor sessions', Icons.video_call_outlined, () => go(context, const MentorSessionsScreen())),
            ('Open source', Icons.source_outlined, () => go(context, const OpenSourceScreen())),
            ('Challenges', Icons.emoji_events_outlined, () => go(context, const CodingChallengesScreen())),
          ]),
        SearchBox(hint: 'Search internships, companies, roles...', onChanged: (v) => setState(() => q = v)),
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
                        ? [const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No internships found')))]
                        : [
                            for (final i in shown)
                              Tile(
                                title: '${i['title']}',
                                sub: '${i['org']} • ${i['workMode']}\n${i['durationWeeks']} weeks',
                                icon: Icons.business_center_outlined,
                                color: kBlue,
                                tags: const ['Internship'],
                                trailing: Mini(applied.contains(i['id']) ? 'Applied' : 'Apply', () => applied.contains(i['id']) ? null : _apply(i), outlined: applied.contains(i['id'])),
                              ),
                          ],
                  ),
          ),
        ),
      ]),
    );
  }
}

// 62 Job Listings (demo)
const _jobs = [
  ('Frontend Developer', 'PixelTech Solutions', 'Pune • Remote', '₹6-10 LPA', 'Full-time'),
  ('Data Analyst', 'InsightData', 'Bengaluru • Hybrid', '₹5-8 LPA', 'Full-time'),
  ('Python Developer', 'CodeWorks', 'Mumbai • Remote', '₹4-7 LPA', 'Part-time'),
];

class JobListingsScreen extends StatefulWidget {
  const JobListingsScreen({super.key});
  @override
  State<JobListingsScreen> createState() => _JobListingsScreenState();
}

class _JobListingsScreenState extends State<JobListingsScreen> {
  int tab = 0;
  static const _tabs = ['All', 'Full-time', 'Part-time', 'Remote'];
  @override
  Widget build(BuildContext context) => Pg(
        'Job Listings',
        body: Column(children: [
          const SearchBox(hint: 'Search jobs, role, company...'),
          PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(
            child: Lst([
              for (final j in _jobs.where((j) => tab == 0 || j.$5 == _tabs[tab] || (tab == 3 && j.$3.contains('Remote'))))
                Tile(title: j.$1, sub: '${j.$2}\n${j.$3} • ${j.$4}', icon: Icons.work_outline, color: AppColors.tealDark, tags: [j.$5], onTap: () => go(context, JobDetailsScreen(job: j))),
            ]),
          ),
        ]),
      );
}

// 63 Job Details
class JobDetailsScreen extends StatefulWidget {
  const JobDetailsScreen({super.key, required this.job});
  final (String, String, String, String, String) job;
  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  bool applied = false;
  @override
  Widget build(BuildContext context) {
    final j = widget.job;
    return Pg(
      'Job Details',
      bottom: PrimaryButton(label: applied ? 'Applied' : 'Apply Now', onPressed: applied ? null : () { setState(() => applied = true); toast(context, 'Application submitted'); }), // TODO(prd): job applications API
      body: Lst([
        Tile(title: j.$1, sub: '${j.$2}\n${j.$3}', icon: Icons.work_outline, color: kBlue, tags: [j.$5]),
        Row(children: [Expanded(child: Stat(j.$4, 'Salary')), const SizedBox(width: 8), const Expanded(child: Stat('0-2 yrs', 'Experience'))]),
        const H('About the Role'),
        const Text('We are looking for a passionate developer to join our growing team and build amazing web applications.', style: TextStyle(color: AppColors.muted, height: 1.4)),
        const H('Key Skills'),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final s in ['React.js', 'JavaScript', 'HTML', 'CSS', 'Git']) Tag(s)]),
        const H('Benefits'),
        const Row(children: [Expanded(child: Stat('Flexible', 'Work Hours')), SizedBox(width: 8), Expanded(child: Stat('Health', 'Insurance')), SizedBox(width: 8), Expanded(child: Stat('Learning', 'Budget'))]),
      ]),
    );
  }
}

// 64 My Applications. LIVE: GET /internships/applications/mine
class MyApplicationsScreen extends StatefulWidget {
  const MyApplicationsScreen({super.key});
  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  List<Map<String, dynamic>>? items;
  String? error;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    api.get('/internships/applications/mine').then((r) {
      if (mounted) setState(() => items = (r as List).map((e) => Map<String, dynamic>.from(e as Map)).toList());
    }).catchError((e) {
      if (mounted) setState(() => error = e.toString());
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = items ?? [];
    bool inv(String s) => s == 'INTERVIEW';
    bool off(String s) => s == 'OFFER_RELEASED' || s == 'OFFER_ACCEPTED' || s == 'SELECTED';
    final shown = all.where((a) => tab == 0 || (tab == 1 ? inv('${a['status']}') : off('${a['status']}'))).toList();
    return Pg(
      'My Applications',
      body: Column(children: [
        PillTabs(['Applied (${all.length})', 'Interview (${all.where((a) => inv('${a['status']}')).length})', 'Offered (${all.where((a) => off('${a['status']}')).length})'], tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(
          child: items == null
              ? Center(child: error != null ? Text(error!) : const CircularProgressIndicator())
              : Lst(shown.isEmpty
                  ? [const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No applications here')))]
                  : [for (final a in shown) Tile(title: '${a['internship']['title']}', sub: '${a['internship']['org']}', icon: Icons.business_center_outlined, color: kBlue, trailing: Tag('${a['status']}'.replaceAll('_', ' ').toLowerCase()))]),
        ),
      ]),
    );
  }
}

// 65 Resume Builder (resumes are kept in memory; PDF export is TODO)
final ValueNotifier<List<String>> resumes = ValueNotifier(['My Resume.pdf']);

class ResumeBuilderScreen extends StatelessWidget {
  const ResumeBuilderScreen({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'Resume Builder',
        body: Lst([
          const SizedBox(height: 10),
          const Icon(Icons.description, size: 80, color: AppColors.teal),
          const Center(child: Padding(padding: EdgeInsets.all(8), child: Text('Build a Professional Resume', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)))),
          const Center(child: Text('Create a standout resume with our easy-to-use builder.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted))),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Create New Resume', onPressed: () => go(context, const ResumeFormScreen())),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Use Template', outlined: true, onPressed: () => toast(context, 'Templates coming soon')),
          const H('Your Resumes'),
          ValueListenableBuilder(valueListenable: resumes, builder: (_, r, __) => Column(children: [for (final n in r) Tile(title: n, sub: 'Updated recently', icon: Icons.picture_as_pdf_outlined, color: kRed, trailing: const Icon(Icons.more_vert, color: AppColors.muted))])),
        ]),
      );
}

class ResumeFormScreen extends StatefulWidget {
  const ResumeFormScreen({super.key});
  @override
  State<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends State<ResumeFormScreen> {
  final name = TextEditingController(text: (auth.user?['name'] as String?) ?? '');
  final summary = TextEditingController();
  final skills = TextEditingController();
  final edu = TextEditingController();
  final proj = TextEditingController();
  @override
  Widget build(BuildContext context) => Pg(
        'Create Resume',
        bottom: PrimaryButton(label: 'Save Resume', onPressed: () { resumes.value = [...resumes.value, '${name.text.trim().isEmpty ? 'My' : name.text.trim()} Resume.pdf']; toast(context, 'Resume saved'); Navigator.pop(context); }), // TODO(prd): store + PDF export
        body: Lst([Field(name, 'Full name'), Field(summary, 'Career summary', lines: 3), Field(skills, 'Skills (comma separated)'), Field(edu, 'Education', lines: 2), Field(proj, 'Projects & experience', lines: 3)]),
      );
}

// 66 Career Resources (demo)
class CareerResourcesScreen extends StatefulWidget {
  const CareerResourcesScreen({super.key});
  @override
  State<CareerResourcesScreen> createState() => _CareerResourcesScreenState();
}

class _CareerResourcesScreenState extends State<CareerResourcesScreen> {
  int tab = 0;
  static const _r = [
    [('Top 10 In-Demand Tech Skills in 2026', 'Career Guide • 5 min read'), ('How to Prepare for Job Interviews', 'Interview Tips • 7 min read'), ('Resume Writing Tips for Freshers', 'Career Guide • 6 min read')],
    [('Roadmap: Full Stack Developer', 'Guide • 12 min read'), ('Roadmap: Data Analyst', 'Guide • 10 min read')],
    [('Cracking Your First Tech Interview', 'Webinar • 45 min')],
  ];
  @override
  Widget build(BuildContext context) => Pg(
        'Career Resources',
        body: Column(children: [
          PillTabs(const ['Articles', 'Guides', 'Webinars'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(child: Lst([for (final r in _r[tab]) Tile(title: r.$1, sub: r.$2, icon: Icons.article_outlined, color: kBlue, onTap: () => toast(context, 'Opening…'))])),
        ]),
      );
}

// 67 Resume Analytics (demo score)
class ResumeAnalyticsScreen extends StatelessWidget {
  const ResumeAnalyticsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final name = (auth.user?['name'] as String?) ?? 'Student';
    return Pg(
      'Resume Analytics',
      bottom: PrimaryButton(label: 'View Suggestions', onPressed: () => toast(context, 'Suggestions coming soon')),
      body: Lst([
        Tile(title: name, sub: 'Full Stack Developer', icon: Icons.person_outline),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: const Row(children: [Ring(85, size: 96), SizedBox(width: 18), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Resume Score', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), Text('Good! Your resume is well optimized.', style: TextStyle(color: AppColors.muted))]))]),
        ),
        const H('Detailed Analysis'),
        for (final r in [('Skills Match', 90), ('Experience', 80), ('Education', 85), ('Formatting', 95)]) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [SizedBox(width: 100, child: Text(r.$1)), Expanded(child: Bar(r.$2 / 100, height: 8)), const SizedBox(width: 8), Text('${r.$2}%')])),
      ]),
    );
  }
}

// 68 Mentorship Program (demo)
class MentorshipProgramScreen extends StatelessWidget {
  const MentorshipProgramScreen({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'Mentorship Program',
        body: Lst([
          HeroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Learn from Industry Experts', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)), const Text('Get personalized guidance from experienced professionals.', style: TextStyle(color: Colors.white70)), const SizedBox(height: 10), Mini('Find a Mentor', () => go(context, const PeerMentoringScreen()), outlined: true)])),
          const H('Featured Mentors'),
          const Tile(title: 'Ankit Verma', sub: 'Senior Software Engineer\nFull Stack Development', icon: Icons.person_outline),
          const Tile(title: 'Priya Nair', sub: 'Data Scientist\nData Science & AI/ML', icon: Icons.person_outline),
        ]),
      );
}

// 69 Career Events (demo, Register toggles)
class CareerEventsScreen extends StatefulWidget {
  const CareerEventsScreen({super.key});
  @override
  State<CareerEventsScreen> createState() => _CareerEventsScreenState();
}

class _CareerEventsScreenState extends State<CareerEventsScreen> {
  int tab = 0;
  final reg = <String>{};
  static const _e = [('Career Growth Webinar', '12 Nov 2026 • 5:00 PM'), ('Resume Building Workshop', '15 Nov 2026 • 4:00 PM'), ('Tech Hiring Fair', '20 Nov 2026 • 10:00 AM'), ('AI & ML Career Meetup', '25 Nov 2026 • 6:00 PM')];
  @override
  Widget build(BuildContext context) => Pg(
        'Career Events',
        body: Column(children: [
          PillTabs(const ['Upcoming', 'Past'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(child: tab == 1 ? const Center(child: Text('No past events')) : Lst([for (final e in _e) Tile(title: e.$1, sub: e.$2, icon: Icons.event, color: AppColors.tealDark, trailing: Mini(reg.contains(e.$1) ? 'Registered' : 'Register', () => setState(() => reg.add(e.$1)), outlined: reg.contains(e.$1)))])),
        ]),
      );
}

// 70 Placement Support
class PlacementSupportScreen extends StatelessWidget {
  const PlacementSupportScreen({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'Placement Support',
        body: Lst([
          const SizedBox(height: 8),
          const Icon(Icons.track_changes, size: 80, color: AppColors.tealDark),
          const Center(child: Padding(padding: EdgeInsets.all(6), child: Text('Your Next Step\nTowards a Better Future', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)))),
          const Center(child: Text('Preparation support from resume building to interviews.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted))),
          const SizedBox(height: 14),
          Tile(title: 'Placement Preparation', sub: 'Resume, Interview, Aptitude', icon: Icons.checklist, onTap: () => go(context, const CareerResourcesScreen())),
          Tile(title: 'Mock Interviews', sub: 'Practice with experts', icon: Icons.mic_none, color: kPurple, onTap: () => go(context, const MentorSessionsScreen())),
          Tile(title: 'Job Alerts', sub: 'Personalized job recommendations', icon: Icons.notifications_none, color: kOrange, onTap: () => go(context, const JobListingsScreen())),
          Tile(title: 'Career Counseling', sub: 'Get guidance from experts', icon: Icons.support_agent, color: kBlue, onTap: () => go(context, const MentorSessionsScreen())),
        ]),
      );
}
