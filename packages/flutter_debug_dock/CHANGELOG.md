## 0.2.1

- Search JSON keys and values in Network’s Request and Response tabs. Step through highlighted matches, including those inside collapsed objects and arrays. Clear the search to restore your folds.
- Expand or collapse the entire JSON tree. Tap a value to copy it, or long-press (right-click on desktop) to copy a value, key or path such as `items[0].id`.
- Search and copy use the same filtered preview as Copy Raw. The new controls are available in all nine dock languages.

## 0.2.0

- Inspect Bloc, Cubit and Riverpod activity in one read-only timeline with the optional `flutter_debug_dock_bloc` and `flutter_debug_dock_riverpod` observers.
- Search by event or type, focus on a single instance, filter errors, pause capture and copy a record as JSON.
- Keep the latest 200 records in memory by default. Select fields with `StateCollector(snapshot: ...)` to compare nested values. The default records metadata only.
- Use State Inspector in all nine dock languages. English remains the default.

## 0.1.2

- Switch the dock between English, Simplified Chinese, Traditional Chinese, Japanese, French, German, Spanish, Korean and Portuguese from the globe button. English is the default and fallback.
- Choose a starting language with `DebugKit(locale: ...)` or switch at runtime with `DebugKit.I.setLocale(...)`. The host app keeps its own language.
- Find built-in tools by their translated or English names. Logs, request payloads and app-provided labels keep their original text.
- Keep console and inspection actions accessible on narrow screens.

## 0.1.1

- Keep request status, transfer sizes and Copy URL visible on narrow screens and with larger text.
- Scroll past the URL and replay controls to read the response in a half-height dock. Back and the detail tabs stay within reach.
- Start each tab at the beginning of its content when switching from a scrolled request view.

## 0.1.0

- Open a floating debug dock over an existing Flutter app with light and dark themes.
- Inspect console errors, HTTP traffic, frame timings and platform channel calls.
- Pick widgets, measure spacing and sample colors on the running screen.
- Add environment presets, storage adapters, quick actions and custom tools.
- Filter common credential fields from network previews and cURL exports.
