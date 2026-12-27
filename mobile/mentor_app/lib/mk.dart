import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'home_design.dart';
import 'services.dart';
import 'screens_profile.dart';

/// Design tokens for the mentor flow (measured from the 27-screen design).
class Mk {
  static const ink = Color(0xFF181C2D);
  static const navy = Color(0xFF1F2D4B);
  static const navy2 = Color(0xFF2E4666);
  static const sheen = Color(0xFF3A5467);
  static const teal = Color(0xFF3C6866);
  static const tealLight = Color(0xFF5E8687);
  static const bg = Color(0xFFF5F7FA);
  static const line = Color(0xFFE4E8EF);
  static const muted = Color(0xFF6B7686);
  static const text = Color(0xFF1B2236);
  static const mint = Color(0xFFDDF0EA);
  static const mintText = Color(0xFF2A6B5E);
  static const amber = Color(0xFFFFF1D4);
  static const amberText = Color(0xFFA56A00);
  static const red = Color(0xFFFDE6E4);
  static const redText = Color(0xFFB8392E);
  static const blue = Color(0xFFE4ECFB);
  static const blueText = Color(0xFF2B4FA8);
  static const purple = Color(0xFFECE5FB);
  static const purpleText = Color(0xFF5B3FBF);
}

enum Tone { mint, amber, red, blue, purple, grey, dark }
enum BtnKind { teal, black, outline, soft }

/// The bottom tab that is selected in the main shell.
class MentorNav {
  static final ValueNotifier<int> tab = ValueNotifier<int>(0);
}

void mkGo(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));
void mkToast(BuildContext c, String m) {
  final s = ScaffoldMessenger.of(c);
  s.hideCurrentSnackBar();
  s.showSnackBar(SnackBar(content: Text(m)));
}

/// Jump to a bottom tab from any pushed screen.
void mkGoTab(BuildContext c, int i) {
  MentorNav.tab.value = i;
  Navigator.of(c).popUntil((r) => r.isFirst);
}

const kMentorNavItems = <(IconData, String)>[
  (Icons.home_rounded, 'Home'),
  (Icons.groups_rounded, 'My Batches'),
  (Icons.calendar_month_rounded, 'Classes'),
  (Icons.assignment_turned_in_rounded, 'Tasks'),
  (Icons.person_rounded, 'Profile'),
];

// ---------------------------------------------------------------- small helpers
Text tx(String t, {double sz = 13, FontWeight w = FontWeight.w500, Color c = Mk.text, int? max, TextAlign? al, double? h}) =>
    Text(t, maxLines: max, overflow: max != null ? TextOverflow.ellipsis : null, textAlign: al, style: TextStyle(fontSize: sz, fontWeight: w, color: c, height: h));

Widget gap(double h) => SizedBox(height: h);
Widget gapw(double w) => SizedBox(width: w);

class MkChip extends StatelessWidget {
  const MkChip(this.text, {super.key, this.tone = Tone.grey, this.icon});
  final String text;
  final Tone tone;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      Tone.mint => (Mk.mint, Mk.mintText),
      Tone.amber => (Mk.amber, Mk.amberText),
      Tone.red => (Mk.red, Mk.redText),
      Tone.blue => (Mk.blue, Mk.blueText),
      Tone.purple => (Mk.purple, Mk.purpleText),
      Tone.dark => (Mk.ink, Colors.white),
      Tone.grey => (const Color(0xFFEDF0F4), Mk.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 11, color: fg), const SizedBox(width: 3)],
        Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
      ]),
    );
  }
}

class MkBtn extends StatelessWidget {
  const MkBtn(this.label, {super.key, this.onTap, this.kind = BtnKind.teal, this.icon, this.trailing, this.loading = false, this.height = 46});
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final IconData? icon;
  final IconData? trailing;
  final bool loading;
  final double height;
  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (kind) {
      BtnKind.teal => (Mk.teal, Colors.white, Mk.teal),
      BtnKind.black => (Mk.ink, Colors.white, Mk.ink),
      BtnKind.outline => (Colors.white, Mk.ink, Mk.line),
      BtnKind.soft => (Mk.mint, Mk.mintText, Mk.mint),
    };
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13), border: Border.all(color: border)),
        child: loading
            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 17, color: fg), const SizedBox(width: 7)],
                Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg))),
                if (trailing != null) ...[const SizedBox(width: 6), Icon(trailing, size: 16, color: fg)],
              ]),
      ),
    );
  }
}

class MkCard extends StatelessWidget {
  const MkCard({super.key, required this.child, this.pad = 14, this.color = Colors.white, this.onTap, this.border = true});
  final Widget child;
  final double pad;
  final Color color;
  final VoidCallback? onTap;
  final bool border;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            border: border ? Border.all(color: Mk.line) : null,
            boxShadow: const [BoxShadow(color: Color(0x0D1B2A4A), blurRadius: 10, offset: Offset(0, 3))],
          ),
          child: child,
        ),
      );
}

/// Dark navy hero card with a teal-grey sheen.
class MkDark extends StatelessWidget {
  const MkDark({super.key, required this.child, this.pad = 14});
  final Widget child;
  final double pad;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1B2742), Color(0xFF2E4666), Color(0xFF3A5467)], stops: [0.0, 0.65, 1.0], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );
}

/// Translucent box used on dark cards (stat boxes etc.).
class MkGlass extends StatelessWidget {
  const MkGlass({super.key, required this.child, this.pad = 10});
  final Widget child;
  final double pad;
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(color: const Color(0x1AFFFFFF), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x26FFFFFF))),
        child: child,
      );
}

class MkSection extends StatelessWidget {
  const MkSection(this.title, {super.key, this.action, this.onAction, this.badge, this.sub});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final String? badge;
  final String? sub;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 3.5, height: 16, margin: const EdgeInsets.only(top: 1), decoration: BoxDecoration(color: Mk.navy, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(title, sz: 14.5, w: FontWeight.w800, c: Mk.ink), if (sub != null) tx(sub!, sz: 10.5, c: Mk.muted)])),
          if (badge != null) MkChip(badge!, tone: Tone.mint),
          if (action != null) GestureDetector(onTap: onAction, child: tx(action!, sz: 11.5, w: FontWeight.w700, c: Mk.teal)),
        ]),
      );
}

class MkBar extends StatelessWidget {
  const MkBar(this.value, {super.key, this.color = Mk.teal, this.h = 5});
  final double value;
  final Color color;
  final double h;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(value: value.clamp(0.0, 1.0), minHeight: h, backgroundColor: const Color(0xFFE6EBF1), color: color),
      );
}

class MkAvatar extends StatelessWidget {
  const MkAvatar(this.name, {super.key, this.size = 38, this.bg = Mk.blue, this.fg = Mk.blueText});
  final String name;
  final double size;
  final Color bg;
  final Color fg;
  String get _ini => name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Text(_ini, style: TextStyle(fontSize: size * 0.34, fontWeight: FontWeight.w800, color: fg)),
      );
}

class MkIconBox extends StatelessWidget {
  const MkIconBox(this.icon, {super.key, this.tone = Tone.mint, this.size = 36});
  final IconData icon;
  final Tone tone;
  final double size;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      Tone.mint => (Mk.mint, Mk.mintText),
      Tone.amber => (Mk.amber, Mk.amberText),
      Tone.red => (Mk.red, Mk.redText),
      Tone.blue => (Mk.blue, Mk.blueText),
      Tone.purple => (Mk.purple, Mk.purpleText),
      Tone.dark => (Mk.ink, Colors.white),
      Tone.grey => (const Color(0xFFEDF0F4), Mk.muted),
    };
    return Container(width: size, height: size, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.3)), child: Icon(icon, size: size * 0.5, color: fg));
  }
}

/// A row inside a card: icon box, title, subtitle, trailing widget.
class MkRow extends StatelessWidget {
  const MkRow({super.key, required this.title, this.sub, this.icon, this.tone = Tone.mint, this.trailing, this.onTap, this.lead, this.last = false});
  final String title;
  final String? sub;
  final IconData? icon;
  final Tone tone;
  final Widget? trailing;
  final Widget? lead;
  final VoidCallback? onTap;
  final bool last;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: Mk.line))),
          child: Row(children: [
            if (lead != null) ...[lead!, const SizedBox(width: 10)] else if (icon != null) ...[MkIconBox(icon!, tone: tone), const SizedBox(width: 10)],
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(title, sz: 12.5, w: FontWeight.w700, c: Mk.ink), if (sub != null) tx(sub!, sz: 10.5, c: Mk.muted, h: 1.3)])),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!] else if (onTap != null) const Icon(Icons.chevron_right_rounded, size: 18, color: Mk.muted),
          ]),
        ),
      );
}

/// White stat tile: value on top, label below.
class MkStat extends StatelessWidget {
  const MkStat(this.value, this.label, {super.key, this.icon, this.tone = Tone.mint, this.sub});
  final String value;
  final String label;
  final IconData? icon;
  final Tone tone;
  final String? sub;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [if (icon != null) MkIconBox(icon!, tone: tone, size: 28), const Spacer(), if (sub != null) MkChip(sub!, tone: tone)]),
          gap(6),
          tx(value, sz: 19, w: FontWeight.w800, c: Mk.ink),
          tx(label, sz: 10.5, c: Mk.muted),
        ]),
      );
}

class MkTabs extends StatelessWidget {
  const MkTabs(this.tabs, this.index, this.onTap, {super.key});
  final List<String> tabs;
  final int index;
  final void Function(int) onTap;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: const Color(0xFFE9EDF2), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: i == index ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(9), boxShadow: i == index ? const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))] : null),
                  child: tx(tabs[i], sz: 11.5, w: i == index ? FontWeight.w800 : FontWeight.w600, c: i == index ? Mk.ink : Mk.muted, max: 1),
                ),
              ),
            ),
        ]),
      );
}

/// Horizontally scrolling filter pills ("All 5", "Active 3"...).
class MkPills extends StatelessWidget {
  const MkPills(this.items, this.index, this.onTap, {super.key});
  final List<String> items;
  final int index;
  final void Function(int) onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => onTap(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: i == index ? Mk.ink : Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: i == index ? Mk.ink : Mk.line)),
              child: tx(items[i], sz: 11.5, w: FontWeight.w700, c: i == index ? Colors.white : Mk.muted),
            ),
          ),
        ),
      );
}

class MkSearch extends StatelessWidget {
  const MkSearch(this.hint, {super.key, this.onChanged, this.filter = false});
  final String hint;
  final ValueChanged<String>? onChanged;
  final bool filter;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          onChanged: onChanged,
          style: const TextStyle(fontSize: 12.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12.5, color: Mk.muted),
            prefixIcon: const Icon(Icons.search, size: 18, color: Mk.muted),
            suffixIcon: filter ? const Icon(Icons.tune_rounded, size: 18, color: Mk.teal) : null,
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Mk.line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Mk.line)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Mk.teal, width: 1.4)),
          ),
        ),
      );
}

/// Labelled input in the design's style (tiny caps label above the value).
class MkField extends StatelessWidget {
  const MkField(this.label, {super.key, this.controller, this.hint, this.tag, this.icon, this.lines = 1, this.readOnly = false, this.type, this.dark = false});
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? tag;
  final IconData? icon;
  final int lines;
  final bool readOnly;
  final TextInputType? type;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: Mk.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: tx(label.toUpperCase(), sz: 9, w: FontWeight.w800, c: Mk.muted)), if (tag != null) tx(tag!, sz: 9, w: FontWeight.w700, c: Mk.teal)]),
          TextField(
            controller: controller,
            readOnly: readOnly,
            maxLines: lines,
            keyboardType: type,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Mk.ink),
            decoration: InputDecoration(isDense: true, border: InputBorder.none, hintText: hint, hintStyle: const TextStyle(fontSize: 13, color: Mk.muted), prefixIcon: icon == null ? null : Icon(icon, size: 16, color: Mk.muted), prefixIconConstraints: const BoxConstraints(minWidth: 24), contentPadding: const EdgeInsets.symmetric(vertical: 6)),
          ),
        ]),
      );
}

class MkToggle extends StatelessWidget {
  const MkToggle(this.value, this.onChanged, {super.key});
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 38,
          height: 22,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(color: value ? const Color(0xFF406E6C) : const Color(0xFFD5DAE1), borderRadius: BorderRadius.circular(12)),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(width: 18, height: 18, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
        ),
      );
}

// ---------------------------------------------------------------- page frame
class MkPage extends StatelessWidget {
  const MkPage({super.key, required this.title, this.caption = 'WEINTERN MENTOR', this.back = true, this.tab, this.children = const [], this.bottom, this.onRefresh, this.headerRight});
  final String title;
  final String caption;
  final bool back;
  final int? tab; // show the bottom bar with this tab selected (for pushed screens)
  final List<Widget> children;
  final Widget? bottom;
  final Future<void> Function()? onRefresh;
  final Widget? headerRight;

  @override
  Widget build(BuildContext context) {
    final body = ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: children);
    return Scaffold(
      backgroundColor: Mk.bg,
      body: Column(children: [
        _MkHeader(title: title, caption: caption, back: back, right: headerRight),
        Expanded(child: onRefresh == null ? body : RefreshIndicator(onRefresh: onRefresh!, child: body)),
      ]),
      bottomNavigationBar: (bottom == null && tab == null)
          ? null
          : Column(mainAxisSize: MainAxisSize.min, children: [
              if (bottom != null) Container(color: Mk.bg, padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: bottom),
              if (tab != null) HdBottomBar(index: tab!, onTap: (i) => mkGoTab(context, i), items: kMentorNavItems),
            ]),
    );
  }
}

class _MkHeader extends StatelessWidget {
  const _MkHeader({required this.title, required this.caption, required this.back, this.right});
  final String title;
  final String caption;
  final bool back;
  final Widget? right;
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final name = (auth.user?['name'] as String?) ?? 'Mentor';
    return Container(
      height: top + 70,
      color: Mk.bg,
      child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(
          top: -78,
          right: -62,
          child: Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x663C6866), width: 2))),
        ),
        Positioned(
          top: -84,
          right: -70,
          child: Container(width: 190, height: 190, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF151D33), Color(0xFF2E4666)], begin: Alignment.topRight, end: Alignment.bottomLeft))),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, top + 8, 14, 0),
          child: Row(children: [
            if (back)
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(width: 34, height: 34, margin: const EdgeInsets.only(right: 10), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Mk.line)), child: const Icon(Icons.arrow_back_rounded, size: 18, color: Mk.ink)),
              )
            else
              const SizedBox(width: 6),
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [tx(caption, sz: 8.5, w: FontWeight.w800, c: Mk.muted), tx(title, sz: 16.5, w: FontWeight.w800, c: Mk.ink, max: 1)])),
            if (right != null) right!,
            GestureDetector(
              onTap: () => mkGo(context, const NotificationsScreen()),
              child: Stack(clipBehavior: Clip.none, children: const [
                Icon(Icons.notifications_none_rounded, size: 24, color: Colors.white),
                Positioned(right: -1, top: -1, child: CircleAvatar(radius: 4.5, backgroundColor: Color(0xFFF71F27))),
              ]),
            ),
            gapw(12),
            GestureDetector(
              onTap: () => mkGoTab(context, 4),
              child: Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF0A2A6C), border: Border.all(color: const Color(0xFFD7DCE3), width: 2)), child: tx(name.isEmpty ? 'M' : name[0].toUpperCase(), sz: 13, w: FontWeight.w800, c: Colors.white)),
            ),
          ]),
        ),
      ]),
    );
  }
}
