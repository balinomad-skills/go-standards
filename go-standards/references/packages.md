# Package and Dependency Selection

## Standard library first

Reach for the stdlib before adding a dependency. Common cases where stdlib is sufficient and an external package is not needed:

- JSON: `encoding/json` (or `encoding/json/v2` on Go 1.27+)
- HTTP: `net/http` + `net/http/httptest`
- Logging: `log/slog` (Go 1.21+)
- CLI flags: `flag` for simple tools
- Config: environment variables via `os.Getenv` for 12-factor apps
- Slices: `slices` package (Go 1.21+) for sorting, searching, and comparison
- Maps: `maps` package (Go 1.21+) for cloning, copying, and key listing
- UUIDs: `uuid` (Go 1.27+) for generation and parsing
- Random tokens: `crypto/rand.Text` (Go 1.24+)
- Filesystem confinement: `os.Root` (Go 1.24+) for user-supplied paths
- Interning: `unique` (Go 1.23+) and `weak` (Go 1.24+) for value interning and non-retaining caches
- Post-quantum cryptography: `crypto/mlkem` (Go 1.24+) and `crypto/mldsa` (Go 1.27+)

## Choosing third-party packages

Use the standard library where it covers the need. When a third-party package is genuinely required, evaluate it at the time of adoption against these criteria:

- **Maintenance**: recent commits, issues acknowledged, no long-abandoned branches. Check the commit graph, not just the star count.
- **License**: permissive and compatible with the project (MIT, Apache 2.0, BSD-3). Copyleft licenses require deliberate review.
- **Dependency footprint**: minimal transitive dependencies. A package that pulls in twenty sub-dependencies carries twenty times the risk.
- **Vulnerability record**: no unpatched CVEs. Check before adoption and on every dependency update. See 'Dependency hygiene' below for the command.
- **Community standing**: used by other well-maintained Go projects, documented, tested, and ideally vendored in production systems you can inspect.

This skill makes no specific third-party package recommendations. The right choice varies by project requirements, team familiarity, and the state of the ecosystem at the time. A package that is the obvious choice today may be unmaintained in two years.

## Dependency hygiene

- Pin indirect dependency versions in `go.mod` and record their checksums in `go.sum`. Run `go mod tidy` after a dependency change. A `go.mod` change without the matching `go.sum` change is incomplete.
- Run `go tool govulncheck ./...` in CI to catch known vulnerabilities. For the GitHub Actions job that enforces this, see `references/ci.md`.
