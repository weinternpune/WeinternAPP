import 'package:flutter/material.dart';
import '../app/theme.dart';

const kBg = Color(0xFFF5F9FB);
const kMint = Color(0xFFDDF3EA);
const kMintText = Color(0xFF2E8B6A);
const kOrange = Color(0xFFF4A94E);
const kRed = Color(0xFFE05A5A);
const kBlue = Color(0xFF4F7CE0);
const kPurple = Color(0xFF7A5AF8);

void go(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

void toast(BuildContext c, String m) {
  final s = ScaffoldMessenger.of(c);
  s.hideCurrentSnackBar();
  s.showSnackBar(SnackBar(content: Text(m)));
}

String fmtTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour >= 12 ? 'PM' : 'AM'}';
}

String fmtDay(DateTime t) {
  final n = DateTime.now();
  final d = DateTime(t.year, t.month, t.day).difference(DateTime(n.year, n.month, n.day)).inDays;
  if (d == 0) return 'Today';
  if (d == 1) return 'Tomorrow';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${t.day} ${m[t.month - 1]}';
}

/// Page frame: back arrow + title, optional fixed bottom button.
class Pg extends StatelessWidget {
  const Pg(this.title, {super.key, required this.body, this.actions, this.bottom, this.back = true});
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? bottom;
  final bool back;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: kBg,
          automaticallyImplyLeading: back,
          title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          actions: actions,
        ),
        body: SafeArea(top: false, child: body),
        bottomNavigationBar: bottom == null ? null : SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: bottom)),
      );
}

class Lst extends StatelessWidget {
  const Lst(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: children);
}

class IconThumb extends StatelessWidget {
  const IconThumb(this.icon, this.color, {super.key, this.size = 46});
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color.withAlpha(46), color.withAlpha(110)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      );
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.bg = AppColors.tint, this.fg = AppColors.tealDark});
  final String text;
  final Color bg;
  final Color fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(fontSize: 10.5, color: fg, fontWeight: FontWeight.w600)),
      );
}

class Tile extends StatelessWidget {
  const Tile({super.key, required this.title, this.sub, this.icon = Icons.article_outlined, this.color = AppColors.teal, this.trailing, this.onTap, this.tags = const []});
  final String title;
  final String? sub;
  final IconData icon;
  final Color color;
  final Widget? trailing;
  final VoidCallback? onTap;
  final List<String> tags;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            IconThumb(icon, color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                if (sub != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(sub!, style: const TextStyle(fontSize: 12, color: AppColors.muted, height: 1.35))),
                if (tags.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Wrap(spacing: 6, runSpacing: 4, children: [for (final t in tags) Tag(t)])),
              ]),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!] else if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.muted),
          ]),
        ),
      );
}

class Mini extends StatelessWidget {
  const Mini(this.label, this.onTap, {super.key, this.outlined = false});
  final String label;
  final VoidCallback onTap;
  final bool outlined;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(color: outlined ? Colors.white : AppColors.teal, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.teal)),
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: outlined ? AppColors.tealDark : Colors.white)),
        ),
      );
}

class H extends StatelessWidget {
  const H(this.t, {super.key, this.action, this.onAction});
  final String t;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Row(children: [
          Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const Spacer(),
          if (action != null) GestureDetector(onTap: onAction, child: Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.tealDark))),
        ]),
      );
}

class Bar extends StatelessWidget {
  const Bar(this.value, {super.key, this.height = 6});
  final double value;
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(value: value, minHeight: height, backgroundColor: AppColors.tint, color: AppColors.teal),
      );
}

class Ring extends StatelessWidget {
  const Ring(this.pct, {super.key, this.size = 92, this.label});
  final double pct;
  final double size;
  final String? label;
  @override
  Widget build(BuildContext context) => Stack(alignment: Alignment.center, children: [
        SizedBox(width: size, height: size, child: CircularProgressIndicator(value: pct / 100, strokeWidth: 9, backgroundColor: AppColors.tint, color: AppColors.teal)),
        Text(label ?? '${pct.round()}%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      ]);
}

class Stat extends StatelessWidget {
  const Stat(this.value, this.label, {super.key, this.color = AppColors.tealDark});
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
        child: Column(children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        ]),
      );
}

class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF3F8797), Color(0xFF5B9FAE)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );
}

class Av extends StatelessWidget {
  const Av(this.name, {super.key, this.r = 18});
  final String name;
  final double r;
  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: r,
        backgroundColor: AppColors.tint,
        child: Text(name.isEmpty ? '?' : name[0].toUpperCase(), style: TextStyle(color: AppColors.tealDark, fontWeight: FontWeight.w800, fontSize: r * 0.9)),
      );
}

class PillTabs extends StatelessWidget {
  const PillTabs(this.tabs, this.index, this.onTap, {super.key});
  final List<String> tabs;
  final int index;
  final void Function(int) onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: tabs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => onTap(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i == index ? AppColors.teal : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: i == index ? null : Border.all(color: AppColors.border),
              ),
              child: Text(tabs[i], style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: i == index ? Colors.white : AppColors.navy)),
            ),
          ),
        ),
      );
}

class LinkRow extends StatelessWidget {
  const LinkRow(this.links, {super.key});
  final List<(String, IconData, VoidCallback)> links;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          itemCount: links.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => GestureDetector(
            onTap: links[i].$3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(links[i].$2, size: 16, color: AppColors.tealDark),
                const SizedBox(width: 6),
                Text(links[i].$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      );
}

OutlineInputBorder _ob(Color c, [double w = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c, width: w));

class SearchBox extends StatelessWidget {
  const SearchBox({super.key, required this.hint, this.onChanged});
  final String hint;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: TextField(
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
            prefixIcon: const Icon(Icons.search, size: 20),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.zero,
            border: _ob(AppColors.border),
            enabledBorder: _ob(AppColors.border),
            focusedBorder: _ob(AppColors.teal, 1.5),
          ),
        ),
      );
}

class Field extends StatelessWidget {
  const Field(this.c, this.hint, {super.key, this.lines = 1, this.onChanged, this.type, this.maxLength});
  final TextEditingController c;
  final String hint;
  final int lines;
  final ValueChanged<String>? onChanged;
  final TextInputType? type;
  final int? maxLength;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          maxLines: lines,
          maxLength: maxLength,
          keyboardType: type,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
            filled: true,
            fillColor: Colors.white,
            border: _ob(AppColors.border),
            enabledBorder: _ob(AppColors.border),
            focusedBorder: _ob(AppColors.teal, 1.5),
          ),
        ),
      );
}
