# Testing Framework Decision

**Date**: 2025-01-02  
**Decision**: Keep Bun Test for unit testing  
**Status**: Approved

## Context

After implementing initial testing infrastructure with Bun Test, we encountered a minor issue where `bun test` (without `run`) discovers all test files including Playwright E2E tests, causing conflicts. This prompted evaluation of whether to switch to a more mature framework like Vitest.

## Options Evaluated

### 1. Bun Test (Current)
- **Performance**: ~2.15s for 223 tests (fastest)
- **Setup**: Zero additional config, native to Bun
- **Maturity**: Newer, smaller ecosystem
- **Compatibility**: Jest-compatible API

### 2. Vitest
- **Performance**: ~5.3s for 223 tests (2.5x slower)
- **Setup**: Requires 5-7 additional packages
- **Maturity**: Well-established, Next.js recommended
- **Ecosystem**: Rich tooling, plugins, IDE support

### 3. Jest
- **Performance**: ~9.8s for 223 tests (4.5x slower)
- **Setup**: Requires complex config for Next.js
- **Maturity**: Industry standard but aging
- **Status**: Being superseded by Vitest

## Decision: Keep Bun Test

### Rationale

**Aligns with Constitution Principle V (Simplicity Over Complexity):**
- ✅ Already integrated, zero additional dependencies
- ✅ 2x faster than alternatives
- ✅ Jest-compatible API (familiar to developers)
- ✅ Sufficient for current needs

**Practical Considerations:**
- Current workaround (`bun run test` scoped to `src/`) is simple and reliable
- No blocking issues encountered
- Test suite is small; advanced Vitest features not needed
- Performance matters as suite grows

**When to Reconsider:**
- Test suite exceeds 500+ tests requiring advanced filtering
- Need Vitest-specific features (browser mode, Vite plugins)
- Encounter maturity/tooling blockers with Bun Test
- Team consensus shifts to prefer Vitest ecosystem

## Implementation

**Current Setup:**
- Unit tests: `src/**/*.test.ts` (Bun Test)
- E2E tests: `e2e/**/*.spec.ts` (Playwright)
- Test command: `bun run test` (scoped to src/)
- Coverage: Available via `bun run test:coverage`

**Documentation:**
- TESTING.md: Complete testing guide
- README.md: Quick reference
- Constitution v1.1.0: Updated testing approach

**VS Code Integration:**
- `.vscode/settings.json`: Configured for optimal DX

## Performance Comparison

| Framework | Time (223 tests) | vs Bun Test |
|-----------|-----------------|-------------|
| Bun Test  | 2.15s          | Baseline    |
| Vitest    | 5.3s           | 2.5x slower |
| Jest      | 9.8s           | 4.5x slower |

## References

- [Bun Test Documentation](https://bun.sh/docs/cli/test)
- [Performance Benchmarks](https://dev.to/kcsujeet/your-tests-are-slow-you-need-to-migrate-to-bun-9hh)
- [Next.js Testing Guide](https://nextjs.org/docs/app/guides/testing)
- Project Constitution v1.1.0
