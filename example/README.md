# Debug Dock Lab

Explore Debug Dock with an offline Flutter app. Its Dio adapter returns sample data for every environment, so no server or API key is needed.

Run these commands from the repository root with a simulator or device connected.

```sh
flutter pub get
cd example
flutter run
```

## Three things to try

1. Tap **GET 200 JSON**, **Slow 320ms** and **POST 500 Error**. Open **Open Dock → Network** and inspect the checkout response.
2. Tap **Emit Console Logs**, then open **Console**. Filter by severity and expand the stack trace.
3. Open **Widget Inspector**, tap a color swatch and pin a reference to measure a gap. Try **Color Loupe** on the same swatch.

The playground explicitly enables the overlay. Use the default debug-only settings in your own apps.
