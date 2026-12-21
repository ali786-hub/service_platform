# Mobile Application (Flutter)

The cross-platform Flutter mobile client (Android & iOS) lives in this directory.

## Android lab on a physical phone

Open this `mobile` folder in Android Studio. Run the [Taskly backend](../backend/README.md) on the PC. Connect your phone with USB debugging, or pair it in Android Studio over Wi-Fi, then select it as the target. For the local API, run `adb reverse tcp:8000 tcp:8000` after the phone appears in `adb devices`. If multiple devices are connected, specify the serial with `adb -s SERIAL reverse tcp:8000 tcp:8000`.

Select the **Taskly Cloud Lab** run configuration, or run:

```powershell
flutter run --dart-define=TASKLY_API_BASE_URL=http://127.0.0.1:8000
```

Use code `1234` in the local development sign-in. For a two-person workflow, sign in with separate test phone numbers. The worker needs to save a profile before responding to a job. For offline demos, run `flutter run` without the API URL.

The API URL is the FastAPI endpoint. Keep database credentials and Supabase keys out of the mobile project.
