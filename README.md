# GC React Scaffold

A Docker-based scaffold for React + Tailwind CSS applications with comprehensive development and production environments. It runs standalone: clone it, run `./dock dev`, and it works. No other tooling is required.

## Features

- 🐳 **Docker-based**: Separate containers for development and production
- ⚡ **Fast Development**: Vite with hot module replacement
- 🎨 **Tailwind CSS**: Utility-first CSS framework
- 📘 **TypeScript**: Type-safe development
- 🧪 **Vitest**: Unit and component testing
- 🎭 **Playwright**: End-to-end testing
- 📚 **Storybook**: Component development and documentation
- 🔒 **Optional HTTPS**: HTTP by default; HTTPS turns on when you mount certificates
- 🛠️ **Helper Scripts**: Convenient `dock` command for common tasks

## Quick Start

### Prerequisites

- Docker with Compose v2 (`docker compose`; 2.24+ recommended)
- Git

### Getting Started

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd gc-react
   ```
   (A copy can live in any folder. Compose project and image names come from the folder name.)

2. **Start development environment**
   ```bash
   ./dock dev
   ```

3. **Open your browser**
   - Navigate to `http://localhost:5173`

That's it! The development environment is running with hot module replacement. No `.env` files are needed; if `.env.development` is missing, `./dock dev` copies it from `.env.development.example` and warns.

## Available Commands

The `dock` helper script provides convenient commands:

### Development

```bash
./dock dev              # Start development with live reload (foreground)
./dock dev -d           # Start development in background
./dock dev --clear-cache # Rebuild the dev image without cache, then start
./dock stop             # Stop all containers
./dock restart          # Restart development environment
./dock rebuild          # Rebuild all containers from scratch (no cache)
```

### Production

```bash
./dock prod             # Build and start production container (HTTP on port 80)
```

### Utilities

```bash
./dock logs             # View container logs
./dock shell            # Open shell in running container
./dock status           # Show container status and resource usage
./dock clean            # Delete this project's dev containers, images and volumes (asks first)
```

### Help

```bash
./dock help             # Show all available commands
```

## Project Structure

```
gc-react/
├── .storybook/         # Storybook configuration
├── docs/               # Documentation
│   ├── architecture.md
│   ├── development.md
│   ├── deployment.md
│   └── testing.md
├── public/             # Static assets
├── src/                # Source code
│   ├── components/     # React components
│   ├── pages/          # Page components
│   ├── App.tsx
│   ├── main.tsx
│   └── index.css
├── stories/            # Storybook stories
├── tests/              # Test files
│   └── e2e/           # End-to-end tests
├── .env.*.example      # Environment variable templates (copy to .env.development / .env.production)
├── .github/workflows/  # CI
├── docker-compose.yml  # Development configuration
├── docker-compose.prod.yml  # Production configuration
├── Dockerfile          # Development container
├── Dockerfile.prod     # Production container
├── dock                # Helper script
└── nginx/              # Production nginx config (http.conf, https.conf, site.conf)
```

## Development

### Running the Development Server

```bash
./dock dev
```

The development server runs on `http://localhost:5173` with:
- Hot module replacement
- Fast refresh
- Source maps for debugging

### Running Tests

```bash
# Unit tests
npm test                # Run unit tests once
npm run test:watch      # Run unit tests in watch mode
npm run test:coverage   # Run unit tests with coverage

# E2E tests
npm run test:e2e        # Run all E2E tests
npm run test:e2e:ui     # Run tests in UI mode
npm run test:e2e:headed # Run tests with browser visible
```

### Storybook

```bash
npm run storybook       # Start Storybook
```

Access Storybook at `http://localhost:6006`

## Production Deployment

```bash
./dock prod
```

The production image serves the built app with nginx on **port 80 (HTTP)** with no certificates and no extra configuration. `curl localhost/healthz` returns `ok`.

### HTTPS (opt-in)

HTTPS is enabled only when `SSL_ENABLED` is not `false` **and** both certificate files exist. The container logs one line saying which mode it started in.

1. Put your certificate and key in `./ssl` as `cert.pem` and `key.pem` (this folder is git-ignored and mounted read-only at `/etc/nginx/ssl`).
2. Run `./dock prod`. Port 443 serves HTTPS and port 80 redirects to it (except `/healthz`).

Use `SSL_ENABLED=false` in `.env.production` to force HTTP-only even if certificates are present. `SSL_DIR`, `SSL_CERT_PATH` and `SSL_KEY_PATH` change where the certificates are read from.

The production container also includes security headers, gzip and long-lived asset caching.

See [Deployment Guide](./docs/deployment.md) for detailed instructions.

## Environment Variables

Real env files (`.env.development`, `.env.production`) are git-ignored and optional. Copy the documented examples and edit:

```bash
cp .env.development.example .env.development
cp .env.production.example .env.production
```

| File | Variable | Purpose |
|------|----------|---------|
| `.env.development` | `HOST_PORT` | Host port for the dev server (default 5173). The container always listens on 5173. |
| `.env.development` | `VITE_API_URL` | Backend API base URL |
| `.env.production` | `HTTP_PORT` / `HTTPS_PORT` | Host ports (defaults 80 / 443) |
| `.env.production` | `SSL_ENABLED` | Set `false` to force HTTP only |
| `.env.production` | `SSL_DIR` | Host folder with `cert.pem` and `key.pem` (default `./ssl`) |
| `.env.production` | `SSL_CERT_PATH` / `SSL_KEY_PATH` | Certificate paths inside the container |
| `.env.production` | `VITE_API_URL` | Backend API base URL baked into the production bundle |

## Using gc-react as a skeleton

gc-react can be copied as the starting point of a new project by a workspace scaffold tool. The repo is tagged with the GitHub topic `mp-skeleton`. A tool that copies it reads this contract from the repo root:

- **Dockerfiles**: either one `Dockerfile` with stages named `dev` and `prod`, or `Dockerfile` (dev) plus `Dockerfile.prod` (prod). gc-react uses the second layout.
- **Container port**: the first `EXPOSE` in each file (dev: `5173`, prod: `80`).
- **Dev mount**: `LABEL mp.dev-mount=/app` in the dev file tells the tool where to bind-mount the repo for live reload. Because the repo has a `package.json`, the tool adds an anonymous volume at `/app/node_modules`.

For this to work, the container ports are fixed (they do not depend on environment variables), the prod image starts on port 80 with no certificates, and no container or project names are hard-coded. After copying, rename the `name` field in `package.json`.

## Documentation

- [Architecture](./docs/architecture.md) - System architecture and design
- [Development Guide](./docs/development.md) - Development workflow and tips
- [Deployment Guide](./docs/deployment.md) - Production deployment instructions
- [Testing Guide](./docs/testing.md) - Testing with Playwright

## Mock API (MSW)

This scaffold includes [Mock Service Worker](https://mswjs.io/) for API mocking during development.

### How it works
- MSW intercepts fetch requests to `/api/*` and returns mock data
- Mocking is enabled by default in development
- Handlers are defined in `src/mocks/handlers.ts`
- Fixture data lives in `src/mocks/fixtures/` as JSON files

### Example: Todo API
The scaffold includes a working Todo app demonstrating all CRUD operations:

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/todos` | List all todos |
| GET | `/api/todos/:id` | Get single todo |
| POST | `/api/todos` | Create todo |
| PUT | `/api/todos/:id` | Update todo |
| PATCH | `/api/todos/:id` | Partial update |
| DELETE | `/api/todos/:id` | Delete todo |

### Disable mocking
```bash
VITE_DISABLE_MOCKS=true npm run dev
```

### Add a new mock endpoint
1. Add fixture data to `src/mocks/fixtures/your-data.json`
2. Add handler to `src/mocks/handlers.ts`:
```typescript
import yourData from './fixtures/your-data.json'

export const handlers = [
  // ...existing handlers
  http.get('/api/your-endpoint', () => {
    return HttpResponse.json(yourData)
  }),
]
```

### Storybook integration
Stories automatically use MSW handlers. Override per-story:
```typescript
export const ErrorState: Story = {
  parameters: {
    msw: {
      handlers: [
        http.get('/api/todos', () => new HttpResponse(null, { status: 500 })),
      ],
    },
  },
}
```

## Tech Stack

- **Runtime**: Node.js 26 LTS
- **Framework**: React 19
- **Build Tool**: Vite 8
- **Styling**: Tailwind CSS 3
- **Language**: TypeScript 5
- **Unit Testing**: Vitest + React Testing Library
- **E2E Testing**: Playwright
- **Component Development**: Storybook 11
- **Production Server**: nginx (alpine)

## Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run preview` - Preview production build
- `npm test` - Run unit tests once
- `npm run test:watch` - Run unit tests in watch mode
- `npm run test:coverage` - Run unit tests with coverage
- `npm run test:e2e` - Run E2E tests
- `npm run storybook` - Start Storybook
- `npm run build-storybook` - Build Storybook

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

[Add your license here]

## Support

For issues and questions, please open an issue on GitHub.

