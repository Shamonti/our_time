---
name: Our Time Flutter
overview: "Greenfield Flutter Android app on one phone: log shared time with a live timer plus manual entries, store locally, and share a Friday weekly report to WhatsApp. UI mirrors Farhan's Smart Pet Health Tracker (Dribbble): cream/yellow canvas, thick black outlines, pill amber CTAs, bottom nav."
todos:
  - id: scaffold
    content: flutter create + Android label Our Time + deps (sqflite, path, provider, share_plus, shared_preferences, intl) + bundled font asset
    status: pending
  - id: theme
    content: theme.dart from Dribbble palette + outlined card / pill button widgets
    status: pending
  - id: data-layer
    content: Session model (UTC epoch ms), sqflite DB, SessionRepository CRUD + window query + any-overlap check
    status: pending
  - id: timer
    content: TimerController start/stop with SharedPreferences active_started_at; edit start while running; "Ended at?" prompt if >6h; overlap check on Stop
    status: pending
  - id: shell-home
    content: Bottom nav shell + Home (greeting, timer hero card, week stats, Start/Stop)
    status: pending
  - id: sessions-ui
    content: Sessions list + add/edit form with overlap block (same card language)
    status: pending
  - id: report-share
    content: Weekly report screen (prev/next week arrows) + report_builder with day/week clipping + Share week pill CTA
    status: pending
  - id: tests
    content: "Unit tests: report_builder clipping (midnight, week boundary, text) + overlap check (adjacent ok, partial blocked, self-edit ok)"
    status: pending
  - id: smoke
    content: "Android smoke: timer survive kill, manual CRUD, Sun→Mon session split, airplane-mode font, share text"
    status: pending
isProject: false
---

# Our Time: Flutter couple-time tracker

## Locked choices
- **One phone** (you log). No accounts, no cloud sync.
- **Live timer + manual add/edit**.
- **Friday share**: tap Share opens WhatsApp (or share sheet) with weekly text. No auto-send (WhatsApp blocks that for normal apps).
- **Week** = local Monday 00:00 through Sunday 23:59. Friday share = current week so far (Mon through now).

## Non-goals (v1)
- Second phone / sync, iOS polish, categories/tags, AI chat, search bar, multi-profile switcher, login, backend, auto WhatsApp send, pixel-perfect pet illustrations.

## UI direction (from [Smart Pet Health Tracker](https://dribbble.com/shots/27949130-Smart-Pet-Health-Tracker))
Reference shot by Farhan ahmed Jibon. Steal **visual language**, not pet features.

**Palette (exact from shot):**
- Canvas: `#F8FAD0`
- Soft gold wash: `#F2E8A7`
- Ink: `#050504`
- Pill CTA: `#E2881B`
- Sage mute: `#B0BDA3`
- Forest status: `#3F5A42`
- Warm brown secondary: `#A97A43` / `#A26535`

**Patterns to copy:**
- Soft yellow page background, bold black type, high-contrast icons.
- Large **white cards with thick black borders** and big corner radius (comic outline feel).
- **Pill CTAs** in amber/yellow (Start Together, Stop, Share Friday).
- Header greeting + small avatar circle (your name, editable later in prefs).
- Horizontal **stat pods** inside the hero card (This week total, Sessions count, Status pill like "Together" / "Apart").
- **Bottom nav** (outline icons): Home | Sessions | Report. Center/active tab ink-filled.
- Skip onboarding beyond optional one-screen welcome with Get Started pill (v1 can open straight to Home).
- No AI chat screen. No search. No pet carousel.

**Typography:** `google_fonts` Plus Jakarta Sans or Nunito (bold display + medium body). Avoid Inter/Roboto default look.

**Theme code:** [`lib/theme/app_theme.dart`](lib/theme/app_theme.dart) + small widgets [`OutlinedCard`](lib/widgets/outlined_card.dart), [`PillButton`](lib/widgets/pill_button.dart).

## Stack
- Flutter (Android first; project still standard Flutter create).
- Local DB: `sqflite` + thin repository.
- State: `ChangeNotifier` + `Provider` (enough for timer + list).
- Share: `share_plus` (WhatsApp if installed, else system share sheet).
- Persist running timer across kill: store `active_started_at` in SharedPreferences.
- No Friday notification in v1 (tap Share on report screen is the weekly habit). Skip unless you ask later.

## App shape

```mermaid
flowchart LR
  Shell[BottomNav shell] --> Home[Home timer hero]
  Shell --> Sessions[Session list]
  Shell --> Report[Weekly report]
  Sessions --> Form[Add or edit session]
  Report --> Share[share_plus WhatsApp text]
  Timer[Start Stop] --> DB[(sqflite sessions)]
  Form --> DB
  DB --> Home
  DB --> Report
```

### Screens
1. **Home** — greeting header; hero outlined card with live elapsed + status pill; week stat pods; primary Start / Stop pill. Optional soft gold wash behind hero.
2. **Sessions** — outlined list rows (newest first); header `+ Add` pill; form for date, start/end or duration, optional note.
3. **Weekly report** — week picker (default current); big total card; per-day breakdown rows; amber **Share Friday** pill that opens share sheet.

### Data model
`sessions` table:
- `id` INTEGER PK
- `started_at` TEXT ISO8601
- `ended_at` TEXT ISO8601
- `note` TEXT nullable
- `source` TEXT `timer` | `manual`

Rules: `ended_at > started_at`; reject overlaps only with soft warning or block (v1: **block exact overlap** on save to keep totals honest).

Running timer is **not** a row until Stop. On Stop: insert session from `active_started_at` to now.

### Weekly report text (WhatsApp)
Plain text, e.g.:

```
Our Time — week of 1 Dec 2026
Total together: 12h 40m

Mon 1: 2h 10m
Tue 2: 45m
...
Fri 5: 1h 20m (so far)

Logged on my phone.
```

Share via `Share.share(text)` so user picks WhatsApp chat.

## File layout (after `flutter create`)
- [`lib/main.dart`](lib/main.dart) — Provider setup
- [`lib/theme/app_theme.dart`](lib/theme/app_theme.dart) — palette + text theme
- [`lib/widgets/outlined_card.dart`](lib/widgets/outlined_card.dart)
- [`lib/widgets/pill_button.dart`](lib/widgets/pill_button.dart)
- [`lib/models/session.dart`](lib/models/session.dart)
- [`lib/data/database.dart`](lib/data/database.dart) — sqflite open + migrations
- [`lib/data/session_repository.dart`](lib/data/session_repository.dart) — CRUD + week query
- [`lib/services/timer_controller.dart`](lib/services/timer_controller.dart) — start/stop + prefs persistence
- [`lib/services/report_builder.dart`](lib/services/report_builder.dart) — week aggregate + WhatsApp string
- [`lib/screens/shell_screen.dart`](lib/screens/shell_screen.dart) — bottom nav
- [`lib/screens/home_screen.dart`](lib/screens/home_screen.dart)
- [`lib/screens/sessions_screen.dart`](lib/screens/sessions_screen.dart)
- [`lib/screens/session_form_screen.dart`](lib/screens/session_form_screen.dart)
- [`lib/screens/weekly_report_screen.dart`](lib/screens/weekly_report_screen.dart)

## Build order
1. `flutter create` in repo root, Android label **Our Time**.
2. Add deps: `sqflite`, `path`, `provider`, `share_plus`, `shared_preferences`, `intl`, `google_fonts`.
3. Theme + `OutlinedCard` / `PillButton` from Dribbble tokens.
4. DB + repository + session model.
5. Timer controller (start/stop, survive app restart).
6. Bottom nav shell + Home hero card wired to timer + week stats.
7. Sessions list + add/edit form (manual + edit timer sessions).
8. Weekly report + Share Friday pill.
9. Smoke on Android: start/stop, kill mid-timer, manual CRUD, share text.

## Acceptance
- Start Together / Stop creates a session with correct duration.
- Kill app while running; reopen; timer still running from original start.
- Manual session add/edit/delete works; week total matches sum of sessions in that Mon–Sun window.
- Weekly report Share opens share sheet with readable totals text.
- App usable offline; all data on device only.
- UI reads as same family as the Dribbble shot: cream canvas, outlined cards, amber pill CTAs, bottom nav. Not Material purple defaults.