# Love Counter 💕

A small iOS app for two people: pick the day your story started, and it counts the days since — on the phone, on the Home Screen, and on the Lock Screen.

Built to be signed with a free Apple ID — either straight from Xcode or through AltStore — which is why the widget keeps its own copy of the start date (see [The widget caveat](#the-widget-caveat)).

- **iOS 17 or newer** (widgets use the iOS 17 WidgetKit APIs)
- **SwiftUI + WidgetKit**, no third-party dependencies, no network, no accounts
- All data stays on the device

---

## What it does

**Together tab**
- Big live day counter, e.g. `412 days together`
- Names, start date, and a `2y · 3m · 11d` breakdown
- Weeks / months / years strip
- "Next milestone" card with a countdown
- Share button (`We've been together for 412 days 💕`)

**Calendar tab**
- Month grid with coloured dots on every milestone
- Today and your start date are highlighted
- Tap any marked day for the details
- "This month" list underneath

**Milestones tab**
- Automatically generated: the start day, yearly anniversaries, monthly anniversaries, every 100 days
- Your own special days (first hand hold, first trip, first "I love you"…), repeating once, every year, or every month — so "6 months since our first hand hold" appears on its own
- "Coming up" and "Recently passed", sorted with day counts
- Add / edit / swipe-to-delete

**Widget**
- Small and medium Home Screen widgets
- Lock Screen: circular, rectangular, inline
- Refreshes itself at midnight

---

## Project layout

```
LoveCounter.xcodeproj/          Xcode project + shared scheme
LoveCounter/                    app target
  LoveCounterApp.swift
  RootView.swift                three tabs
  CounterView.swift             hero card, stats, next milestone
  CalendarView.swift            month grid + day detail
  MilestonesView.swift          upcoming / past / custom days
  AddEditSpecialDayView.swift
  SettingsView.swift            names, start date, reset
  Theme.swift                   colours + card style
  Assets.xcassets               app icon + accent colour
Shared/                         compiled into BOTH targets
  Models.swift                  LoveData, SpecialDay
  DateMath.swift                day maths, anniversaries
  MilestoneEngine.swift         turns dates into events
  LoveStore.swift               persistence + observable store
LoveCounterWidget/              widget extension
  LoveCounterWidget.swift       intent, provider, all widget sizes
  Info.plist
.github/workflows/build-ipa.yml builds an unsigned .ipa on GitHub's macOS runner
Tools/make-icon.ps1             regenerates the app icon (Windows)
```

---

## Build on your Mac (recommended)

You only need to change **one** value — the bundle identifier prefix.

1. Open `LoveCounter.xcodeproj` in Xcode 15 or newer.
2. Click the **LoveCounter** project (blue icon, not a target) → **Build Settings** → search `LOVECOUNTER_ID` → replace `com.yourname.lovecounter` with something unique, e.g. `com.alex.lovecounter`.
   The app becomes `<value>` and the widget becomes `<value>.widget` automatically, so they can never drift apart.
3. For **both** targets (*LoveCounter* and *LoveCounterWidget*) → **Signing & Capabilities** → set **Team** to your Apple ID. Leave *Automatically manage signing* on. A free Personal Team is fine.
4. If iOS asks: **Settings → Privacy & Security → Developer Mode → On**, then restart the phone.
5. Plug in the iPhone, pick it as the run destination, press **Run**.
6. First launch will say *Untrusted Developer* → **Settings → General → VPN & Device Management → your Apple ID → Trust**.

Free signing lasts **7 days**. Run it from Xcode again (or refresh through AltStore) to renew.

### Making an .ipa on the Mac instead

1. Set the destination to **Any iOS Device (arm64)** → *Product → Archive*.
2. In the Organizer: *Distribute App → Custom → Copy App*, choose a folder.
3. Put `LoveCounter.app` inside a folder named `Payload`, then zip `Payload`.
4. AirDrop the `.ipa` to the phone and install it with AltStore.

---

## Option B — build in the cloud (no Mac needed)

`.github/workflows/build-ipa.yml` builds an unsigned `.ipa` on GitHub's macOS runner. Skip it if you built above.

1. Create a new **private** repository on GitHub and upload this folder (GitHub Desktop → *Add local repository* → *Publish*).
2. Open the **Actions** tab → *Build unsigned IPA* → **Run workflow**.
3. Wait ~3 minutes, open the finished run, download the **LoveCounter-ipa** artifact, and unzip it. You get `LoveCounter.ipa`.
4. Install it with AltStore (next section).

If the workflow fails, the log tells you which step. The project targets iOS 17 and builds with the Xcode that ships on `macos-15`.

---

## Installing with AltStore

On the iPhone: **Settings → Privacy & Security → Developer Mode → On**, then restart. (Required on iOS 16+ for sideloaded apps.)

1. Run **AltServer** on your PC/Mac and keep the iPhone on the same Wi-Fi.
2. AltServer tray icon → *Install AltStore* → your device → enter your Apple ID.
3. On the iPhone, open **AltStore → My Apps → +** and pick `LoveCounter.ipa`.
4. When iOS says *Untrusted Developer*: **Settings → General → VPN & Device Management → your Apple ID → Trust**.

Free Apple ID limits: 3 sideloaded apps, 10 new App IDs per week, and apps expire after **7 days**. AltStore refreshes them automatically when it can reach AltServer on the same network (enable *Background Refresh* for AltStore).

> If installation fails with "Unable to Install", another app already uses `com.lovecounter.app`. Change both bundle identifiers (app + `.widget`) and rebuild.

---

## The widget caveat

App Groups — the mechanism that lets a widget read the app's data — are **not available on a free Apple ID**, and AltStore signs with a free Apple ID. So:

- The app and the widget each keep their own copy of the start date.
- After adding the widget: **long-press it → Edit Widget → Start date → pick the same date**.
- The widget then works forever on its own, including the next auto milestone (anniversary, 100-day mark).

The widget still shows the correct countdown and milestone because those are calculated from the date alone.

**If you ever get a paid Apple Developer account**, you can make them share data:

1. Add the **App Groups** capability to *both* targets and create a group, e.g. `group.com.yourname.lovecounter`.
2. In `Shared/LoveStore.swift`, set:
   ```swift
   static let appGroupID: String? = "group.com.yourname.lovecounter"
   ```
3. Add an `AppGroup.entitlements` file to both targets with that group, and set `CODE_SIGN_ENTITLEMENTS` for each target.

The widget prefers shared data whenever it exists, so no other code changes are needed. The "Widget" section in Settings will then say it is synced automatically.

---

## How the count works

- **Day 1 is the start date.** If you started on 14 Feb, then 14 Feb shows `1 day together`.
- Counting is by **calendar day in your current time zone**, not by 24-hour blocks, so the number changes at midnight.
- Yearly anniversaries use the same month/day. A Feb 29 start falls back to Feb 28 in non-leap years.
- Monthly anniversaries are skipped when they coincide with a full year, and are clamped to the last day of shorter months (started on the 31st → the 30th in April).
- "Every 100 days" milestones fire on days 100, 200, 300…

If you would rather have day 0 on the first day, change `daysTogether` in `Shared/DateMath.swift` to drop the `+ 1`.

---

## Making it yours

| What | Where |
|---|---|
| Names, start date | in the app (Settings) |
| App name on the Home Screen | `INFOPLIST_KEY_CFBundleDisplayName` in the project settings |
| Bundle identifier | `LOVECOUNTER_ID` in the project's Build Settings |
| Colours and gradients | `LoveCounter/Theme.swift` |
| Emoji choices in the picker | `emojis` array in `AddEditSpecialDayView.swift` |
| App icon | edit `Tools/make-icon.ps1`, run it, or drop your own `AppIcon-1024.png` into `LoveCounter/Assets.xcassets/AppIcon.appiconset/` |

---

## Troubleshooting

**"Unable to Install LoveCounter"** — bundle ID clash or the widget identifier isn't the app identifier + `.widget`. Change both and rebuild.

**Widget says "Set a start date"** — it hasn't been configured yet. Long-press → *Edit Widget* → *Start date*.

**Widget count is stale** — iOS decides when widgets refresh (usually around midnight). Opening the app or re-saving the widget forces a reload.

**App disappears after a week** — free signing expired. Open AltStore and refresh, or reinstall.

**Xcode: "No such module" / signing error** — select your team in *Signing & Capabilities* for **both** targets; the widget needs its own signing entry.

---

Made for two. ❤️
