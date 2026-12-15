import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';

const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:4000');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient(baseUrl: apiUrl, audience: 'mentor');
  runApp(MentorApp(api: api, auth: AuthController(api)..restore(), locale: LocaleController()));
}

class MentorApp extends StatelessWidget {
  const MentorApp({super.key, required this.api, required this.auth, required this.locale});
  final ApiClient api;
  final AuthController auth;
  final LocaleController locale;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([auth, locale]),
      builder: (context, _) => MaterialApp(
        title: 'WeIntern Mentor',
        theme: weinternTheme(Brightness.light),
        darkTheme: weinternTheme(Brightness.dark),
        home: auth.loading
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : !auth.signedIn
                ? LoginScreen(title: 'WeIntern Mentor', auth: auth, locale: locale, initialEmail: 'mentor@weintern.test')
                : TabShell(locale: locale, tabs: [
                    (labelKey: 'home', icon: Icons.dashboard_outlined, page: _Today(api: api, locale: locale)),
                    (labelKey: 'courses', icon: Icons.groups_outlined, page: _Courses(api: api, locale: locale)),
                    (labelKey: 'classes', icon: Icons.videocam_outlined, page: _Today(api: api, locale: locale)),
                    (labelKey: 'tasks', icon: Icons.fact_check_outlined, page: _Reviews(api: api, locale: locale)),
                    (labelKey: 'profile', icon: Icons.person_outline, page: ProfileTab(auth: auth, locale: locale)),
                  ]),
      ),
    );
  }
}

class _Today extends StatelessWidget {
  const _Today({required this.api, required this.locale});
  final ApiClient api;
  final LocaleController locale;
  @override
  Widget build(BuildContext context) => ListTab(
        api: api, locale: locale, path: '/teaching/sessions',
        itemBuilder: (c, s, _) => Card(
          child: ListTile(
            title: Text(s['topic']),
            subtitle: Text('${s['course']['title']}\n${DateTime.parse(s['startsAt']).toLocal()}'),
            isThreeLine: true,
            // TODO(prd): Start class (provider SDK) and attendance screen -> POST /teaching/sessions/:id/attendance
          ),
        ),
      );
}

class _Courses extends StatelessWidget {
  const _Courses({required this.api, required this.locale});
  final ApiClient api;
  final LocaleController locale;
  @override
  Widget build(BuildContext context) => ListTab(
        api: api, locale: locale, path: '/courses',
        itemBuilder: (c, course, _) => Card(child: ListTile(title: Text(course['title']), subtitle: Text(course['category']))),
      );
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.api, required this.locale});
  final ApiClient api;
  final LocaleController locale;
  @override
  Widget build(BuildContext context) => ListTab(
        api: api, locale: locale, path: '/teaching/submissions',
        itemBuilder: (c, s, reload) => Card(
          child: ListTile(
            title: Text(s['assignment']['title']),
            subtitle: Text(s['student']['name']),
            trailing: FilledButton(
              child: Text(locale.t('approve')),
              onPressed: () async {
                try {
                  // TODO(prd): real grading form with rubric, marks and feedback
                  await api.post('/teaching/submissions/${s['id']}/grade', {'marks': 80, 'feedback': 'Good work', 'status': 'APPROVED'});
                  await reload();
                } catch (e) {
                  if (c.mounted) showMsg(c, e.toString());
                }
              },
            ),
          ),
        ),
      );
}
