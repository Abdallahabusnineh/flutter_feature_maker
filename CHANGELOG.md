# Changelog

## 1.0.0

Initial release.

- Generate Flutter feature folders from built-in templates (Clean, MVC, MVVM,
  CLEAN_SIMPLE) and custom saved templates.
- State management support: bloc, cubit, provider, riverpod, getx, with the
  `{STATE_MANAGEMENT}` placeholder.
- Global and local storage scopes for templates and configuration; local
  overrides global. Global storage uses each OS's conventional config
  directory (macOS Application Support, Linux XDG/`~/.config`, Windows
  `%APPDATA%`).
- Non-interactive `create` via `--name`, `--template`, `--state`, `--path`,
  and `--force`; interactive prompts when flags are omitted.
- `config`, `save-template`, `list-templates`, `show-template`,
  `delete-template`, `list-state-management`, `version`, and `help` commands.
- Feature-name validation, existing-feature guard, and proper process exit
  codes for scripting/CI.
