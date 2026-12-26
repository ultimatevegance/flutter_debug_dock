# Working on Debug Dock

The Dart workspace contains the core Flutter package, optional adapters for Dio, Bloc and Riverpod, and an offline playground. Install Flutter 3.47 or newer and run the checks from the root.

```sh
./tool/check.sh
```

The script resolves the workspace, checks formatting, runs static analysis and tests each component from its own directory. Use the package directory when running individual widget tests so Flutter includes its assets.

```sh
cd packages/flutter_debug_dock
flutter test test/collectors/http_overrides_test.dart
```

## Update translations

Edit the English template and the matching ARB files in `packages/flutter_debug_dock/lib/src/l10n` or `example/lib/l10n`. Keep placeholder names consistent. Leave captured data, API names and app-supplied strings intact. Regenerate the Dart files from the repository root and include them in the change.

```sh
(cd packages/flutter_debug_dock && flutter gen-l10n)
(cd example && flutter gen-l10n)
./tool/check.sh
```

When adding a language, include its native name in `dockLanguageName` and extend the language tests. Check the dock, an inspection overlay and a confirmation dialog on a narrow screen.

## Update the website

GitHub Pages serves `docs/` directly. Edit both languages in `tool/site.html.erb` and the page titles and descriptions in `tool/build_site.rb`. Run these commands from the repository root with Ruby:

```sh
ruby tool/build_site.rb
ruby tool/build_site.rb --check
```

Include the generated `docs/index.html`, `docs/zh/index.html` and `docs/sitemap.xml` in the change. The check reports stale files without writing to them. Preview both pages and test the language switch with and without JavaScript.

## Try a change

From the repository root, run `flutter pub get`, then `cd example` and `flutter run`. See the [playground guide](example/README.md) for reproducible examples. Use mock data for screenshots and issue reports.

## Publish a release

Each package has its own [GitHub Actions workflow](https://github.com/ultimatevegance/flutter_debug_dock/actions). A new stable version tag releases one package. Regular pushes to `main` and pull requests only run CI.

| Package | Tag format | Rehearse on GitHub |
| --- | --- | --- |
| `flutter_debug_dock` | `vX.Y.Z` | [Publish Debug Dock](https://github.com/ultimatevegance/flutter_debug_dock/actions/workflows/publish-core.yml) |
| `flutter_debug_dock_dio` | `dio-vX.Y.Z` | [Publish Debug Dock for Dio](https://github.com/ultimatevegance/flutter_debug_dock/actions/workflows/publish-dio.yml) |
| `flutter_debug_dock_bloc` | `bloc-vX.Y.Z` | [Publish Debug Dock for Bloc](https://github.com/ultimatevegance/flutter_debug_dock/actions/workflows/publish-bloc.yml) |
| `flutter_debug_dock_riverpod` | `riverpod-vX.Y.Z` | [Publish Debug Dock for Riverpod](https://github.com/ultimatevegance/flutter_debug_dock/actions/workflows/publish-riverpod.yml) |

1. Update the package’s `pubspec.yaml` version. Put a non-empty `## X.Y.Z` section first in its `CHANGELOG.md`. This section becomes the GitHub Release notes.
2. Run `./tool/check.sh`. Review the example, screenshots and files included in the package using the applicable command below.

```sh
dart pub publish --dry-run -C packages/flutter_debug_dock
dart pub publish --dry-run -C packages/flutter_debug_dock_dio
dart pub publish --dry-run -C packages/flutter_debug_dock_bloc
dart pub publish --dry-run -C packages/flutter_debug_dock_riverpod
```

3. Merge the change into `main`. To rehearse, open the package workflow and select **Run workflow**. This runs both Flutter versions, validates the package and inspects the archive. Manual runs cannot upload to pub.dev or create a GitHub Release.
4. To publish, tag the tested commit on `main` and push only that tag. Replace `X.Y.Z` with the actual version. Use the matching prefix from the table for an adapter.

```sh
git switch main
git pull --ff-only
tag=vX.Y.Z
git tag -a "$tag" -m "$tag"
git push origin "refs/tags/$tag"
```

The workflow checks the tag, package name and changelog, runs the CI matrix, then calls the [Dart publishing workflow](https://github.com/dart-lang/setup-dart/blob/main/.github/workflows/publish.yml). A successful upload creates a GitHub Release. The core package owns the repository’s **Latest** badge. If an adapter needs a new core version, publish the core first and confirm the version resolves from pub.dev outside the workspace.

If the upload succeeds but the GitHub Release step fails, use **Re-run failed jobs** on that run. Published versions are immutable. Fix package contents in a new version.

### Adding a new adapter

The [Dart publishing guide](https://dart.dev/tools/pub/automated-publishing) requires a first publication from the CLI for a new package name. Validate the package, publish its first version from the tested commit and confirm it installs from pub.dev. Add its release tag and GitHub Release before enabling its tag workflow. Then configure pub.dev automated publishing and the matching GitHub environment policy for future versions.

### Maintainer settings

For each package, enable [pub.dev automated publishing](https://dart.dev/tools/pub/automated-publishing) with short-lived GitHub OIDC credentials. Allow only push events from `ultimatevegance/flutter_debug_dock` in the `pub.dev` environment. Keep its deployment policies restricted to the corresponding tag patterns.

| Package settings | Tag pattern on pub.dev | Allowed tag in the GitHub environment |
| --- | --- | --- |
| [Debug Dock](https://pub.dev/packages/flutter_debug_dock/admin#github-actions) | `v{{version}}` | `v*.*.*` |
| [Dio](https://pub.dev/packages/flutter_debug_dock_dio/admin#github-actions) | `dio-v{{version}}` | `dio-v*.*.*` |
| [Bloc and Cubit](https://pub.dev/packages/flutter_debug_dock_bloc/admin#github-actions) | `bloc-v{{version}}` | `bloc-v*.*.*` |
| [Riverpod](https://pub.dev/packages/flutter_debug_dock_riverpod/admin#github-actions) | `riverpod-v{{version}}` | `riverpod-v*.*.*` |

Treat permission to push release tags as permission to publish. If you add more contributors with write access, restrict release tag creation with a GitHub ruleset. Keep personal Dart credentials out of the repository and Actions secrets.
