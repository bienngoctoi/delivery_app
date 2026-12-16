# Repository Guidelines

## Project Structure & Module Organization

- Keep screens, routes, and Cubits or BLoCs together under `lib/features/`. Use `lib/features/orders/` as an example.
- Put app configuration and routing in `lib/app/`, networking and storage in `lib/core/`, and reusable widgets and dialogs in `lib/shared/`.
- Keep models, repositories, and Retrofit API definitions in `lib/data/`. When adding a shared dependency, check the GetIt registrations in all four `lib/main_*.dart` entry points.
- Store images, icons, fonts, and sounds in `assets/`. Declare new asset directories and fonts in `pubspec.yaml`.

## Build, Test, and Development Commands

Run these commands from the repository root. Pair each flavor (`development`, `qc`, `staging`, or `production`) with its matching Dart entry point.

| Command | Purpose |
| --- | --- |
| `flutter pub get` | Install dependencies. |
| `flutter run --flavor development -t lib/main_development.dart` | Launch on a device or emulator. |
| `flutter build apk --debug --flavor development -t lib/main_development.dart` | Build a development APK. |
| `dart run build_runner build` | Regenerate Retrofit and JSON code after changing annotated sources. |
| `flutter analyze` | Check Dart code against `flutter_lints`. |
| `flutter test` | Run the full test suite. |

## Coding Style & Naming Conventions

Use two-space indentation and run `dart format` on changed Dart files. Use `snake_case` for filenames, `UpperCamelCase` for types, and `lowerCamelCase` for members. For example, define `LoginCubit` in `login_cubit.dart`. Regenerate tracked `*.g.dart` files and review their diffs. Avoid manual edits to generated code.

## Testing Guidelines

Use `flutter_test` and mirror the source layout under `test/`. Name files `*_test.dart`, such as `test/features/orders/orders_cubit_test.dart`. Cover successful and failed state transitions. For widget tests, call `tester.pumpWidget(...)` before checking the UI. The existing `test/widget_test.dart` is a counter placeholder that skips this step. No coverage threshold is configured.

## Commit & Pull Request Guidelines

The two existing commits use short, unprefixed subjects (`Initial commit` and `config ios`). Prefer a specific action, such as `Handle empty order lists`.

For review, describe the behavior change, link any related issue, and list the checks and flavors tested. Include screenshots for visible UI changes.
