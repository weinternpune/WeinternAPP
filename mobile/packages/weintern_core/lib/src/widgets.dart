import 'package:flutter/material.dart';
import 'api_client.dart';
import 'auth_controller.dart';
import 'locale_controller.dart';

void showMsg(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// Fetches a JSON list from [path] and renders each item. Pull to refresh included.
class ListTab extends StatefulWidget {
  const ListTab({super.key, required this.api, required this.path, required this.locale, required this.itemBuilder});
  final ApiClient api;
  final String path;
  final LocaleController locale;
  final Widget Function(BuildContext, Map<String, dynamic>, Future<void> Function()) itemBuilder;
  @override
  State<ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<ListTab> {
  List<Map<String, dynamic>>? items;
  String? error;

  Future<void> load() async {
    try {
      final r = await widget.api.get(widget.path) as List;
      if (mounted) setState(() { items = r.map((e) => Map<String, dynamic>.from(e as Map)).toList(); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(error!), const SizedBox(height: 8),
        FilledButton(onPressed: load, child: Text(widget.locale.t('retry'))),
      ]));
    }
    if (items == null) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: load,
      child: items!.isEmpty
          ? ListView(children: [Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(widget.locale.t('empty'))))])
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items!.length,
              itemBuilder: (c, i) => widget.itemBuilder(c, items![i], load),
            ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.title, required this.auth, required this.locale, this.initialEmail = ''});
  final String title;
  final AuthController auth;
  final LocaleController locale;
  final String initialEmail;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final email = TextEditingController(text: widget.initialEmail);
  final pass = TextEditingController();
  bool busy = false;

  Future<void> go() async {
    setState(() => busy = true);
    try {
      await widget.auth.login(email.text, pass.text);
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.locale.t;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: t('email'), border: const OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: pass, obscureText: true, decoration: InputDecoration(labelText: t('password'), border: const OutlineInputBorder())),
            const SizedBox(height: 16),
            FilledButton(onPressed: busy ? null : go, child: busy ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(t('signin'))),
            TextButton(onPressed: widget.locale.toggle, child: Text(t('switchLang'))),
          ]),
        ),
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, required this.auth, required this.locale});
  final AuthController auth;
  final LocaleController locale;
  @override
  Widget build(BuildContext context) {
    final u = auth.user!;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: ListTile(title: Text(u['name'] ?? ''), subtitle: Text('${u['email'] ?? ''}\n${u['role']}'), isThreeLine: true)),
      Card(child: ListTile(title: Text(locale.t('switchLang')), onTap: locale.toggle)),
      Card(child: ListTile(title: Text(locale.t('logout')), leading: const Icon(Icons.logout), onTap: auth.logout)),
    ]);
  }
}

/// Bottom-nav shell shared by both apps.
class TabShell extends StatefulWidget {
  const TabShell({super.key, required this.locale, required this.tabs});
  final LocaleController locale;
  final List<({String labelKey, IconData icon, Widget page})> tabs;
  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  int i = 0;
  @override
  Widget build(BuildContext context) {
    final t = widget.locale.t;
    return Scaffold(
      appBar: AppBar(title: Text(t(widget.tabs[i].labelKey))),
      body: IndexedStack(index: i, children: [for (final x in widget.tabs) x.page]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: [for (final x in widget.tabs) NavigationDestination(icon: Icon(x.icon), label: t(x.labelKey))],
      ),
    );
  }
}
