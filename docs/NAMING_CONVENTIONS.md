# Naming Conventions

Consistent naming improves readability and automated generation.

| Component        | Pattern                        | Example                 |
|------------------|--------------------------------|-------------------------|
| View             | <Feature><Screen>View          | `LoginView`             |
| ViewModel        | <Feature><Screen>ViewModel     | `LoginViewModel`        |
| UseCase          | <Verb><Entity>UseCase          | `LoginUseCase`          |
| Repository       | <Entity>Repository             | `AuthRepository`        |
| Service (Remote) | <Entity>RemoteService          | `AuthRemoteService`     |
| DTO              | <Entity>DTO                    | `LoginResponseDTO`      |
| Mapper           | <Entity>Mapper                 | `LoginResponseMapper`   |
| Protocol         | <Name>Protocol (if ambiguous)  | `AuthRepositoryProtocol`|
| Coordinator/Router| <Feature>Coordinator/Router    | `LoginCoordinator`      |
| Tests            | <TypeName>Tests                | `AuthRepositoryTests`   |

## Swift Guidelines
- Use `struct` for immutable value types (DTOs, domain entities).
- Use `class` for `ObservableObject` ViewModels (reference semantics + lifecycle).
- Use `enum` for finite states, errors, or namespace grouping.
- Avoid abbreviations unless ubiquitous (e.g., `URL`, `ID`).
- Protocol names reflect capability (e.g., `Fetching`, `Persisting`) when generic; otherwise use concrete `ContactRepositoryProtocol`.

## Errors
Define domain-specific error enums:
```swift
enum AuthError: Error { 
    case invalidCredentials
    case sessionExpired
    case network(Error)
    case decodingFailed
}
```
Wrap underlying errors to preserve context.

## File Splitting
- Split files when exceeding ~200 lines or mixing unrelated concerns.
- One primary type per file unless trivial extensions.

## Extensions
- Name extension files `<TypeName>+Extension.swift` or `<Topic>+Extension.swift`.

## Async Methods
- Prefer verbs: `load()`, `fetch()`, `execute()`, `refresh()`, `save()`.

## UseCase Naming
Format: `<Action><Entity>UseCase`
- Action verbs: `Load`, `Create`, `Update`, `Delete`, `Search`, `Sync`.

## ViewModel Published Properties
Use clear intention: `isLoading`, `errorMessage`, `email`, `password`, `isLoginEnabled`.

## Observability
If exposing derived states, prefix with computed semantics: `isFormValid`, `isEmptyState`. 
