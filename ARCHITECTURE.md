# Architecture Documentation

## Overview

This document describes the clean architecture implementation of the Flutter Feature Maker CLI tool.

## Layer Structure

### 1. Domain Layer (`lib/src/domain/`)

**Purpose**: Contains business logic and entities - the core of the application.

**Components**:

- **Entities**: Pure business objects

  - `Template`: Represents a feature template
  - `Feature`: Represents a feature to be created
  - `StateManagementOption`: Represents a state management choice
  - `StorageScope`: Global vs. local storage location

- **Repository Interfaces**: Define contracts for data operations
  - `ITemplateRepository`: Template storage operations
  - `IConfigRepository`: Configuration storage operations
  - `IFileSystem`: File system operations
  - `IUserInput`: User input operations

**Rules**:

- No dependencies on outer layers
- Pure business logic only
- Framework-agnostic

### 2. Infrastructure Layer (`lib/src/infrastructure/`)

**Purpose**: Implements domain interfaces with concrete implementations.

**Components**:

- `FileSystemImpl`: Implements `IFileSystem` using `dart:io`
- `JsonTemplateRepository`: Implements `ITemplateRepository` using JSON storage
- `JsonConfigRepository`: Implements `IConfigRepository` using JSON storage
- `TerminalInputImpl`: Implements `IUserInput` using `stdin/stdout`
- `StateManagementRegistry`: Registry of state management options
- `StorageService`: Resolves global/local storage paths per OS (global config
  dir vs. current working directory)

**Rules**:

- Depends on domain layer
- Implements domain interfaces
- Contains framework-specific code

### 3. Application Layer (`lib/src/application/`)

**Purpose**: Contains use cases and business services that orchestrate domain logic.

**Components**:

- `CreateFeatureService`: Handles feature creation logic
- `SaveTemplateService`: Handles template saving logic
- `DeleteTemplateService`: Handles template deletion logic
- `ListTemplatesService`: Handles template listing logic
- `ListStateManagementService`: Handles state management listing logic
- `ConfigService`: Resolves and persists the feature output path
- `StateManagementBoilerplate`: Pure generator of the starter source files for
  each state-management option (BLoC/Cubit/Provider/Riverpod/GetX)
- `ArchitectureAdvisor`: Pure rules that flag conceptually mismatched
  template + state-management pairings (non-blocking)

**Rules**:

- Depends on domain layer
- Orchestrates business logic
- No UI concerns

### 4. CLI Layer (`lib/src/cli/`)

**Purpose**: Presentation layer - handles user interaction and output formatting.

**Components**:

- **Commands**: Command pattern implementations

  - `CreateCommand`: Create feature command
  - `ConfigCommand`: Manage tool configuration (feature path)
  - `SaveTemplateCommand`: Save template command
  - `ListTemplatesCommand`: List templates command
  - `ShowTemplateCommand`: Show template details command
  - `DeleteTemplateCommand`: Delete a custom template command
  - `ListStateManagementCommand`: List state management command
  - `HelpCommand`: Display help command

- **Utilities**:
  - `CliPrinter`: Formatted output to terminal
  - `CliColors`: ANSI color codes
  - `CommandRunner`: Main command dispatcher

**Rules**:

- Depends on application and infrastructure layers
- Handles user interaction
- Formats output

## Dependency Flow

```
CLI Layer
    ↓
Application Layer
    ↓
Domain Layer (Interfaces)
    ↑
Infrastructure Layer (Implementations)
```

## Design Patterns Used

### 1. Repository Pattern

- Abstracts data storage operations
- Easy to switch storage mechanisms (JSON → Database)
- Located in: Domain repositories, Infrastructure implementations

### 2. Dependency Injection

- Dependencies injected through constructors
- Loose coupling between layers
- Example: `CommandRunner` receives all dependencies

### 3. Command Pattern

- Each command is a separate class
- Single responsibility
- Easy to add new commands
- Located in: `lib/src/cli/commands/`

### 4. Strategy Pattern

- Different state management strategies
- Flexible selection at runtime
- Located in: `StateManagementRegistry`

### 5. Service Layer Pattern

- Business logic encapsulated in services
- Reusable across different commands
- Located in: `lib/src/application/`

## SOLID Principles Applied

### Single Responsibility Principle (SRP)

- Each class has one reason to change
- Example: `CliPrinter` only handles output formatting
- Example: `CreateFeatureService` only handles feature creation

### Open/Closed Principle (OCP)

- Open for extension, closed for modification
- New commands can be added without modifying existing code
- New state management options can be added to registry

### Liskov Substitution Principle (LSP)

- Implementations can be substituted for interfaces
- Example: Any `IFileSystem` implementation works with services

### Interface Segregation Principle (ISP)

- Interfaces are focused and specific
- Example: `IUserInput`, `IFileSystem`, `ITemplateRepository` are all focused

### Dependency Inversion Principle (DIP)

- High-level modules don't depend on low-level modules
- Both depend on abstractions (interfaces)
- Example: Services depend on `IFileSystem`, not `FileSystemImpl`

## Testing Strategy

### Unit Tests

- Domain entities: Pure logic testing
- Services: Business logic testing with mocks
- Commands: Interaction testing with mocks

### Integration Tests

- End-to-end command execution
- File system operations
- Template storage

### Mock Implementations

Easy to create mocks for:

- `IUserInput`: Mock user responses
- `IFileSystem`: In-memory file system
- `ITemplateRepository`: In-memory template storage

## Extension Points

### Adding a New Command

1. Create command class in `lib/src/cli/commands/`
2. Extend `BaseCommand`
3. Implement `execute()` method
4. Add case to `CommandRunner._createCommand()`

### Adding a New State Management Option

1. Add entry to `StateManagementRegistry._options` (name + folder).
2. Add a matching `case` to `StateManagementBoilerplate.filesFor()` so the
   option scaffolds starter files instead of an empty folder.
3. Optionally add a pairing rule to `ArchitectureAdvisor` if the option is only
   idiomatic for certain templates.

### Adding a New Service

1. Create service in `lib/src/application/`
2. Inject dependencies via constructor
3. Use in commands as needed

### Changing Storage Mechanism

1. Create new implementation of `ITemplateRepository`
2. Update dependency injection in `bin/feature_maker.dart`
3. No other changes needed

## Benefits of This Architecture

1. **Testability**: Easy to test each layer in isolation
2. **Maintainability**: Clear separation of concerns
3. **Scalability**: Easy to add new features
4. **Flexibility**: Easy to swap implementations
5. **Readability**: Clear structure and responsibilities
6. **Reusability**: Services can be used across commands

## Directory Structure

```
lib/
├── src/
│   ├── domain/                        # Domain Layer
│   │   ├── entities/
│   │   │   ├── template.dart
│   │   │   ├── feature.dart
│   │   │   ├── state_management_option.dart
│   │   │   └── storage_scope.dart
│   │   └── repositories/
│   │       ├── i_template_repository.dart
│   │       ├── i_config_repository.dart
│   │       ├── i_file_system.dart
│   │       └── i_user_input.dart
│   │
│   ├── infrastructure/                # Infrastructure Layer
│   │   ├── file_system_impl.dart
│   │   ├── json_template_repository.dart
│   │   ├── json_config_repository.dart
│   │   ├── terminal_input_impl.dart
│   │   ├── state_management_registry.dart
│   │   └── storage_service.dart
│   │
│   ├── application/                   # Application Layer
│   │   ├── create_feature_service.dart
│   │   ├── save_template_service.dart
│   │   ├── delete_template_service.dart
│   │   ├── list_templates_service.dart
│   │   ├── list_state_management_service.dart
│   │   ├── config_service.dart
│   │   ├── state_management_boilerplate.dart
│   │   └── architecture_advisor.dart
│   │
│   ├── cli/                           # CLI Layer
│   │   ├── commands/
│   │   │   ├── base_command.dart
│   │   │   ├── create_command.dart
│   │   │   ├── config_command.dart
│   │   │   ├── save_template_command.dart
│   │   │   ├── list_templates_command.dart
│   │   │   ├── show_template_command.dart
│   │   │   ├── delete_template_command.dart
│   │   │   ├── list_state_management_command.dart
│   │   │   └── help_command.dart
│   │   ├── colors.dart
│   │   ├── printer.dart
│   │   └── command_runner.dart
│   │
│   ├── utils/                         # Utilities
│   │   ├── string_utils.dart
│   │   └── path_validator.dart
│   │
│   └── version.dart                   # Package version constant
│
bin/
└── feature_maker.dart                 # Entry Point
```

## Key Design Decisions

### 1. Why interfaces in domain?

- Allows domain to define what it needs without knowing implementation details
- Enables easy testing with mocks
- Follows dependency inversion principle

### 2. Why separate printer class?

- Single responsibility for output formatting
- Easy to change output format (JSON, XML, etc.)
- Consistent styling across commands

### 3. Why command pattern?

- Easy to add new commands
- Each command is independent
- Easy to test in isolation

### 4. Why service layer?

- Reusable business logic
- Commands stay thin (orchestration only)
- Business logic separated from presentation

### 5. Why registry for state management?

- Centralized configuration
- Easy to extend
- Type-safe access to options

## Maintenance Guidelines

1. **Adding Features**: Start with domain entities, then services, then commands
2. **Fixing Bugs**: Identify the layer, fix in appropriate service/implementation
3. **Refactoring**: Respect layer boundaries, update interfaces if needed
4. **Testing**: Write tests for each layer independently

---

This architecture ensures the tool is maintainable, testable, and ready for production use.
