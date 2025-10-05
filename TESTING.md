# Testing Guide

This project uses **Bun Test** for unit testing and **Playwright** for end-to-end (E2E) testing.

## Unit Tests

### Running Tests

```bash
# Run all unit tests
bun run test

# Run tests in watch mode
bun run test:watch

# Run tests with coverage
bun run test:coverage
```

> **Important**: Always use `bun run test` (not just `bun test`). The npm script limits 
> test discovery to the `src/` directory to avoid conflicts with Playwright E2E tests 
> in the `tests/` directory.

### Writing Unit Tests

Unit tests are colocated with their source files using the `.test.ts` or `.test.tsx` extension.

Example structure:
```
src/
├── lib/
│   ├── utils.ts
│   └── utils.test.ts
├── stores/
│   ├── auth-store.ts
│   └── auth-store.test.ts
└── components/
    ├── button.tsx
    └── button.test.tsx
```

### Example Unit Test

```typescript
import { describe, expect, test } from "bun:test";
import { myFunction } from "./my-function";

describe("myFunction", () => {
  test("should return expected value", () => {
    const result = myFunction("input");
    expect(result).toBe("expected");
  });
});
```

## E2E Tests

### Running E2E Tests

```bash
# Run all e2e tests (headless)
bun run test:e2e

# Run tests with UI mode
bun run test:e2e:ui

# Run tests in debug mode
bun run test:e2e:debug
```

### Writing E2E Tests

E2E tests are located in the `tests/e2e/` directory with the `.spec.ts` extension.

Example structure:
```
tests/
└── e2e/
    ├── auth.spec.ts
    ├── dashboard.spec.ts
    └── profile.spec.ts
```

### Example E2E Test

```typescript
import { expect, test } from "@playwright/test";

test.describe("Feature Name", () => {
  test("should do something", async ({ page }) => {
    await page.goto("/path");
    await page.click("button");
    await expect(page).toHaveURL("/expected");
  });
});
```

## Test Environment Setup

- **Bun Test**: Configured in `bunfig.toml` to exclude E2E tests
- **Playwright**: Configured in `playwright.config.ts` with automatic dev server startup
- **Testing Libraries**: `@testing-library/react` and `@testing-library/dom` for component testing
- **DOM Environment**: `happy-dom` for browser APIs in unit tests

## Troubleshooting

### "bun test" fails with Playwright errors

If you run `bun test` directly (without `bun run`), it will discover and attempt to run 
Playwright test files in `tests/e2e/` using Bun's test runner, which causes errors.

**Solution**: Always use the npm scripts:
- ✅ `bun run test` (runs unit tests only)
- ✅ `bun run test:e2e` (runs E2E tests with Playwright)
- ❌ `bun test` (discovers all test files, including incompatible ones)

## Notes

- Unit tests run in isolation and are fast
- E2E tests start the Next.js dev server automatically
- Playwright browsers are pre-installed during setup
- For E2E tests that require authentication, set up test users in PocketBase
- Unit tests use Bun's test runner; E2E tests use Playwright's test runner
