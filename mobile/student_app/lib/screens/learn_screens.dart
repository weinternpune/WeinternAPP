import 'package:flutter/material.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../ui/kit.dart';
import '../widgets/common.dart';
import 'build_screens.dart';
import 'test_screens.dart';

// ---- Wishlist (kept in memory; TODO(prd): sync with the backend)
final ValueNotifier<Map<String, Map<String, dynamic>>> wishlist = ValueNotifier({});

void toggleWish(Map<String, dynamic> c) {
  final m = Map<String, Map<String, dynamic>>.from(wishlist.value);
  final id = c['id'] as String;
  if (m.containsKey(id)) {
    m.remove(id);
  } else {
    m[id] = c;
  }
  wishlist.value = m;
}

class CourseFilters {
  String type = 'All';
  String? category;
  String? level;
  double maxPrice = 50000;
}

// 22 Course Listing (also the Learn tab). LIVE data: GET /courses
class CourseListingScreen extends StatefulWidget {
  const CourseListingScreen({super.key, this.embedded = false, this.query = ''});
  final bool embedded;
  final String query;
  @override
  State<CourseListingScreen> createState() => _CourseListingScreenState();
}

class _CourseListingScreenState extends State<CourseListingScreen> {
  static const _tabs = ['All', 'Free', 'Paid', 'Subscription'];
  List<Map<String, dynamic>>? all;
  String? error;
  late String q = widget.query;
  int tab = 0;
  CourseFilters f = CourseFilters();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/courses') as List;
      if (mounted) setState(() { all = r.map((e) => Map<String, dynamic>.from(e as Map)).toList(); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  List<Map<String, dynamic>> get _shown {
    final type = tab > 0 ? _tabs[tab] : f.type;
    return (all ?? []).where((c) {
      final price = c['priceInr'] as int;
      if (q.isNotEmpty && !'${c['title']} ${c['category']}'.toLowerCase().contains(q.toLowerCase())) return false;
      if (type == 'Free' && price != 0) return false;
      if (type == 'Paid' && price == 0) return false;
      if (type == 'Subscription') return false;
      if (f.category != null && c['category'] != f.category) return false;
      if (f.level != null && c['level'] != f.level) return false;
      return price <= f.maxPrice;
    }).toList();
  }

  Widget _card(Map<String, dynamic> c) => GestureDetector(
        onTap: () => go(context, CourseDetailsScreen(courseId: c['id'] as String)),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            const IconThumb(Icons.play_circle_outline, AppColors.tealDark, size: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${c['category']}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                Text('${c['title']}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text('${c['level']}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 6),
                Row(children: [
                  Text(c['priceInr'] == 0 ? 'Free' : '₹${c['priceInr']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.tealDark)),
                  const Spacer(),
                  ValueListenableBuilder(
                    valueListenable: wishlist,
                    builder: (_, m, __) => GestureDetector(
                      onTap: () => toggleWish(c),
                      child: Icon(m.containsKey(c['id']) ? Icons.bookmark : Icons.bookmark_border, color: AppColors.teal),
                    ),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final list = _shown;
    return Pg(
      widget.embedded ? 'Learn' : 'Courses',
      back: !widget.embedded,
      actions: [
        IconButton(icon: const Icon(Icons.grid_view_rounded), onPressed: () => go(context, const CategoriesScreen())),
        IconButton(
          icon: const Icon(Icons.tune),
          onPressed: () async {
            final r = await Navigator.of(context).push<CourseFilters>(MaterialPageRoute(builder: (_) => FiltersScreen(initial: f)));
            if (r != null && mounted) setState(() => f = r);
          },
        ),
      ],
      body: Column(children: [
        if (widget.embedded)
          LinkRow([
            ('Notes', Icons.sticky_note_2_outlined, () => go(context, const NotesScreen())),
            ('Bookmarks', Icons.bookmark_border, () => go(context, const BookmarksScreen())),
            ('Materials', Icons.folder_open, () => go(context, const MaterialsScreen())),
            ('Tests', Icons.quiz_outlined, () => go(context, const TestsScreen())),
            ('Assignments', Icons.assignment_outlined, () => go(context, const AssignmentsScreen())),
            ('Practice', Icons.psychology_outlined, () => go(context, const PracticeDoubtScreen())),
            ('Projects', Icons.rocket_launch_outlined, () => go(context, const ProjectsScreen())),
            ('Coding', Icons.code, () => go(context, const CodingPlaygroundScreen())),
            ('Wishlist', Icons.favorite_border, () => go(context, const WishlistScreen())),
          ]),
        SearchBox(hint: 'Search for courses...', onChanged: (v) => setState(() => q = v)),
        PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(
          child: RefreshIndicator(
            onRefresh: load,
            child: all == null
                ? ListView(children: [Padding(padding: const EdgeInsets.all(40), child: Center(child: error != null ? Text(error!) : const CircularProgressIndicator()))])
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: list.isEmpty ? [const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No courses found')))] : list.map(_card).toList(),
                  ),
          ),
        ),
      ]),
    );
  }
}

// 21 Filters
class FiltersScreen extends StatefulWidget {
  const FiltersScreen({super.key, required this.initial});
  final CourseFilters initial;
  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  late final CourseFilters f = CourseFilters()
    ..type = widget.initial.type
    ..category = widget.initial.category
    ..level = widget.initial.level
    ..maxPrice = widget.initial.maxPrice;
  final dur = <String>{};

  Widget _chips(List<String> opts, String? sel, void Function(String) pick) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final o in opts)
          GestureDetector(
            onTap: () => setState(() => pick(o)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: sel == o ? AppColors.teal : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel == o ? AppColors.teal : AppColors.border)),
              child: Text(o, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: sel == o ? Colors.white : AppColors.navy)),
            ),
          ),
      ]);

  @override
  Widget build(BuildContext context) => Pg(
        'Filters',
        actions: [
          TextButton(
            onPressed: () => setState(() {
              f.type = 'All';
              f.category = null;
              f.level = null;
              f.maxPrice = 50000;
              dur.clear();
            }),
            child: const Text('Reset'),
          ),
        ],
        bottom: PrimaryButton(label: 'Apply Filters', onPressed: () => Navigator.pop(context, f)),
        body: Lst([
          const H('Course Type'),
          _chips(['All', 'Free', 'Paid', 'Subscription'], f.type, (v) => f.type = v),
          const H('Category'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: DropdownButton<String>(
              value: f.category,
              isExpanded: true,
              underline: const SizedBox(),
              hint: const Text('All Categories'),
              items: [for (final c in ['Web', 'Design', 'Cloud']) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => f.category = v),
            ),
          ),
          const H('Level'),
          _chips(['Beginner', 'Intermediate', 'Advanced'], f.level, (v) => f.level = f.level == v ? null : v),
          const H('Duration'),
          Wrap(spacing: 8, children: [
            for (final d in ['1 - 4 weeks', '1 - 3 months', '3 - 6 months', '6+ months'])
              FilterChip(label: Text(d), selected: dur.contains(d), onSelected: (s) => setState(() => s ? dur.add(d) : dur.remove(d))), // TODO(prd): duration is not stored yet
          ]),
          const H('Price Range'),
          Slider(value: f.maxPrice, min: 0, max: 50000, divisions: 50, activeColor: AppColors.teal, label: '₹${f.maxPrice.round()}', onChanged: (v) => setState(() => f.maxPrice = v)),
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('₹0'), Text('₹50,000+')]),
        ]),
      );
}

// 23 Course Details. LIVE: GET /courses/:id, POST /courses/:id/enroll
class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({super.key, required this.courseId});
  final String courseId;
  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  Map<String, dynamic>? c;
  String? error;
  int tab = 0;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/courses/${widget.courseId}');
      if (mounted) setState(() => c = Map<String, dynamic>.from(r as Map));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  Future<void> _enroll() async {
    final x = c!;
    if (x['priceInr'] != 0) {
      toast(context, 'Payment flow coming soon'); // TODO(prd): Razorpay -> POST /payments/order + /payments/verify
      return;
    }
    setState(() => busy = true);
    try {
      await api.post('/courses/${widget.courseId}/enroll');
      await load();
      if (mounted) toast(context, 'Enrolled!');
    } catch (e) {
      if (mounted) toast(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _body(Map<String, dynamic> x) {
    final mods = (x['modules'] as List).cast<Map<String, dynamic>>();
    if (tab == 1) {
      return mods.isEmpty
          ? const Padding(padding: EdgeInsets.all(24), child: Text('Curriculum will be added soon.'))
          : Column(children: [for (final m in mods) Card(child: ExpansionTile(title: Text('${m['title']}'), children: [for (final l in (m['lessons'] as List)) ListTile(dense: true, leading: const Icon(Icons.play_circle_outline, size: 18), title: Text('${l['title']}'))]))]);
    }
    if (tab == 2) return const Padding(padding: EdgeInsets.all(24), child: Text('No reviews yet.'));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const H("What you'll learn"),
      Text('${x['description']}', style: const TextStyle(color: AppColors.muted, height: 1.4)),
      const SizedBox(height: 8),
      for (final t in ['Hands-on projects', 'Mentor support', 'Certificate on completion']) Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [const Icon(Icons.check_circle, size: 18, color: AppColors.teal), const SizedBox(width: 8), Text(t)])),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final x = c;
    if (x == null) return Pg('Course', body: Center(child: error != null ? Text(error!) : const CircularProgressIndicator()));
    final enrolled = x['enrolled'] == true;
    return Pg(
      'Course Details',
      actions: [
        ValueListenableBuilder(
          valueListenable: wishlist,
          builder: (_, m, __) => IconButton(
            icon: Icon(m.containsKey(x['id']) ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => toggleWish({'id': x['id'], 'title': x['title'], 'priceInr': x['priceInr'], 'category': 'Course', 'level': ''}),
          ),
        ),
      ],
      bottom: Row(children: [
        Text(x['priceInr'] == 0 ? 'Free' : '₹${x['priceInr']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(width: 16),
        Expanded(child: PrimaryButton(label: enrolled ? 'Continue Learning' : 'Enroll Now', loading: busy, onPressed: enrolled ? () => toast(context, 'Lesson player coming soon') : _enroll)),
      ]),
      body: Lst([
        Container(
          height: 150,
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF12306B), Color(0xFF3F8797)]), borderRadius: BorderRadius.circular(16)),
          child: const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 54)),
        ),
        const SizedBox(height: 12),
        Text('${x['title']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${(x['modules'] as List).length} modules', style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 12),
        PillTabs(const ['Overview', 'Curriculum', 'Reviews'], tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        _body(x),
      ]),
    );
  }
}

// 24 Wishlist
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});
  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Pg(
        'My Wishlist',
        body: ValueListenableBuilder(
          valueListenable: wishlist,
          builder: (_, m, __) => Column(children: [
            PillTabs(['Courses (${m.length})', 'Learning Paths (0)'], tab, (i) => setState(() => tab = i)),
            const SizedBox(height: 8),
            Expanded(
              child: tab == 1 || m.isEmpty
                  ? const Center(child: Text('Nothing saved yet'))
                  : Lst([
                      for (final c in m.values)
                        Tile(
                          title: '${c['title']}',
                          sub: c['priceInr'] == 0 ? 'Free' : '₹${c['priceInr']}',
                          icon: Icons.play_circle_outline,
                          onTap: () => go(context, CourseDetailsScreen(courseId: c['id'] as String)),
                          trailing: GestureDetector(onTap: () => toggleWish(c), child: const Icon(Icons.favorite, color: kRed)),
                        ),
                    ]),
            ),
          ]),
        ),
      );
}

// 25 Course Categories
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  static const _cats = [
    ('Web Development', Icons.language, kBlue),
    ('Data Science', Icons.bar_chart, AppColors.tealDark),
    ('AI/ML', Icons.psychology, kPurple),
    ('Design', Icons.design_services_outlined, kOrange),
    ('Digital Marketing', Icons.campaign_outlined, kRed),
    ('Cloud Computing', Icons.cloud_outlined, kBlue),
    ('DevOps', Icons.settings_suggest_outlined, AppColors.tealDark),
    ('Cyber Security', Icons.shield_outlined, kPurple),
    ('Business & Management', Icons.business_center_outlined, kOrange),
  ];
  @override
  Widget build(BuildContext context) => Pg(
        'Categories',
        body: Lst([
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: [
              for (final c in _cats)
                GestureDetector(
                  onTap: () => go(context, CourseListingScreen(query: c.$1.split(' ').first)),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      IconThumb(c.$2, c.$3),
                      const SizedBox(height: 8),
                      Text(c.$1, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ],
          ),
          const H('Popular Learning Paths', action: 'View All'),
          Tile(title: 'Full Stack Development', sub: 'Beginner • 6 Courses', icon: Icons.layers_outlined, color: AppColors.tealDark, onTap: () => go(context, const LearningPathScreen())),
          Tile(title: 'Data Science', sub: 'Beginner • 5 Courses', icon: Icons.bar_chart, color: kPurple, onTap: () => go(context, const LearningPathScreen())),
        ]),
      );
}

// 26 Learning Path Details (demo content)
class LearningPathScreen extends StatelessWidget {
  const LearningPathScreen({super.key});
  static const _courses = [
    ('1. Web Development Basics', '2 weeks • Free', true),
    ('2. HTML & CSS', '2 weeks • Free', true),
    ('3. JavaScript Essentials', '3 weeks • Paid', false),
    ('4. React.js Development', '4 weeks • Paid', false),
  ];
  @override
  Widget build(BuildContext context) => Pg(
        'Learning Path',
        bottom: PrimaryButton(label: 'Start Learning', onPressed: () => toast(context, 'Opening first course…')),
        body: Lst([
          const HeroCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Full Stack Development\nLearning Path', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text('Become a proficient full stack developer with hands-on projects and real-world skills.', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
            ]),
          ),
          const SizedBox(height: 12),
          const Row(children: [Expanded(child: Stat('6', 'Courses')), SizedBox(width: 8), Expanded(child: Stat('12', 'Weeks')), SizedBox(width: 8), Expanded(child: Stat('Beginner', 'Level'))]),
          const H('Course List', action: 'View All'),
          for (final c in _courses)
            Tile(title: c.$1, sub: c.$2, icon: Icons.shield_outlined, trailing: Icon(c.$3 ? Icons.check_circle : Icons.radio_button_unchecked, color: c.$3 ? AppColors.teal : AppColors.border)),
        ]),
      );
}

// 31 Notes (local, add with +)
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  int tab = 0;
  final notes = <(String, String, String)>[
    ('Python Basics', 'Data Types and Variables', 'Courses'),
    ('Web Development', 'HTML Structure & Tags', 'Courses'),
    ('Data Science', 'Data Visualization Notes', 'Classes'),
    ('Machine Learning', 'Linear Regression', 'Projects'),
  ];
  static const _tabs = ['All', 'Courses', 'Classes', 'Projects'];

  void _add() {
    final t = TextEditingController();
    final b = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Field(t, 'Title'),
          Field(b, 'Note', lines: 3),
          PrimaryButton(
            label: 'Save note',
            onPressed: () {
              if (t.text.trim().isEmpty) return;
              setState(() => notes.insert(0, (t.text.trim(), b.text.trim().isEmpty ? 'No details' : b.text.trim(), 'Courses'))); // TODO(prd): save to backend
              Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = notes.where((n) => tab == 0 || n.$3 == _tabs[tab]).toList();
    return Pg(
      'My Notes',
      actions: [IconButton(icon: const Icon(Icons.add_circle, color: AppColors.teal), onPressed: _add)],
      body: Column(children: [
        PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(child: Lst([for (final n in shown) Tile(title: n.$1, sub: n.$2, icon: Icons.description_outlined, color: [kBlue, kOrange, AppColors.tealDark, kPurple][n.$1.length % 4], trailing: const Icon(Icons.more_vert, color: AppColors.muted))])),
      ]),
    );
  }
}

// 32 Bookmarks (demo)
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});
  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  int tab = 0;
  static const _data = [
    [('Full Stack Web Development', 'Module 2 - HTML & CSS • 25 min'), ('Data Science with Python', 'Module 4 - Data Cleaning • 18 min'), ('AI & Machine Learning', 'Module 1 - Introduction • 16 min')],
    [('React.js Fundamentals', 'Class recording • 1h 25m'), ('JavaScript Advanced', 'Class recording • 1h 46m')],
    [('Python Cheat Sheet.pdf', 'Resource • 2.4 MB'), ('UI/UX Resources.zip', 'Resource • 4.2 MB')],
  ];
  @override
  Widget build(BuildContext context) => Pg(
        'Bookmarks',
        body: Column(children: [
          PillTabs(const ['Courses', 'Classes', 'Resources'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(child: Lst([for (final b in _data[tab]) Tile(title: b.$1, sub: b.$2, icon: Icons.play_circle_outline, trailing: const Icon(Icons.bookmark, color: AppColors.teal))])),
        ]),
      );
}

// 33 Learning Materials (demo)
class MaterialsScreen extends StatefulWidget {
  const MaterialsScreen({super.key});
  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> {
  int tab = 0;
  static const _tabs = ['All', 'PDFs', 'Presentations', 'Links'];
  static const _files = [
    ('Python Programming - Notes.pdf', '2.4 MB • 10 Nov 2026', 'PDFs'),
    ('Web Development - PPT.pptx', '3.1 MB • 09 Nov 2026', 'Presentations'),
    ('Data Science - Cheat Sheet.pdf', '1.8 MB • 08 Nov 2026', 'PDFs'),
    ('UI/UX Design - Resources.zip', '4.2 MB • 05 Nov 2026', 'Links'),
  ];
  @override
  Widget build(BuildContext context) => Pg(
        'Learning Materials',
        body: Column(children: [
          PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(
            child: Lst([
              for (final f in _files.where((f) => tab == 0 || f.$3 == _tabs[tab]))
                Tile(title: f.$1, sub: f.$2, icon: Icons.picture_as_pdf_outlined, color: kRed, trailing: GestureDetector(onTap: () => toast(context, 'Download starts here (TODO: file storage)'), child: const Icon(Icons.download_rounded, color: AppColors.tealDark))),
            ]),
          ),
        ]),
      );
}
