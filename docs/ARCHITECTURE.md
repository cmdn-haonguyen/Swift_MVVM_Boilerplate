# Architecture

## Overview
This boilerplate applies a layered, testable architecture for SwiftUI apps:

```
SwiftUI View (UI Layer)
  ↕ (State binding / ObservableObject)
ViewModel (Presentation Logic)
  ↕ (protocol abstraction)
UseCase (Business/Application Logic)
  ↕ (protocol abstraction)
Repository (Data Orchestration)
  ↕
  ├─ Remote Service (API / URLSession)
  └─ Local Store (UserDefaults / Cache / Database)
```

Additional supporting layers:
- Routing (Lightweight coordinator / router helpers)
- Configuration (Environment & build configs)
- Theme (Design tokens: colors, typography)
- Shared Extensions & Utilities

## Design Principles
1. ViewModels remain UI-focused; they never talk to URLSession or decode JSON directly.
2. UseCases represent business flows (one verb + one entity) and encapsulate orchestration rules.
3. Repositories hide data source details (remote vs local) and perform merging/fallback.
4. Services implement concrete remote calls (APIClient) or persistence operations.
5. Dependency Injection uses factories / container – easy replacement with mocks in tests.
6. Async/await prioritized; Combine used only when streaming/reactive semantics are needed.
7. No global singletons except static configuration values.
8. Each feature is isolated (Presentation / Domain / Data) to reduce coupling.

## Example Flow (User Login)
```
LoginView -> LoginViewModel.login(email, password)
  -> LoginUseCase.execute(credentials)
    -> AuthRepository.authenticate(credentials)
       -> AuthRemoteService.postLogin(credentials)
          -> APIClient.request(endpoint)
```
Errors propagate upward as domain or typed errors (e.g., `AuthError.invalidCredentials`, `AuthError.network`), converted to user-friendly messaging in the ViewModel.

## Routing / Navigation
- Navigation logic (push/present) is kept outside business logic.
- A simple Router/Coordinator constructs View + injects dependencies.
- Reduces navigation state duplication in ViewModels.

## Benefits
- Fast test iteration (replace protocols with mocks).
- Easier backend or cache replacement.
- Feature modules remain small and cognitively clear.
- Clear isolation of concerns: UI vs Business vs Data.

## Extension Points
- Add caching decorators around Repositories.
- Introduce offline sync service behind Repository.
- Add analytics hooks in UseCases (wrapper).