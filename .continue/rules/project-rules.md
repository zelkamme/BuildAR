# Project Architecture
This is a Flutter application following a repository-provider pattern.

## Directory Structure
- `/lib/api`: API clients for backend communication.
- `/lib/models`: Data structures and entity definitions.
- `/lib/repositories`: Business logic layer (connecting API to state).
- `/lib/state`: Provider-based state management (ChangeNotifier).
- `/lib/screens`: UI layer, with nested folders for specialized screens.

## Coding Standards
- Use Flutter/Dart best practices.
- Follow the existing folder structure when adding new features.
- State should be managed via Providers in `/lib/state`.
- Always verify if a model already exists in `/lib/models` before creating a new one.

## Context
- The app uses AR features (see `ar_hub_screen.dart`, `ar_view_screen.dart`).
- Authentication is handled via `auth_api.dart` and `auth_provider.dart`.
- отвечай только на русском языке, не русский язык не принимается