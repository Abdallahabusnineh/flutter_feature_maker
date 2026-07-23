# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`flutter_feature_maker` is a **pure Dart command-line tool** (not a Flutter app) that scaffolds Flutter feature folders using clean architecture and built-in/custom templates. It has no Flutter SDK dependency — it only writes text files. The shipped product is the CLI executable `feature_maker` (declared under `executables:` in `pubspec.yaml`), whose entry point is `bin/feature_maker.dart`. The `package:flutter/material.dart` string inside `create_feature_service.dart` is generated *into the user's* project, not imported here.

## Commands

```bash
dart pub get                                 # install deps
dart test                                    # run all tests
dart test test/<file>_test.dart              # run a single test file
dart test --name "<substring>"               # run tests matching a name
dart analyze                                 # lint (rules in analysis_options.yaml -> package:lints)

# Run the CLI locally without global install:
dart run bin/feature_maker.dart <command> [args]

# Install/refresh the global `feature_maker` executable after code changes:
dart pub global activate --source path .

# End-to-end smoke test (creates 20 real feature folders in CWD):
./script_test.sh      # requires `feature_maker` on PATH; pipes stdin answers into `create`
```

Commands: `create`, `config`, `save-template`, `list-templates`, `show-template`, `delete-template`, `list-state-management`, `help`.

## Architecture

Strict 4-layer clean architecture under `lib/src/`. Dependencies point inward toward `domain`; outer layers depend on domain **interfaces**, never concretions.

- `domain/` — pure entities (`Template`, `Feature`, `StateManagementOption`, `StorageScope`) and repository interfaces (`i_file_system.dart`, `i_template_repository.dart`, `i_user_input.dart`, `i_config_repository.dart`). No `dart:io`, no framework code.
- `infrastructure/` — concrete implementations of the domain interfaces using `dart:io`/JSON: `FileSystemImpl`, `JsonTemplateRepository`, `JsonConfigRepository`, `TerminalInputImpl`, `StateManagementRegistry`, `StorageService`.
- `application/` — stateless services orchestrating domain logic, one per use case (`CreateFeatureService`, `SaveTemplateService`, `ListTemplatesService`, `DeleteTemplateService`, `ListStateManagementService`, `ConfigService`), plus two pure helpers: `StateManagementBoilerplate` (generates the starter source for each state-management option) and `ArchitectureAdvisor` (flags mismatched template + state-management pairings). No I/O formatting.
- `cli/` — presentation. `commands/` holds one class per command (all extend `BaseCommand`, use the `args` package for flag parsing); `CommandRunner` dispatches; `CliPrinter`/`CliColors` handle formatted, colored terminal output.

### Dependency wiring

All dependencies are constructor-injected. There is no DI container — `bin/feature_maker.dart` instantiates the infrastructure impls and passes them to `CommandRunner`, which in turn builds each `BaseCommand` with the services it needs inside `_createCommand()`. To swap an implementation (e.g. storage), change the instantiation in `bin/feature_maker.dart`; nothing else needs to know.

### Adding a command

1. Create a class in `lib/src/cli/commands/` extending `BaseCommand`, define its `argParser` flags, implement `execute()`.
2. Add a `case` for it in `CommandRunner._createCommand()` (`lib/src/cli/command_runner.dart`), injecting the needed application services.
3. Add it to the help text in `CliPrinter`.

### Adding a state management option

1. Add an entry to `StateManagementRegistry` (`lib/src/infrastructure/state_management_registry.dart`) — the name and target folder.
2. Add a matching `case` to `StateManagementBoilerplate.filesFor()` (`lib/src/application/state_management_boilerplate.dart`) so the option scaffolds real starter files; the `default` branch generates nothing.
3. Optionally add a pairing rule to `ArchitectureAdvisor` if the option is only idiomatic for some templates.

## Key domain concepts

- **Storage scopes** (`StorageScope.global` / `local`) — templates and config each exist in two locations, resolved by `StorageService`:
  - Global: each OS's conventional config dir, computed by the pure, unit-tested `StorageService.resolveGlobalPath` — macOS `~/Library/Application Support/feature_maker/`, Linux `$XDG_CONFIG_HOME` or `~/.config/feature_maker/`, Windows `%APPDATA%\feature_maker\` (falls back to `%USERPROFILE%`). Files: `config.json`, `templates.json`.
  - Local: current working directory. Files: `.feature_maker_config.json`, `.feature_maker_templates.json`.
  - **Local always overrides global.** Feature-path resolution order: `--path` flag → local config → global config → default `lib/features/`.
- **`{STATE_MANAGEMENT}` placeholder** — templates use this token in folder paths; `CreateFeatureService` replaces it at generation time with the chosen state-management folder (e.g. `presentation/bloc`, `presentation/controllers` for getx).
- **Built-in vs custom templates** — built-ins (`Clean`, `MVC`, `MVVM`, `CLEAN_SIMPLE`) are defined in code; custom templates are persisted as JSON via `JsonTemplateRepository` into the global/local template files above.

## Conventions

- Generated folders/files use `snake_case`; generated Dart classes use `PascalCase`.
- Interactive commands re-prompt on invalid input rather than aborting; template names may contain spaces.
- Keep layer boundaries: business logic goes in `application/` services, all terminal output goes through `CliPrinter` (never raw `print` in services/commands).

See `ARCHITECTURE.md` and `README.md` for extended rationale and the full user-facing command reference.
