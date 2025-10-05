<!--
SYNC IMPACT REPORT
==================
Version Change: 1.0.0 → 1.1.0
Amendment Type: MINOR (added testing infrastructure section)
Ratification Date: 2025-10-02
Last Amended: 2025-01-02

Modified Sections:
- Testing Approach: Updated from "no framework configured" to document Bun Test + Playwright
- Quality Gates: Added "Pass bun run test" requirement
- Follow-up Actions: Marked testing infrastructure as complete

Defined Principles:
- I. Type Safety First
- II. Component-Driven Development
- III. State Management Clarity
- IV. Code Quality & Consistency
- V. Simplicity Over Complexity

Added Sections:
- Development Workflow (testing, build, quality gates)
- Architecture Standards (Next.js patterns, PocketBase integration)
- Governance (amendment process, compliance)

Templates Requiring Updates:
✅ plan-template.md - verified (references constitution check)
✅ spec-template.md - verified (no constitution-specific content)
✅ tasks-template.md - verified (references constitution principles)
⚠️  AGENTS.md - reviewed (operational guidance, not governance)

Follow-up Actions:
- None - all placeholders filled
- Testing infrastructure added (Bun Test + Playwright)
-->

# Loan Stream Constitution

## Core Principles

### I. Type Safety First
TypeScript strict mode is NON-NEGOTIABLE across the entire codebase. All code MUST
use explicit types; `any` is forbidden except when interfacing with truly untyped
external APIs (document justification in comments). Use Zod schemas for runtime
validation at system boundaries (API inputs, external data). Prefer `type` imports
to minimize runtime overhead. All data models MUST define TypeScript types before
implementation begins.

**Rationale**: Type safety prevents entire classes of runtime errors, improves
refactoring confidence, and serves as executable documentation. The strict mode
enforcement ensures no gradual erosion of type coverage.

### II. Component-Driven Development
React components MUST use function declarations (not arrow functions) for consistency
and better stack traces. Components requiring client-side features MUST include
`"use client"` directive. UI components MUST use shadcn/ui patterns and Radix UI
primitives. Use `cn()` utility from `~/lib/utils` for className composition.
Components MUST be focused and single-purpose; split large components into smaller,
composable pieces.

**Rationale**: Consistent component patterns reduce cognitive load, improve
maintainability, and enable better code reuse. Function declarations provide clearer
debugging and match Next.js documentation conventions.

### III. State Management Clarity
Global state MUST use Zustand stores (see `~/stores/auth-store.ts` as reference).
Local component state uses React hooks. Props drilling beyond 2 levels indicates
need for store extraction. Store mutations MUST happen through defined actions, not
direct state modification. Async operations MUST use try-catch blocks and update
store state on success/error.

**Rationale**: Clear state boundaries prevent bugs from scattered state logic.
Zustand provides simplicity without Redux boilerplate while maintaining predictable
state updates.

### IV. Code Quality & Consistency
All code MUST pass Biome linting and formatting checks before commit. Use 2-space
indentation. Imports MUST use `~/*` path alias for `./src/*` paths. Import
organization is automatic via Biome. No `console.log` in production code (use proper
error handling). Error messages MUST be user-friendly in UI, technical in logs.

**Rationale**: Automated quality enforcement prevents style debates and catches
common errors. Consistent patterns enable faster code navigation and onboarding.

### V. Simplicity Over Complexity
Start with the simplest solution that works; premature optimization and abstraction
are discouraged. Follow YAGNI (You Aren't Gonna Need It) principles. New dependencies
MUST be justified (check if existing tools suffice). Clear, explicit code is
preferred over clever, implicit code. When choosing between two approaches of similar
complexity, choose the one with fewer moving parts.

**Rationale**: Complexity is the enemy of maintainability. Simple solutions are
easier to understand, debug, and modify. This project prioritizes shipping working
features over architectural purity.

## Development Workflow

### Quality Gates
All code changes MUST:
- Pass `bun run check` (Biome checks)
- Pass `bun run test` (unit tests)
- Pass `bun run build` (TypeScript compilation)
- Include tests for new business logic and critical paths
- Include user-facing documentation for new features
- Update AGENTS.md if adding new patterns or technologies

### Testing Approach
All code SHOULD include tests where appropriate. Current testing stack:
- **Unit tests**: Bun Test with @testing-library/react (colocated .test.ts files)
- **E2E tests**: Playwright (e2e/ directory)
- **Test coverage**: Integration tests for critical user flows (auth, loan operations)
- **Contract tests**: PocketBase API interactions
- **Business logic**: Unit tests for complex validation and utility functions
- Run `bun run test` before commits; CI MUST run full test suite

### Build Process
- Development: `bun dev` with Turbopack hot reload
- Production: `bun run build` includes type checking and optimization
- PocketBase backend: `bun run pb` for local development
- Format before commit: `bun run format`

## Architecture Standards

### Next.js 15 Patterns
- Use App Router exclusively (no Pages Router)
- Server Components by default; Client Components only when necessary
- File-based routing in `src/app/`
- Layouts for shared UI structure
- Route handlers for API endpoints (if needed beyond PocketBase)

### PocketBase Integration
- Single PocketBase client instance at `~/lib/pb.ts`
- Connection URL via environment variable `NEXT_PUBLIC_POCKETBASE_URL`
- Auth state managed through Zustand store (`~/stores/auth-store.ts`)
- Real-time subscriptions for live data updates
- Database migrations in `pocketbase/pb_migrations/`

### Project Structure Conventions
```
src/
├── app/              # Next.js routes (layouts, pages, route handlers)
├── components/       # React components
│   └── ui/          # shadcn/ui components (auto-generated)
├── hooks/           # Custom React hooks
├── lib/             # Utilities and configurations
│   └── validations/ # Zod schemas
└── stores/          # Zustand state stores
```

## Governance

### Amendment Process
Constitution changes require:
1. Documented rationale for the change
2. Version bump following semantic versioning:
   - MAJOR: Principle removal or redefinition
   - MINOR: New principle or section added
   - PATCH: Clarifications and wording improvements
3. Update to Sync Impact Report (HTML comment at file top)
4. Validation that templates align with changes

### Compliance Reviews
- Review constitution alignment during feature planning
- Reference current version in all plan documents
- Challenge complexity that violates Principle V
- Document justified deviations in plan complexity tracking

### Guidance Files
Runtime development guidance is maintained in `AGENTS.md` (operational commands,
current architecture, code style). Constitution governs principles and governance;
AGENTS.md covers day-to-day development patterns.

**Version**: 1.1.0 | **Ratified**: 2025-10-02 | **Last Amended**: 2025-01-02