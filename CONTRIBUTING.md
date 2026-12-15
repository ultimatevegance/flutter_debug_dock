# Working on Debug Dock

The Dart workspace contains the core Flutter package, the optional Dio interceptor and an offline playground. Install Flutter 3.47 or newer and run the checks from the root.

```sh
./tool/check.sh
```

The script resolves the workspace, checks formatting, runs static analysis and tests each component from its own directory. Use the package directory when running individual widget tests so Flutter includes its assets.

```sh
cd packages/flutter_debug_dock
flutter test test/collectors/http_overrides_test.dart
```

## Try a change

From the repository root, run `flutter pub get`, then `cd example` and `flutter run`. See the [playground guide](example/README.md) for reproducible examples. Use mock data for screenshots and issue reports.

## Before publishing

Check each package’s version, changelog, screenshots and example. Review the files printed by both commands.

```sh
dart pub publish --dry-run -C packages/flutter_debug_dock
dart pub publish --dry-run -C packages/flutter_debug_dock_dio
```

Publish the core package first. Check that pub.dev can resolve its new version outside the workspace before publishing the Dio adapter. Verify the two packages in a fresh app and tag the tested commit.
