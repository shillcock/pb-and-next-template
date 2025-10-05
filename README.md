# loan-stream

A modern loan management application built with Next.js 15 and PocketBase.

## Tech Stack

- **Framework**: [Next.js 15](https://nextjs.org/) with App Router and Turbopack
- **Language**: TypeScript (strict mode)
- **Database**: [PocketBase](https://pocketbase.io/) - self-hosted backend with auth, database, and file storage
- **State Management**: [Zustand](https://github.com/pmndrs/zustand)
- **Validation**: [Zod](https://zod.dev/)
- **UI Components**: [Radix UI](https://www.radix-ui.com/) + [shadcn/ui](https://ui.shadcn.com/)
- **Styling**: [Tailwind CSS v4](https://tailwindcss.com/)
- **Code Quality**: [Biome](https://biomejs.dev/) for linting and formatting
- **Runtime**: [Bun](https://bun.sh/)

## Prerequisites

- [Bun](https://bun.sh/) (latest version)
- macOS or Linux (for PocketBase script)

## Getting Started

### 1. Install Dependencies

```bash
bun install
```

### 2. Configure PocketBase Admin Credentials (Optional)

To automatically create an admin user, set up credentials:

```bash
cd pocketbase
cp .env.local.example .env.local
# Edit .env.local with your admin email and password
```

The `.env.local` file is git-ignored and will be automatically loaded by the PocketBase script.

### 3. Start PocketBase (Backend)

The project includes a PocketBase setup script that handles everything automatically:

```bash
bun pb
```

This will:
- Download PocketBase if not present
- Start the server on port 8090
- Create development data directory
- Set up admin user (if credentials provided in `.env.local`)

**Access PocketBase Admin UI**: http://localhost:8090/_/

For detailed PocketBase documentation, see [`pocketbase/README.md`](./pocketbase/README.md).

### 4. Start Development Server

```bash
bun dev
```

**Access the app**: http://localhost:3000

## Project Structure

```
loan-stream/
├── src/
│   ├── app/                    # Next.js App Router pages
│   │   ├── dashboard/          # Dashboard page (protected)
│   │   ├── login/              # Login page
│   │   ├── layout.tsx          # Root layout
│   │   ├── globals.css         # Global styles
│   │   └── page.tsx            # Home page
│   ├── components/
│   │   └── ui/                 # shadcn/ui components
│   ├── hooks/                  # Custom React hooks
│   ├── lib/
│   │   ├── validations/        # Zod schemas
│   │   ├── pb.ts               # PocketBase client
│   │   └── utils.ts            # Utility functions
│   ├── stores/                 # Zustand stores
│   │   └── auth-store.ts       # Authentication state
│   └── test/                   # Test files (placeholder)
├── pocketbase/                 # PocketBase backend
│   ├── pb.sh                   # PocketBase runner script
│   ├── pb_migrations/          # Database migrations
│   ├── dev/                    # Development data (git-ignored)
│   └── README.md               # PocketBase documentation
├── public/                     # Static assets
├── AGENTS.md                   # AI coding agent guidelines
├── biome.json                  # Biome configuration
├── components.json             # shadcn/ui configuration
├── package.json                # Dependencies and scripts
├── tailwind.config.ts          # Tailwind configuration
└── tsconfig.json               # TypeScript configuration
```

## Available Scripts

### Development

```bash
bun dev          # Start Next.js dev server with Turbopack
bun build        # Build for production
bun start        # Start production server
```

### Code Quality

```bash
bun lint         # Run Biome checks
bun format       # Auto-format code with Biome
```

### PocketBase (Backend)

**Development Mode:**
```bash
bun pb           # Start PocketBase dev server
bun pb:stop      # Stop PocketBase
bun pb:restart   # Restart PocketBase
bun pb:reset     # Reset database (fresh start)
bun pb:status    # Check server status
```

**Test Mode:**
```bash
bun pb:test:start   # Start test server (port 8091)
bun pb:test:stop    # Stop test server
bun pb:test:reset   # Reset test database
```

## Code Style & Conventions

### Import Paths
Use the `~/*` alias for imports:
```typescript
import { pb } from "~/lib/pb"
import { Button } from "~/components/ui/button"
```

### TypeScript
- Use `type` declarations (not `interface` unless extending)
- Use `type` imports when possible: `import type { User } from "~/types"`
- Enable strict mode (already configured)

### React Components
- Use function declarations (not arrow functions):
  ```typescript
  export function MyComponent() {
    return <div>Hello</div>
  }
  ```
- Add `"use client"` directive when using client-side features
- Use the `cn()` utility for className merging

### Forms & Validation
- Define Zod schemas in `~/lib/validations/`
- Use controlled inputs with state
- Store errors in state for display

### State Management
- Use Zustand for global state (see `~/stores/auth-store.ts`)
- Wrap async operations in try-catch blocks
- Update store state on success/error

### Styling
- Tailwind v4 with 2-space indentation
- Use Biome for auto-formatting
- Imports are auto-organized

## Authentication

The app uses PocketBase authentication with a Zustand store:

```typescript
import { useAuthStore } from "~/stores/auth-store"

function MyComponent() {
  const { user, login, logout } = useAuthStore()
  
  // Check if user is logged in
  if (!user) return <LoginForm />
  
  return <div>Welcome, {user.email}</div>
}
```

## Database

PocketBase provides a SQLite database with real-time subscriptions. The client is configured at `~/lib/pb.ts`.

**Connection:**
- **Development**: http://localhost:8090
- **Production**: https://loan-stream.pockethost.io

## Environment Variables

Create a `.env.local` file for environment-specific configuration:

```bash
# PocketBase URL (optional, defaults to localhost:8090)
NEXT_PUBLIC_POCKETBASE_URL=http://localhost:8090
```

## Deployment

### Frontend (Next.js)
Deploy to [Vercel](https://vercel.com):
```bash
vercel deploy
```

### Backend (PocketBase)
The project uses [PocketHost](https://pockethost.io) for hosted PocketBase in production.

See [`pocketbase/README.md`](./pocketbase/README.md) for detailed deployment instructions.

## Testing

The project uses **Bun Test** for unit tests and **Playwright** for E2E tests.

### Running Tests

```bash
# Unit tests
bun run test           # Run all unit tests
bun run test:watch     # Watch mode
bun run test:coverage  # With coverage

# E2E tests
bun run test:e2e       # Run E2E tests (headless)
bun run test:e2e:ui    # Interactive UI mode
bun run test:e2e:debug # Debug mode
```

See [`TESTING.md`](./TESTING.md) for detailed testing documentation.

## Contributing

1. Follow the code style conventions in [`AGENTS.md`](./AGENTS.md)
2. Run `bun lint` before committing
3. Use Biome for formatting: `bun format`
4. Ensure PocketBase migrations are included

## License

Private project - all rights reserved.
