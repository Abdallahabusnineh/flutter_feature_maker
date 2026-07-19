# Example

Install the CLI, then generate a feature.

```bash
dart pub global activate flutter_feature_maker
```

## Non-interactive

Generate a `Clean` architecture feature named `authentication` using `bloc`:

```bash
feature_maker create --name authentication --template Clean --state bloc
```

Produces:

```
lib/features/authentication/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── bloc/
    │   ├── authentication_bloc.dart
    │   ├── authentication_event.dart
    │   └── authentication_state.dart
    ├── screens/
    │   └── authentication_screen.dart
    └── widgets/
```

## Interactive

Run without flags and answer the prompts:

```bash
feature_maker create
```

## Other commands

```bash
feature_maker list-templates          # show built-in and custom templates
feature_maker save-template --local   # save a custom template for this project
feature_maker config --set-path lib/modules
feature_maker version
```
