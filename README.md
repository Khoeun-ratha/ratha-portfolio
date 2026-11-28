# Khoeun Ratha · Portfolio

**Live:** https://ratha-portfolio.web.app

Personal portfolio of **Khoeun Ratha**, software developer at CloudNET Co., Ltd. (Phnom Penh).
A one-page Flutter web app with content in Cloud Firestore, a contact form, light/dark themes and
motion that respects "reduce motion".

![Preview](web/og-image.png)

## Stack

| Layer | Tech |
|---|---|
| UI | Flutter (web), Material 3, custom design system (`lib/theme/`) |
| Motion | flutter_animate, visibility_detector, animated_text_kit |
| Data | Cloud Firestore (profile, skills, projects, experience, messages) |
| Hosting | Firebase Hosting (cache + security headers in `firebase.json`) |
| Tests | Flutter widget tests, Firestore security-rule tests on the emulator |

## Highlights

- **Content without code changes**: everything on the page comes from Firestore;
  edit `content/content.json` and run `node scripts/load-content.mjs`.
- **Locked-down Firestore rules**: public read-only content, create-only
  contact messages with field and length validation (`firestore.rules`, tested
  in `rules-test/`).
- **Design system**: color tokens with WCAG-checked contrast in both themes,
  aurora gradient, spacing/motion tokens; no hard-coded colors in sections.
- **Performance**: brand-logo font subset to the 27 logos used (1.3 MB → 9 KB),
  static hero background, `RepaintBoundary` around animated layers.
- **Responsive**: phone / tablet / desktop layouts covered by overflow tests.

## Run locally

```bash
flutter pub get
flutter run -d chrome          # debug: shows sample content if Firestore is empty
flutter test                   # widget tests
firebase emulators:exec --only firestore --project demo-portfolio-rules "npm --prefix rules-test test"
```

## Deploy

```powershell
.\scripts\deploy.ps1           # analyze, test, build, deploy (add -Rules for firestore.rules)
```

## Project structure

```
lib/
  theme/       colors, palette, typography, tokens, light/dark controller
  models/      Profile, Skill, Project, Experience, ContactMessage
  services/    FirestoreService (+ repository interface for tests)
  sections/    nav, hero, about, skills, projects, experience, contact, footer
  widgets/     reveal animations, cards, tilt/spotlight, tech logos, ...
content/       content.json (source of truth for Firestore content)
scripts/       deploy.ps1, load-content.mjs, make_brand_images.py
firestore.rules, rules-test/   security rules and their tests
```

Brand logos: [Simple Icons](https://simpleicons.org) (CC0), subset into
`assets/fonts/TechLogos.ttf`. Product logos belong to their owners.
