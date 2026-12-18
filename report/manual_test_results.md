# Manual test — Android emulator (18 Dec 2026)

Device: Android emulator, Pixel 7a profile, Android 15 (API 35), x86_64.
Build: debug APK, Flutter 3.38.3 / Dart 3.10.1.

| # | Step | Expected | Result |
|---|------|----------|--------|
| 1 | Add "Falafel lunch" ₪18.50 (Food), "Bus to university" ₪7 (Transport), "Electricity bill" ₪120 (Bills) | List and summary update at once | Pass — total ₪145.50, three category bars (`01_list.png`) |
| 2 | Tap wifi icon (offline), add "Notebook" ₪15 (Education) | Banner shows 1 change waiting | Pass — "Offline · 1 change waiting to sync" |
| 3 | Pull to refresh | SnackBar "Offline — …" | Pass — "Offline — 1 change(s) saved on this device" (`03_offline_banner_snackbar.png`) |
| 4 | Swipe-delete "Bus to university" | Disappears at once, pending rises | Pass — total ₪153.50, "2 changes waiting to sync" (`04_after_swipe_delete.png`) |
| 5 | Tap wifi icon (online) | SnackBar "Synced: … sent", banner disappears | Pass — "Synced: 2 sent, 0 received", no banner (`05_after_sync.png`) |
| 6 | Force-stop and reopen the app | Data still there (SQLite) | Pass — same 3 expenses and ₪153.50 |
| 7 | Month arrows; amount `abc`; empty title | Months change; error messages | Pass — Feb 2027 / Nov 2026 empty states; "Enter a valid amount, e.g. 12.50" (`02_validation_error_amount.png`); "Please enter a title." (`02b_validation_error_title.png`) |

Bug found in this run and fixed: the selected category chip drew its
checkmark over the category icon (fixed with `showCheckmark: false`).
