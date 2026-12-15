import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/services.dart';

/// Signed-in area: 5 tabs. Logging out sends the user back to the welcome screen.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locale,
      builder: (context, _) => TabShell(locale: locale, tabs: [
        (labelKey: 'home', icon: Icons.home_outlined, page: const _MyCourses()),
        (labelKey: 'learn', icon: Icons.menu_book_outlined, page: const _Explore()),
        (labelKey: 'classes', icon: Icons.videocam_outlined, page: const _Classes()),
        (labelKey: 'career', icon: Icons.work_outline, page: const _Internships()),
        (labelKey: 'profile', icon: Icons.person_outline, page: ProfileTab(auth: auth, locale: locale)),
      ]),
    );
  }
}

class _MyCourses extends StatelessWidget {
  const _MyCourses();
  @override
  Widget build(BuildContext context) => ListTab(
        api: api, locale: locale, path: '/courses/mine',
        itemBuilder: (c, e, _) => Card(
          child: ListTile(
            title: Text(e['course']['title']),
            subtitle: LinearProgressIndicator(value: (e['progressPct'] as int) / 100),
            trailing: Text('${e['progressPct']}%'),
            // TODO(prd): open lesson player with signed video URL
          ),
        ),
      );
}

class _Explore extends StatelessWidget {
  const _Explore();
  @override
  Widget build(BuildContext context) => ListTab(
        api: api, locale: locale, path: '/courses',
        itemBuilder: (c, course, _) => Card(
          child: ListTile(
            title: Text(course['title']),
            subtitle: Text(course['priceInr'] == 0 ? locale.t('free') : '₹${course['priceInr']}'),
            trailing: FilledButton(
              child: Text(locale.t('enroll')),
              onPressed: () async {
                try {
                  if (course['priceInr'] == 0) {
                    await api.post('/courses/${course['id']}/enroll');
                    if (c.mounted) showMsg(c, 'Enrolled');
                  } else {
                    showMsg(c, 'Payment flow coming soon'); // TODO(prd): Razorpay
                  }
                } catch (e) {
                  if (c.mounted) showMsg(c, e.toString());
                }
              },
            ),
          ),
        ),
      );
}

class _Classes extends StatelessWidget {
  const _Classes();
  @override
  Widget build(BuildContext context) => ListTab(
        api: api, locale: locale, path: '/teaching/sessions',
        itemBuilder: (c, s, _) => Card(
          child: ListTile(
            title: Text(s['topic']),
            subtitle: Text('${s['course']['title']}\n${DateTime.parse(s['startsAt']).toLocal()}'),
            isThreeLine: true,
          ),
        ),
      );
}

class _Internships extends StatelessWidget {
  const _Internships();
  @override
  Widget build(BuildContext context) => ListTab(
        api: api, locale: locale, path: '/internships',
        itemBuilder: (c, i, _) => Card(
          child: ListTile(
            title: Text(i['title']),
            subtitle: Text('${i['org']} · ${i['workMode']}'),
            trailing: FilledButton(
              child: Text(locale.t('apply')),
              onPressed: () async {
                try {
                  await api.post('/internships/${i['id']}/apply');
                  if (c.mounted) showMsg(c, 'Applied');
                } catch (e) {
                  if (c.mounted) showMsg(c, e.toString());
                }
              },
            ),
          ),
        ),
      );
}
