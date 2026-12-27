import 'package:flutter/material.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../ui/kit.dart';
import '../widgets/common.dart';

// 51 Coding Playground. Running code needs an isolated sandbox service (see PRD), so Run explains that for now.
class CodingPlaygroundScreen extends StatefulWidget {
  const CodingPlaygroundScreen({super.key});
  @override
  State<CodingPlaygroundScreen> createState() => _CodingPlaygroundScreenState();
}

class _CodingPlaygroundScreenState extends State<CodingPlaygroundScreen> {
  String lang = 'Python';
  final code = TextEditingController(text: '# Write your code here\nprint("Hello, WeIntern!")\nfor i in range(5):\n    print(i)\n');
  String output = '';

  @override
  Widget build(BuildContext context) => Pg(
        'Coding Playground',
        body: Lst([
          Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
                child: DropdownButton<String>(value: lang, isExpanded: true, underline: const SizedBox(), items: [for (final l in ['Python', 'JavaScript', 'Java', 'C++']) DropdownMenuItem(value: l, child: Text(l))], onChanged: (v) => setState(() => lang = v ?? lang)),
              ),
            ),
            const SizedBox(width: 10),
            Mini('Change', () => toast(context, 'More languages soon'), outlined: true),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF0F1F2E), borderRadius: BorderRadius.circular(14)),
            child: TextField(controller: code, maxLines: 9, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFD6E4F0), fontSize: 13), decoration: const InputDecoration(border: InputBorder.none, isDense: true)),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: PrimaryButton(label: 'Run', onPressed: () => setState(() => output = 'Code execution is not connected yet.\nIt will run in an isolated sandbox (CPU, memory, time and network limits).'))), // TODO(prd): POST /code/run
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(label: 'Clear', outlined: true, onPressed: () => setState(() { code.clear(); output = ''; }))),
          ]),
          const H('Output'),
          Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)), child: Text(output.isEmpty ? 'Output appears here' : output, style: const TextStyle(fontFamily: 'monospace', fontSize: 13))),
        ]),
      );
}

// 52 Projects (demo)
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  int tab = 0;
  static const _p = [
    ('Student Management System', 'Python • Beginner', 'In Progress', 0.7, true),
    ('E-Commerce Website', 'HTML/CSS/JS • Intermediate', 'Not Started', 0.0, true),
    ('Data Analysis Dashboard', 'Python • Intermediate', 'Completed', 1.0, true),
    ('Weather App', 'Flutter • Beginner', 'Not Started', 0.0, false),
  ];
  @override
  Widget build(BuildContext context) => Pg(
        'Projects',
        body: Column(children: [
          PillTabs(const ['My Projects', 'All Projects'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(
            child: Lst([
              for (final p in _p.where((p) => tab == 1 || p.$5))
                GestureDetector(
                  onTap: () => go(context, ProjectDetailsScreen(title: p.$1, meta: p.$2)),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                    child: Row(children: [
                      const IconThumb(Icons.folder_special_outlined, kBlue),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700))), Tag(p.$3, bg: p.$3 == 'Completed' ? kMint : (p.$3 == 'In Progress' ? const Color(0xFFFFEFD5) : AppColors.tint), fg: p.$3 == 'Completed' ? kMintText : (p.$3 == 'In Progress' ? const Color(0xFF9A5B00) : AppColors.muted))]), Text(p.$2, style: const TextStyle(fontSize: 12, color: AppColors.muted)), const SizedBox(height: 6), Row(children: [Expanded(child: Bar(p.$4)), const SizedBox(width: 8), Text('${(p.$4 * 100).round()}%', style: const TextStyle(fontSize: 11))])])),
                    ]),
                  ),
                ),
            ]),
          ),
        ]),
      );
}

// 53 Project Details
class ProjectDetailsScreen extends StatelessWidget {
  const ProjectDetailsScreen({super.key, required this.title, required this.meta});
  final String title;
  final String meta;
  @override
  Widget build(BuildContext context) => Pg(
        'Project Details',
        bottom: Column(mainAxisSize: MainAxisSize.min, children: [
          PrimaryButton(label: 'Start Project', onPressed: () => go(context, SubmitProjectScreen(title: title))),
          const SizedBox(height: 8),
          PrimaryButton(label: 'View Resources', outlined: true, onPressed: () => toast(context, 'Resources coming soon')),
        ]),
        body: Lst([
          Container(height: 150, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF12306B), Color(0xFF3F8797)]), borderRadius: BorderRadius.circular(16)), child: const Center(child: Icon(Icons.computer, color: Colors.white, size: 54))),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Wrap(spacing: 6, children: [for (final t in meta.split(' • ')) Tag(t), const Tag('4 weeks')]),
          const SizedBox(height: 10),
          const Text('Build a simple system with CRUD operations using a database and a clean UI.', style: TextStyle(color: AppColors.muted, height: 1.4)),
          const H("What you'll learn"),
          for (final t in ['Language basics', 'Database integration', 'CRUD operations', 'Project deployment']) Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [const Icon(Icons.check, size: 18, color: AppColors.teal), const SizedBox(width: 8), Text(t)])),
        ]),
      );
}

// 54 Project Submission (4 steps)
class SubmitProjectScreen extends StatefulWidget {
  const SubmitProjectScreen({super.key, required this.title});
  final String title;
  @override
  State<SubmitProjectScreen> createState() => _SubmitProjectScreenState();
}

class _SubmitProjectScreenState extends State<SubmitProjectScreen> {
  int step = 0;
  final repo = TextEditingController();
  final demo = TextEditingController();
  final desc = TextEditingController();
  static const _labels = ['Code', 'Demo', 'Details', 'Submit'];

  Widget _stepBody() {
    switch (step) {
      case 0:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const H('Upload Project Files'),
          GestureDetector(onTap: () => toast(context, 'File upload coming soon. Share a repository link for now.'), child: Container(padding: const EdgeInsets.all(26), width: double.infinity, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.teal)), child: const Column(children: [Icon(Icons.cloud_upload_outlined, color: AppColors.teal, size: 34), Text('Drag & drop files here'), Text('Supported: .zip, .rar, .7z (Max 50MB)', style: TextStyle(fontSize: 11, color: AppColors.muted))]))),
          const H('Repository link'),
          Field(repo, 'https://github.com/you/project', type: TextInputType.url),
        ]);
      case 1:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const H('Demo / deployment link'), Field(demo, 'https://your-demo.com', type: TextInputType.url)]);
      case 2:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const H('Project Description'), Field(desc, 'Describe your project, features and logic...', lines: 5, maxLength: 500)]);
      default:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const H('Review'), Tile(title: widget.title, sub: 'Repo: ${repo.text.isEmpty ? '-' : repo.text}\nDemo: ${demo.text.isEmpty ? '-' : demo.text}', icon: Icons.fact_check_outlined)]);
    }
  }

  @override
  Widget build(BuildContext context) => Pg(
        'Submit Project',
        bottom: PrimaryButton(label: step == 3 ? 'Submit' : 'Next', onPressed: () { if (step < 3) { setState(() => step++); } else { toast(context, 'Project submitted for review'); Navigator.pop(context); } }), // TODO(prd): POST project submission
        body: Lst([
          Row(children: [for (var i = 0; i < 4; i++) Expanded(child: Column(children: [CircleAvatar(radius: 14, backgroundColor: i <= step ? AppColors.teal : AppColors.tint, child: Text('${i + 1}', style: TextStyle(fontSize: 12, color: i <= step ? Colors.white : AppColors.muted))), const SizedBox(height: 4), Text(_labels[i], style: const TextStyle(fontSize: 11))]))]),
          _stepBody(),
        ]),
      );
}

// 55 GitHub Integration
class GitHubScreen extends StatelessWidget {
  const GitHubScreen({super.key});
  @override
  Widget build(BuildContext context) => Pg(
        'GitHub Integration',
        body: Lst([
          const SizedBox(height: 20),
          const Icon(Icons.code, size: 72),
          const Center(child: Padding(padding: EdgeInsets.all(8), child: Text('Connect Your GitHub Account', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)))),
          const Center(child: Text('Sync your repositories and showcase your coding profile.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted))),
          const SizedBox(height: 20),
          GestureDetector(onTap: () => toast(context, 'GitHub sign-in coming soon'), child: Container(padding: const EdgeInsets.symmetric(vertical: 14), decoration: BoxDecoration(color: const Color(0xFF16202B), borderRadius: BorderRadius.circular(12)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.code, color: Colors.white), SizedBox(width: 8), Text('Connect with GitHub', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))]))), // TODO(prd): GitHub OAuth
          const SizedBox(height: 18),
          for (final t in ['Track your commits', 'Showcase your projects', 'Build your portfolio']) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [const Icon(Icons.check_circle_outline, color: AppColors.teal, size: 20), const SizedBox(width: 10), Text(t)])),
        ]),
      );
}

// 56 Portfolio
class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});
  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final name = (auth.user?['name'] as String?) ?? 'Student';
    return Pg(
      'My Portfolio',
      body: Column(children: [
        PillTabs(const ['Overview', 'Projects', 'Skills', 'Certificates'], tab, (i) => setState(() => tab = i)),
        Expanded(
          child: Lst([
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)), child: Row(children: [Av(name, r: 30), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)), const Text('Full Stack Developer', style: TextStyle(color: AppColors.muted)), const Text('Building solutions for a better tomorrow', style: TextStyle(fontSize: 11, color: AppColors.muted))]))])),
            const SizedBox(height: 12),
            const Row(children: [Expanded(child: Stat('3', 'Projects')), SizedBox(width: 8), Expanded(child: Stat('5', 'Skills')), SizedBox(width: 8), Expanded(child: Stat('2', 'Certificates'))]),
            H('Featured Projects', action: 'View All', onAction: () => go(context, const ProjectsScreen())),
            const Tile(title: 'Student Management System', sub: 'Python • 70%', icon: Icons.folder_special_outlined, color: kBlue),
            const Tile(title: 'Portfolio Website', sub: 'HTML/CSS/JS • 100%', icon: Icons.web, color: AppColors.tealDark),
            Tile(title: 'Connect GitHub', sub: 'Show your commits here', icon: Icons.code, onTap: () => go(context, const GitHubScreen())),
          ]),
        ),
      ]),
    );
  }
}

// 57 Open Source (demo)
class OpenSourceScreen extends StatefulWidget {
  const OpenSourceScreen({super.key});
  @override
  State<OpenSourceScreen> createState() => _OpenSourceScreenState();
}

class _OpenSourceScreenState extends State<OpenSourceScreen> {
  int tab = 0;
  final mine = <String>{};
  static const _repos = [('learn-python', 'Beginner-friendly Python tutorials'), ('web-dev-projects', 'Full web development projects'), ('data-science-notes', 'Data science resources')];
  @override
  Widget build(BuildContext context) => Pg(
        'Open Source',
        body: Column(children: [
          PillTabs(const ['Available', 'My Contributions'], tab, (i) => setState(() => tab = i)),
          Expanded(
            child: Lst([
              if (tab == 0) const HeroCard(child: Text('Contribute to Open Source\nBuild real-world skills and grow your developer profile.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
              if (tab == 0) const SizedBox(height: 12),
              for (final r in _repos.where((r) => tab == 0 || mine.contains(r.$1)))
                Tile(title: r.$1, sub: r.$2, icon: Icons.source_outlined, tags: const ['Beginner'], trailing: Mini(mine.contains(r.$1) ? 'Joined' : 'Contribute', () => setState(() => mine.add(r.$1)))),
              if (tab == 1 && mine.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('No contributions yet'))),
            ]),
          ),
        ]),
      );
}

// 58 Code Review (demo)
class CodeReviewScreen extends StatefulWidget {
  const CodeReviewScreen({super.key});
  @override
  State<CodeReviewScreen> createState() => _CodeReviewScreenState();
}

class _CodeReviewScreenState extends State<CodeReviewScreen> {
  int tab = 0;
  final done = <String>{};
  static const _r = [('Student Management System', 'By: Amit Verma', 'Submitted: 2 days ago'), ('Portfolio Website', 'By: Neha Singh', 'Submitted: 3 days ago'), ('Weather App', 'By: Raj Patel', 'Submitted: 5 days ago')];
  @override
  Widget build(BuildContext context) {
    final pending = _r.where((r) => !done.contains(r.$1)).toList();
    final reviewed = _r.where((r) => done.contains(r.$1)).toList();
    final shown = tab == 0 ? pending : (tab == 1 ? reviewed : _r);
    return Pg(
      'Code Review',
      body: Column(children: [
        PillTabs(['Pending (${pending.length})', 'Reviewed', 'All'], tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(child: Lst([for (final r in shown) Tile(title: r.$1, sub: '${r.$2}\n${r.$3}', icon: Icons.code, trailing: done.contains(r.$1) ? const Tag('Reviewed', bg: kMint, fg: kMintText) : Mini('Review', () => setState(() => done.add(r.$1))))])),
      ]),
    );
  }
}

// 59 Mentor Sessions (demo)
class MentorSessionsScreen extends StatefulWidget {
  const MentorSessionsScreen({super.key});
  @override
  State<MentorSessionsScreen> createState() => _MentorSessionsScreenState();
}

class _MentorSessionsScreenState extends State<MentorSessionsScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Pg(
        'Mentor Sessions',
        body: Lst([
          HeroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('1:1 Mentor Session', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)), const Text('Get expert guidance and career advice.', style: TextStyle(color: Colors.white70)), const SizedBox(height: 10), Mini('Book a Session', () => toast(context, 'Booking opens soon'), outlined: true)])),
          const SizedBox(height: 12),
          PillTabs(const ['Upcoming', 'Past'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 10),
          if (tab == 0) ...[
            Tile(title: 'Web Development Guidance', sub: 'With: Rahul Mehta\n12 Nov 2026 • 11:00 AM', icon: Icons.person_outline, trailing: Mini('View', () => toast(context, 'Session details'), outlined: true)),
            Tile(title: 'Career Guidance', sub: 'With: Priya Sharma\n15 Nov 2026 • 04:00 PM', icon: Icons.person_outline, trailing: Mini('View', () => toast(context, 'Session details'), outlined: true)),
          ] else
            const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('No past sessions'))),
        ]),
      );
}

// 60 Coding Challenges (demo)
class CodingChallengesScreen extends StatefulWidget {
  const CodingChallengesScreen({super.key});
  @override
  State<CodingChallengesScreen> createState() => _CodingChallengesScreenState();
}

class _CodingChallengesScreenState extends State<CodingChallengesScreen> {
  int tab = 0;
  static const _tabs = ['All', 'Beginner', 'Intermediate', 'Advanced'];
  static const _c = [('Two Sum', 'Beginner', '1.2k solved'), ('Reverse a String', 'Beginner', '980 solved'), ('Palindrome Check', 'Intermediate', '640 solved'), ('Longest Substring', 'Intermediate', '520 solved'), ('Binary Search', 'Advanced', '310 solved')];
  @override
  Widget build(BuildContext context) => Pg(
        'Coding Challenges',
        body: Column(children: [
          PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(child: Lst([for (final c in _c.where((c) => tab == 0 || c.$2 == _tabs[tab])) Tile(title: c.$1, sub: '${c.$2} • ${c.$3}', icon: Icons.integration_instructions_outlined, color: c.$2 == 'Beginner' ? AppColors.teal : (c.$2 == 'Intermediate' ? kOrange : kRed), trailing: Mini('Solve', () => go(context, const CodingPlaygroundScreen())))])),
        ]),
      );
}
