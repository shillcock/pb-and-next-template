# Agent Guide for loan-stream

## Commands
- **Dev**: `bun dev` (Next.js with Turbopack)
- **Build**: `bun run build` (typechecks and builds)
- **Lint**: `bun run lint` (Biome check)
- **Format**: `bun run format` (Biome auto-format)
- **Test**: `bun run test` (unit tests with Bun Test)
- **E2E Tests**: `bun run test:e2e` (integration tests with Playwright)
- **PocketBase**: `bun run pb` (local database server)

## Architecture
- **Framework**: Next.js 15 App Router with TypeScript (strict mode)
- **Database**: PocketBase (https://loan-stream.pockethost.io/) - client at `~/lib/pb`
- **State**: Zustand stores (e.g., `~/stores/auth-store.ts`)
- **Validation**: Zod schemas in `~/lib/validations/`
- **UI**: Radix UI + Tailwind v4 + shadcn/ui components in `~/components/ui/`
- **Testing**: Bun Test (unit tests in `src/`), Playwright (E2E tests in `tests/e2e/`)
- **Structure**: `src/app/` (routes), `src/components/`, `src/hooks/`, `src/lib/`, `src/stores/`

## Code Style
- **Imports**: Use `~/*` path alias for `./src/*`
- **Formatting**: Biome with 2-space indentation, auto-organize imports
- **Types**: Use TypeScript types (not interfaces unless extending), `type` imports when possible
- **Components**: Function declarations (not arrows) for React components, "use client" when needed
- **Utils**: `cn()` for className merging (from `~/lib/utils`)
- **Forms**: Zod validation, controlled inputs, state for errors
- **Error Handling**: Try-catch with Zustand state updates, display errors in UI
