# TASK
You are a senior mobile engineer and UI designer. Build a complete smartwatch companion app called **OhMyWatch** (controls the "Demo Watch" watch). It is similar in purpose to Apple's Watch app or Galaxy Wearable, with an original identity. It is NOT a sleep tracker or a fitness-only app.

If a reference image is attached, use it for visual style only (dark bento cards, circular icon buttons, floating bottom bar). Do not copy its content.

# TECH STACK
- Flutter (latest stable), Dart, Android and iOS
- **Cupertino only**: use `CupertinoApp.router` with a dark `CupertinoThemeData`. Do not use Material widgets or import `package:flutter/material.dart`
- State: Riverpod. Routing: go_router with `CupertinoPage`. Charts: fl_chart. Icons: `CupertinoIcons`
- Font: Quicksand via google_fonts, applied through `CupertinoTextThemeData`
- Widget mapping: `CupertinoPageScaffold`, `CupertinoSliverNavigationBar`, `CupertinoSliverRefreshControl`, `CupertinoButton`, `CupertinoSwitch`, `CupertinoSlider`, `CupertinoSlidingSegmentedControl` (face categories), `CupertinoSearchTextField`, `CupertinoListSection.insetGrouped` (Settings, Notifications, Permissions), `showCupertinoModalPopup` with `CupertinoActionSheet` (confirmations), `CupertinoAlertDialog`, `CupertinoDatePicker` (Do Not Disturb times), `CupertinoActivityIndicator`, `CupertinoTextField`
- Native iOS behavior on both platforms: swipe-back gesture, large titles on root tabs, bouncing scroll
- Where Cupertino has no equivalent (cards, floating nav bar, toast, progress bars), build custom widgets
- No real Bluetooth. Create a `WatchService` interface and a `MockWatchService` with simulated delays, progress and errors, so real BLE can replace it later
- Persist settings with shared_preferences

# STRUCTURE
lib/
  core/      theme, tokens, router
  data/      models, watch_service, mock_watch_service
  widgets/   shared components
  features/  onboarding, home, device, faces, apps, notifications, health, find, settings, update

# DESIGN TOKENS
Colors
- bg #12161C | card #1F242B | cardTop #242A32 | border white 6%
- textPrimary #FFFFFF | textSecondary #9AA0A8
- lime #C9F73A | green #6BF54A | blue #2196E8 | coral #F26464 | pink #F5004F | yellow #F5F56A
Type (Quicksand)
- hero 36/600 | title 24/600 | cardTitle 18/600 | body 15/500 | caption 12/500
Shape and spacing
- card radius 24 | pill radius 999 | screen padding 16 | card gap 8 | card padding 16
- icon button: 44x44 circle, 1px border, 20px icon
- card gradient: cardTop to card, top to bottom

# SHARED COMPONENTS
- AppCard (optional icon, title, arrow button, child)
- SquareCard (title top-left, icon top-right, value and caption at bottom)
- CircleIconButton
- PageHeader (Cupertino navigation bar with circular back button)
- FloatingNavBar: pill, 4 items (Home, Faces, Apps, Settings), active item = white circle with dark icon
- BatteryRing (animated arc, percentage in center)
- MiniStatBar (label + colored progress)
- SegmentedStorageBar with legend
- PrimaryButton (lime, dark text), SecondaryButton (outlined), DangerButton (pink)
- WatchPreview (round watch drawn in code, renders the selected face)
- ConfirmSheet, AppToast, EmptyState

# SCREENS
## 1. Splash
Logo, watch illustration, "Get Started". Skip to Home if already paired.

## 2. Pairing
Pulsing radar rings, "Searching for watches...", after 2s show device card "Demo Watch" with "Pair" button. Progress while pairing. "Pair manually" opens a code input sheet. No device after 10s: error with "Try Again".

## 3. Permissions
Rows with explanation and toggle: Bluetooth (required), Notifications, Location, Health Data. "Continue" is disabled until Bluetooth is on. Permissions are simulated.

## 4. Home
Top to bottom:
1. Avatar (left), notification bell (right)
2. Hero card: BatteryRing 78% around WatchPreview, "Demo Watch", green "Connected" dot, "Synced 2 min ago"
3. Two SquareCards: "Find Watch", "Silent Mode" (toggle)
4. "Watch Faces" card: horizontal row of 5 round previews, active has lime border
5. "Device Status" card: 4 MiniStatBars, tap opens screen 5
6. "Health Today" card: heart rate, steps
7. Update banner when an update exists
Pull to refresh triggers sync.

## 5. Device Status
- Summary: battery 78%, bars for Battery, Storage, Memory, Signal
- Lime 24-hour battery line chart, "About 2 days left"
- Storage: 12 of 32 GB, segments Apps, Music, Photos, System
- "Restart Watch" button with confirmation

## 6. Watch Faces
Large preview, category chips (Digital, Analog, Sport, Minimal), 3-column grid with 12 faces drawn in code. Buttons "Set as Watch Face" and "Customize".

## 7. Face Editor
Live preview, 6 color swatches, 3 dial styles, 4 complication slots (Weather, Steps, Battery, Calendar, None) picked in a bottom sheet. "Save" and "Reset". Warn on leaving with unsaved changes.

## 8. Apps
Installed count, storage bar, "On Your Watch" list (icon, name, size, toggle, swipe to uninstall with confirmation), "Available to Install" list with "Install" button and progress state. Search field.

## 9. Notifications
Master toggle "Mirror phone notifications". Per-app toggles: Messages, Calls, Email, Calendar. Vibration strength slider. Do Not Disturb schedule with start and end time. Children are disabled when master is off.

## 10. Health
Heart rate card with coral bar chart (14 days), SquareCards: Steps, Calories, Sleep, Blood Oxygen. Show "Data is informational, not medical advice".

## 11. Find Watch
Stylized map placeholder drawn in code, last known location, distance. "Play Sound" (toggles to "Stop"), "Lost Mode" with confirmation.

## 12. Settings
Grouped rows: Display & Brightness (slider, always-on toggle), Sound & Vibration, Battery Saver, Connectivity, Security (PIN), About (name, model, firmware, serial). DangerButton "Unpair Watch" opens ConfirmSheet, then returns to Pairing and clears data.

## 13. Software Update
Version 2.1.0, 340 MB, release notes, "Download and Install", progress ring with stages Downloading, Installing, Restarting. Block when battery < 50% and explain why.

# GLOBAL STATES
- Disconnected: banner with "Reconnect", watch controls disabled
- Syncing: spinner and progress
- Low battery (< 20%): warning card
- Update failed: message and "Try Again"
- Empty app list: EmptyState
Add a hidden debug sheet (long press the avatar) to trigger each state.

# MOTION
Page transitions 250ms ease-out, animated battery ring and charts on first load, pulsing radar, light haptics on toggles and main buttons.

# ACCESSIBILITY
Touch targets at least 44px, semantic labels on icon buttons, text scaling up to 1.3x without overflow.

# WORK ORDER
1. Project setup, tokens, theme
2. Shared components
3. Models and MockWatchService
4. Screens 1-4, then 5-13
5. Global states and motion
Work through all steps without stopping for approval. Do not leave TODOs, placeholder screens or dead buttons.

# ACCEPTANCE CRITERIA
- `flutter analyze` reports no issues and the app runs
- All 13 screens are reachable and every control does something
- Changing the watch face updates Home immediately
- No overflow on a 360x640 screen
- Values are consistent across screens (battery, storage, device name)
- Finish with a short README: how to run, structure, how to plug in real BLE