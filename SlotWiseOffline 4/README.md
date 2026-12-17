# SlotWise Offline Demo

## Open
1. Extract `SlotWiseOffline.zip`.
2. Open `SlotWise.xcodeproj` in Xcode.
3. Choose an iPhone simulator (iOS 17 or later).
4. Press Run.

## Demo access
- Patient: enter any name and a 10-digit phone number.
- Doctor: choose a doctor and enter code `1234`.
- Admin: enter code `2468`.

## Included
- 16 sample doctors, including 3 General Physicians.
- 15-minute General Physician slots; 30-minute specialist slots.
- Morning 9:00 AM–12:30 PM; lunch 12:30–1:30 PM; afternoon 1:30–5:00 PM.
- Book from tomorrow onward.
- Patient booking history and cancellation.
- Doctor appointment list and mark completed.
- Doctor operation/emergency/unavailable time blocking.
- Admin overview, all appointments and add-doctor flow.
- Local SwiftData persistence on one device.

## Important limitations
This is an offline, single-device learning/demo app. It does NOT provide real multi-user real-time booking across different phones, secure production authentication, cloud patient records, push notifications, or server-side atomic booking. The demo doctor/admin access codes are not secure. Do not use real patient information. A shared backend (Firebase, Supabase, or your own server) is required for a production multi-user hospital system.

## Notes
The app requires Xcode and iOS 17+ because it uses SwiftData.
