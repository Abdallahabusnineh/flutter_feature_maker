# Roadmap — shipping `flutter_feature_maker` as a package CLI

Ordered so each phase unblocks the next; nothing later depends on redoing something earlier.

**Dependency summary:** Phase 0 → everything. Phase 1 before 3 (test the fixed behavior).
Phase 2 can overlap with 1 but reuses 1.3's validation. Phase 3 before 4.4 (CI needs tests).
Phase 5 anytime after 1.0.

**Suggested first PR:** Phase 0 + 1.1 — small, self-contained; turns this into a publishable
package skeleton with the debug line gone.

---

## Phase 0 — Make it a pure Dart package (foundation)

Unblocks publishing, fast tests, and installing without Flutter. Do this first.

- [x] 0.1 Rewrite `pubspec.yaml`: drop `flutter`, `flutter_test`, `cupertino_icons`; add `test` and `lints` as dev deps; keep `path`, `args`.
- [x] 0.2 Remove `publish_to: "none"`; set a real `description`. `repository`/`homepage` left as commented TODO (need the real repo URL).
- [x] 0.3 Delete `lib/main.dart` (demo counter app) and `test/widget_test.dart` (tests the demo).
- [x] 0.4 Remove the `flutter:` section; verify `dart pub get` + `dart run bin/feature_maker.dart help` works.
- [x] 0.5 Update `analysis_options.yaml` to `include: package:lints/recommended.yaml`; run `dart analyze` → clean.

## Phase 1 — Correctness fixes (bugs users hit today)

Ship-blockers for trust.

- [x] 1.1 Remove the `print('DEBUG: State folder fallback...')` in `create_feature_service.dart:305`.
- [x] 1.2 Replace silent `catch (_) {}` (create service + `_loadTemplatesFromScope`) with real error surfacing — a corrupt file or failed write must not report success.
- [x] 1.3 Validate the feature name in `create` (`PathValidator.validateFeatureName`) — reject empty/invalid, re-prompt interactively (abort on EOF to avoid infinite loop).
- [x] 1.4 Handle "feature already exists": abort with a clear message unless `--force`/`-f` is passed.
- [x] 1.5 Merged the two byte-identical generators (`_createViewModelFiles` + `_createControllerFiles`) into one, removed the swallowing try/catch, and dropped the `presentation/<sm>` fallback in `_createStateManagementFiles` so MVC/MVVM no longer spawn a stray `presentation/` folder. Locked in by the template × state-management matrix in Phase 3.

## Phase 2 — Non-interactive mode

Makes it usable in scripts/CI. Depends on Phase 1's validation.

- [x] 2.1 Added `--name/-n`, `--template/-t`, `--state/-s` to `create` (alongside `--path`). All provided → skip prompts; partial → prompt only for what's missing.
- [x] 2.2 Added `version` / `--version` / `-v` (reads `lib/src/version.dart`), handled before command dispatch.
- [x] 2.3 Interactive prompts now abort with a clear "pass --flag" message on EOF instead of hanging/looping (fixed the `_selectStateManagement` infinite recursion).
- [x] 2.4 Commands now exit non-zero on failure: `CliPrinter.error` sets `hadError`, and the runner exits 1 after a command returns with an error.

## Phase 3 — Tests (safety net)

Trivial once pure Dart. Do after Phase 1–2 to lock in fixed behavior.

- [x] 3.1 Unit tests: `PathValidator`, `StringUtils` (snake/pascal), placeholder replacement.
- [x] 3.2 Service tests for `CreateFeatureService` with an in-memory `IFileSystem` mock (`test/support/in_memory_file_system.dart`) — assert exact tree per template × state-management combo.
- [x] 3.3 Repository tests for `JsonTemplateRepository` (save/load/delete, global vs local override, legacy list format, corrupt-file FormatException). Enabled by making `StorageService` accept `globalPathOverride`/`localPathOverride`.
- [x] 3.4 `create` command tests driving a `FakeUserInput` — flag-driven, interactive, invalid inputs, and the duplicate/`--force` paths — asserting on `printer.hadError` and the generated tree.
- [x] 3.5 Cover the combos `script_test.sh` exercises (4 templates × 5 state mgmt) as automated cases.

## Phase 4 — Publishing polish

Required for a good pub.dev score.

- [x] 4.1 Added `LICENSE` (MIT, © 2026 Abdallah Abusnineh).
- [x] 4.2 Added `CHANGELOG.md` starting at `## 1.0.0`.
- [x] 4.3 Removed the scratch `SAVE_TEMPLATE_ANALYSIS.md`; kept `README.md` + `ARCHITECTURE.md`. Set `repository`/`homepage` in `pubspec.yaml`.
- [x] 4.4 GitHub Actions (`.github/workflows/ci.yaml`): format check + `dart analyze --fatal-infos` + `dart test` + `dart pub publish --dry-run`.
- [ ] 4.5 Run `dart pub publish --dry-run` and fix any warnings. **Left to the maintainer to run manually before publishing.**
- [x] 4.6 Added `example/README.md`.

## Phase 5 — Optional enhancements (post-1.0)

- [ ] 5.1 Generate non-empty boilerplate for bloc/cubit/state files (currently empty).
- [ ] 5.2 `--dry-run` flag to preview the tree without writing.
- [ ] 5.3 Config for custom file templates / a `{FEATURE_NAME}` token in templates.
