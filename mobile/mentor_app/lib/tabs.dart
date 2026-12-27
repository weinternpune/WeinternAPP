import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'services.dart';
import 'theme.dart';

class _Page extends StatelessWidget {
  const _Page(this.title, this.child);
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
            child: Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: M.navy)),
          ),
          Expanded(child: child),
        ]),
      );
}

class BatchesTab extends StatelessWidget {
  const BatchesTab({super.key});
  @override
  Widget build(BuildContext context) => _Page(
        'My Batches',
        ListTab(
          api: api, locale: locale, path: '/teaching/mentor/batches',
          itemBuilder: (c, b, _) => Card(child: ListTile(
            leading: const Icon(Icons.groups_rounded, color: M.navy),
            title: Text(b['title']),
            subtitle: Text('${b['students']} Students · ${b['category']}'),
          )),
        ),
      );
}

class ClassesTab extends StatelessWidget {
  const ClassesTab({super.key});
  @override
  Widget build(BuildContext context) => _Page(
        'Classes',
        ListTab(
          api: api, locale: locale, path: '/teaching/sessions',
          itemBuilder: (c, s, _) => Card(child: ListTile(
            leading: const Icon(Icons.videocam_outlined, color: M.navy),
            title: Text(s['topic']),
            subtitle: Text('${s['course']['title']}\n${DateTime.parse(s['startsAt']).toLocal()}'),
            isThreeLine: true,
            // TODO(prd): attendance screen -> POST /teaching/sessions/:id/attendance
          )),
        ),
      );
}

class TasksTab extends StatelessWidget {
  const TasksTab({super.key});
  @override
  Widget build(BuildContext context) => _Page(
        'Tasks',
        ListTab(
          api: api, locale: locale, path: '/teaching/submissions',
          itemBuilder: (c, s, reload) => Card(child: ListTile(
            title: Text(s['assignment']['title']),
            subtitle: Text(s['student']['name']),
            trailing: FilledButton(
              child: const Text('Approve'),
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
          )),
        ),
      );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => _Page('Profile', ProfileTab(auth: auth, locale: locale));
}
