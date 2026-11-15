# /modify-feature Workflow

## Trigger
Use when editing an existing screen/view, logic, or adding fields to a feature.

## Step 1 — Impact Analysis (Mandatory before coding)
Inspect the files and state:
- **WILL CHANGE:** [List files and specific functions in `manager/`, `view/`, or `data/`]
- **MIGHT BE AFFECTED:** [Routes in `lib/core/navigation/`, DI in `lib/core/di/service_locator.dart`, or translations in `assets/translations/`]
- **WILL NOT TOUCH:** [Out of scope files]
*(Wait for user confirmation if the change alters existing architecture or public APIs).*

## Step 2 — Minimal Implementation
- Modify only the required layer (`presentation/manager/`, `presentation/view/`, `domain/`, or `data/`).
- Never refactor unrelated methods or files.
- Preserve existing UX, themes (`context.colors`), typography (`FontStyles`), and view parameters.