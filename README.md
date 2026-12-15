# WeIntern Platform – Project Base

Monorepo derived from the four PRDs in `docs/prd/`. One backend, three separate clients, role-based access.

| Folder | Client | Who can sign in | Stack |
|---|---|---|---|
| `backend/` | Central API | n/a | Node.js, Express, TypeScript, Mongoose, **MongoDB** |
| `admin/` | **Web** admin panel | ADMIN, FINANCE, SUPPORT | Next.js 14 |
| `mobile/student_app/` | Android + iOS **Student** app | STUDENT only | Flutter |
| `mobile/mentor_app/` | Android + iOS **Mentor** app | approved MENTOR only | Flutter |
| `mobile/packages/weintern_core/` | Shared Flutter package (API client, auth, theme, EN/HI, widgets) | | Flutter |

## Role-based access (how it works)
1. Each client sends its identity on login: `POST /auth/login { email, password, app: "student" | "mentor" | "admin" }`.
2. The backend refuses the login when the account role does not belong to that app (e.g. a student cannot open the mentor app). Mentors must also be `APPROVED`.
3. Every API route is protected by `authenticate` + `requireRole(...)` on the server, so hiding screens in the UI is never the only guard.
4. Sensitive admin actions are written to `AuditLog`.

## Run it
**1. MongoDB** (pick one)
- Easiest: free MongoDB Atlas cluster (https://www.mongodb.com/atlas). Create a database user, allow your IP, copy the `mongodb+srv://...` string.
- Or local: `brew tap mongodb/brew && brew install mongodb-community && brew services start mongodb-community`
- Or Docker: `docker compose up -d`

**2. Backend** (http://localhost:4000)
```bash
cd backend && cp .env.example .env     # put your MongoDB string in MONGODB_URI
npm install
npm run seed
npm run dev
```
**3. Admin panel** (http://localhost:3000)
```bash
cd admin && cp .env.example .env.local && npm install && npm run dev
```

### Flutter apps
Needs Flutter 3.22+ (Dart 3.3+). Platform folders are not committed, generate them once:
```bash
cd mobile/student_app
flutter create --platforms=android,ios --org com.wenexa .   # keeps lib/ and pubspec.yaml
flutter pub get
flutter run                                                  # Android emulator uses http://10.0.2.2:4000
# real phone: flutter run --dart-define=API_URL=http://<laptop-ip>:4000
```
Repeat in `mobile/mentor_app`. On Android 9+ local `http://` needs `android:usesCleartextTraffic="true"` in the debug manifest; use HTTPS in production.

Seed logins (password `Passw0rd!`): `admin@weintern.test`, `mentor@weintern.test`, `student@weintern.test`.
`mentor2@weintern.test` is UNDER_REVIEW: approve it from the admin panel, then it can use the mentor app.

## Built in this base
- Auth with `/auth/login`, `/auth/register`, `/auth/me`, bcrypt, JWT, rate limiting
- Courses, free enrollment, paid enrollment only after server-side signature verification (idempotent)
- Live sessions, attendance (edits audited), assignments, submissions, grading
- Internship listings, applications, status updates by admin
- Admin: stats, users search/suspend, mentor verification, course publish, audit log API
- Student app tabs: Home, Learn, Classes, Career, Profile. Mentor app tabs: Home, Courses, Classes, Tasks, Profile. Both English + Hindi.

## Still to build (search `TODO(prd)`)
Razorpay checkout, AWS S3/MediaConvert/CloudFront signed video, live-class provider SDK, quizzes, certificates + QR verification, push notifications (FCM), jobs, wallet/referrals, resume builder, OTP, attendance and grading screens, automated tests, CI.
