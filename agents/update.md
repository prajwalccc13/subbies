# Update

## Subbies — Update 0.1.0 Implementation Plan

You are working on **Subbies**, a Flutter (Dart 3) subscription tracker using `provider`, `go_router`, `Firebase` (Auth + Cloud Firestore), `shared_preferences`, and `flutter_local_notifications`.

Preserve these core architectural rules throughout all changes:
- All money values remain stored and calculated as **whole cents (`int`)**; format only in the UI layer.
- Keep all calculations, analytics aggregations, and date math in **plain Dart** (`lib/models/` or `lib/services/`) so they remain fast, offline-first, and unit-testable.
- Maintain backwards compatibility with older persisted data (all new fields optional with safe defaults).
- Do not break the `SubscriptionRepository` abstraction (local, Firestore, in-memory demo) or adaptive layouts (phone bottom tabs, tablet side rail, desktop sidebar + split view).

Execute the following four workstreams in order, verifying with `flutter analyze` and `flutter test` after each major change.

---

## 1. Repository Audit & Bug Fixes
- Inspect `lib/` and `test/` for bugs, edge cases, and potential runtime issues.
- Specifically verify:
  - Month-end renewal math (29th, 30th, 31st, leap years) and trial countdown transitions.
  - `AccountSync` migration edge cases (retries, partial failures, paused state preservation).
  - Web platform safety (ensuring `flutter_local_notifications` and any mobile-only plugins fail safely/no-op on web).
  - Provider disposal, memory leaks, and `go_router` deep-link / adaptive shell navigation state.
- Fix any confirmed bugs and add regression unit tests for each fix.

---

## 2. Brand Refresh: Logo & New Colorway
### Assets
- Integrate the new logo located at `assets/logo.png` and `assets/logo.svg` across the app (app bar/sidebar branding, empty states, sign-in screen, about/settings, web favicon/manifest if present).
- Ensure `pubspec.yaml` properly registers `assets/logo.png` and `assets/logo.svg` (and uses `flutter_svg` if rendering the SVG, or falls back cleanly to PNG where appropriate).

### Theme & Color Palette (Light & Dark Modes)
Refactor the app's `ThemeData` (Material 3 `ColorScheme`) to reflect the new brand identity:
- **Main Brand / Ink:** Espresso Brown (`#3B2820`) — primary text, crisp icons, high readability at small sizes.
- **Accent / Highlight:** Soft Coral (`#F27D65`) — FABs, active indicators, trial alerts, chart highlights, interactive states.
- **Light Mode Canvas:** Warm Cream (`#FDF6EE`) background with soft Apricot (`#F8E5D3` / `#FAD6B8`) subtle card surfaces/tonal containers so Espresso Brown pops cleanly.
- **Dark Mode Canvas:** Harmonious Deep Espresso (`#1C1411` background, `#281D19` elevated cards) with Warm Cream (`#FDF6EE`) text and Soft Coral (`#F27D65`) accents.
- Ensure WCAG AA contrast ratios for all text, chips, and chart labels in both themes.

---

## 3. Analytics Dashboard Expansion
Upgrade the Analytics screen into a cohesive, responsive dashboard that adapts cleanly to phone (vertical scroll + 2-column KPI grid), tablet, and desktop (multi-column bento/grid layout).

### Pure Dart Analytics Engine
Create a dedicated, unit-tested analytics calculator (e.g., `lib/models/analytics_summary.dart` or `lib/services/analytics_service.dart`) that computes everything from `List<Subscription>` using integer cents:
1. **KPI Summary Cards:**
   - Total Monthly & Yearly Spend (excluding paused)
   - Average Cost per Active Subscription
   - Most Expensive Subscription (name + normalized monthly cost)
   - Saved by Pausing (monthly & yearly savings + paused count)
   - **Upcoming 30-Day Spend** (exact sum of charges occurring in the next 30 days)
   - **Trial Exposure** (total potential monthly cost of active free trials if not canceled)
2. **Charts & Visualizations:**
   - **Monthly Spend by Category (Bar Chart):** Keep/refine existing chart using the new Espresso/Coral/Apricot palette.
   - **12-Month Cash Flow Forecast (Bar/Area Chart):** Plot actual projected cash outflow per month over the next 12 months so annual renewal spikes are clearly visible.
   - **Billing Cycle Breakdown (Donut/Segmented Bar):** Visual split of annualized spend across Weekly, Monthly, and Yearly plans.
   - **Top Spenders / Concentration Card:** Shows the top 3 subscriptions and what percentage of total spend they represent.
- Handle empty states gracefully (0 subscriptions, all paused, or only trials).
- Add unit tests covering all new analytics calculations (including paused items, trials, and mixed billing cycles).

---

## 4. GitHub Actions: Manual Release APK Build
Create a GitHub Actions workflow at `.github/workflows/build_release_apk.yml`:
- **Trigger:** Manual only (`on: workflow_dispatch`) with an optional input for build version/name if useful. **Do NOT trigger on push or pull request, and do NOT automatically create or publish a GitHub Release.**
- **Steps:**
  - Checkout repository.
  - Set up Java (JDK 17) and Flutter (stable channel, cached).
  - Run `flutter pub get`, `flutter analyze`, and `flutter test`.
  - Build release APK (`flutter build apk --release`).
  - Support optional signing via GitHub Secrets (`KEYSTORE_BASE64`, `KEY_ALIAS`, `KEY_PASSWORD`, `STORE_PASSWORD`) if present, or fall back cleanly if unsigned/debug-signed for local testing—document the required secrets in a brief comment at the top of the workflow file.
  - Upload the resulting `.apk` using `actions/upload-artifact@v4` with a clear artifact name (e.g., `subbies-release-apk`).

---

## Verification Checklist
Before finishing, provide a concise summary of:
1. All bugs found and fixed (with file paths).
2. Theme and logo integration details.
3. New analytics widgets and unit test results.
4. How to trigger the GitHub Actions APK build and configure signing secrets.


# Subbies — Update 0.1.1 Minimalist Analytics Overhaul & Branded Splash Screen

Refactor the Analytics screen to remove all "cartoony / AI-generated" visual clutter and replace it with a calm, minimalist, editorial aesthetic. Also implement the updated branded splash screen.

---

## 1. Analytics Page: Calming Minimalist Redesign

### Design System Rules (Strictly Enforce)
- **No decorative clutter:** Remove all emojis, decorative icons inside KPI cards, gradient fills, glowing effects, and loud status pills/badges.
- **Flat surfaces + hairline borders:** Set card `elevation: 0`. Use flat surface colors with a subtle `1px` border:
  - Light mode: Warm Cream canvas (`#FDF6EE`), crisp slightly lighter/warmer card surface (`#FFFBF6` or `#F8F0E6`), border `Espresso Brown (#3B2820)` at `8–10%` opacity.
  - Dark mode: Deep Espresso canvas (`#1C1411`), elevated card surface (`#241A16`), border `Warm Cream (#FDF6EE)` at `8–10%` opacity.
- **Restrained geometry:** Use `12px` border radius for cards and `4px` top-only radius for chart bars. Increase internal card padding (`16px–20px`) and section spacing (`24px–32px`) so the page breathes.
- **Strict 90/8/2 Color Discipline:**
  - **90%** neutral background/surfaces.
  - **8%** Espresso Brown (`#3B2820` in light / `#F5ECE4` in dark) for typography and primary chart data.
  - **2%** Soft Coral (`#F27D65`) reserved **only** for focal highlights (e.g., the highest renewal spike month, active trial exposure warning, or currently tapped bar/slice). Do NOT use rainbow colors across categories.
- **Editorial Typography:**
  - Apply `fontFeatures: [FontFeature.tabularFigures()]` to all currency figures and numbers.
  - Make KPI labels small, muted (`60%` opacity), sentence-case, and clean—no ALL-CAPS shouting unless subtle (`letterSpacing: 0.6`, `11px`).
  - Keep KPI cards minimal: just the muted label, the primary number, and at most one quiet secondary line (e.g., `12 active · 2 paused`).

### Chart Refinements
- **Monthly Spend by Category:** Use a clean horizontal bar list (label + amount on top, thin `6px` progress bar underneath) in monochromatic Espresso Brown/Warm Taupe tones instead of a bulky multi-colored vertical bar chart.
- **12-Month Cash Flow Forecast:** Use slim, evenly spaced bars in muted Espresso Brown (`35–45%` opacity), highlighting only the current month or peak spike month in Soft Coral. Remove Y-axis border lines and heavy gridlines—keep at most 2 faint horizontal dashed reference lines (`6%` opacity) and clean 3-letter month labels (`Jan`, `Feb`, etc.).
- **Billing Cycle Split:** Replace any chunky, multi-colored donut with a single sleek horizontal segmented bar (`8px` height, `4px` radius, `2px` gaps) using 3 tonal shades of Espresso/Warm Sand, with a clean inline legend underneath showing exact percentages and yearly totals.
- **Top Spenders:** Render as a quiet, borderless list inside a single card with subtle `1px` dividers—no loud progress bars or trophy icons.

---

## 2. Branded Splash Screen Update

Update the app launch / splash experience to feature the new branding:
- **Visual layout (centered vertically and horizontally):**
  1. The app logo (`assets/logo.svg` or `assets/logo.png`, cleanly sized around `88px–104px`).
  2. `20px` vertical spacing below the logo.
  3. Title: **`Subbies`** — Espresso Brown (`#3B2820` in light / `#FDF6EE` in dark), clean medium/semibold weight (`28px`), slight negative tracking (`-0.5`).
  4. `6px` vertical spacing.
  5. Subtitle: **`a subscription tracker`** — lowercase exactly as written, muted Espresso Brown (`65%` opacity), regular weight (`14px`), subtle letter spacing (`0.3`).
- **Background:** Warm Cream (`#FDF6EE`) in light mode, Deep Espresso (`#1C1411`) in dark mode.
- **Behavior:**
  - If the project uses `flutter_native_splash` or native Android/iOS launch screens, update the background color (`#FDF6EE`) and logo asset so there is no jarring white/default flash.
  - Add a clean, brief Flutter splash route/overlay (e.g., `600ms–900ms` fade-out once initial repository/auth state is ready, never blocking longer than necessary) that displays the logo + `"Subbies"` + `"a subscription tracker"` smoothly before transitioning into the main shell.
  - Ensure it works cleanly on Android, iOS, and Web without breaking deep links in `go_router`.

---

## Verification
- Run `flutter analyze` and `flutter test` to ensure zero warnings or regressions.
- Summarize the specific visual elements removed/simplified on the Analytics page and confirm how the splash screen integrates with `go_router` and app startup.