# Toolchain and Tools

## Tool inventory

`Minimum Go` is the lowest Go version for the invocation shown in the table. Toolchain commands use the lowest Go version the skill covers. `Pinned release` means the pin fixes compatibility. This table does not assert the tool's own minimum.

### Build and module hygiene

| Tool            | Scope | Purpose                          | Use when                                      | Invocation       | Pin                   | Minimum Go |
| --------------- | ----- | -------------------------------- | --------------------------------------------- | ---------------- | --------------------- | ---------- |
| `go build`      | all   | Compile packages and binaries    | Compiling any Go program                      | `go build ./...` | `toolchain` directive | 1.21       |
| `go vet`        | all   | Static correctness checks        | Minimum static analysis before every commit   | `go vet ./...`   | `toolchain` directive | 1.21       |
| `go mod tidy`   | all   | Keep `go.mod` and `go.sum` clean | After any dependency change                   | `go mod tidy`    | `toolchain` directive | 1.21       |
| `go mod vendor` | all   | Vendor dependencies              | Reproducible or airgapped builds              | `go mod vendor`  | `toolchain` directive | 1.21       |
| `go fix`        | all   | Apply standard modernizers       | After a toolchain upgrade (see Modernization) | `go fix ./...`   | `toolchain` directive | 1.26       |

Vendor dependencies when the build must be reproducible or airgapped. Commit `vendor/` and build with `go build -mod=vendor ./...`.

For reproducible builds, use `go build -trimpath -buildvcs=false -ldflags '-s -w -buildid=' ./...`. `-trimpath` removes local paths. `-buildvcs=false` omits VCS metadata. `-buildid=` removes the linker build ID. When a binary hash is measured, build twice. Compare the checksums with `sha256sum` on Linux or `shasum -a 256` on macOS.

### Formatting and imports

| Tool        | Scope | Purpose                   | Use when             | Invocation               | Pin                   | Minimum Go |
| ----------- | ----- | ------------------------- | -------------------- | ------------------------ | --------------------- | ---------- |
| `gofmt`     | all   | Canonical formatting      | Minimum formatter    | `gofmt -w .`             | `toolchain` directive | 1.21       |
| `goimports` | all   | Format and manage imports | Imports change often | `go tool goimports -w .` | `tool` directive      | 1.24       |
| `gofumpt`   | all   | Stricter `gofmt`          | New projects         | `go tool gofumpt -w .`   | `tool` directive      | 1.24       |

`gofumpt` is a stricter superset of `gofmt` that enforces additional blank-line and grouping rules. Prefer `gofumpt` for new projects; it subsumes `gofmt` so they do not conflict. Use `gofmt` as the minimum bar when the project already has a formatter choice locked in.

### Linting and static analysis

| Tool                     | Scope | Purpose               | Use when                                          | Invocation                | Pin             | Minimum Go |
| ------------------------ | ----- | --------------------- | ------------------------------------------------- | ------------------------- | --------------- | ---------- |
| `golangci-lint`          | all   | Broad linting         | See Linter: golangci-lint                         | `golangci-lint run ./...` | Release tag     | n/a        |
| `gosec`                  | all   | Security scanning     | Enabled through `golangci-lint` (see Security)    | `golangci-lint run ./...` | `golangci-lint` | n/a        |
| `fieldalignment` (govet) | all   | Struct field ordering | Enabled through `golangci-lint` (see Performance) | `golangci-lint run ./...` | `golangci-lint` | n/a        |

### Security and vulnerabilities

| Tool          | Scope | Purpose               | Use when                                                                      | Invocation                  | Pin              | Minimum Go |
| ------------- | ----- | --------------------- | ----------------------------------------------------------------------------- | --------------------------- | ---------------- | ---------- |
| `govulncheck` | CI    | Known vulnerabilities | Before adoption and on every dependency update (see `references/packages.md`) | `go tool govulncheck ./...` | `tool` directive | 1.24       |

### Testing

| Tool            | Scope | Purpose                  | Use when    | Invocation                    | Pin                   | Minimum Go            |
| --------------- | ----- | ------------------------ | ----------- | ----------------------------- | --------------------- | --------------------- |
| `go test`       | test  | Run tests and benchmarks | See Testing | `go test ./...`               | `toolchain` directive | 1.21                  |
| `goleak`        | test  | Goroutine leak detection | See Testing | Import in test code           | `go.mod` requirement  | Pinned module release |
| `go tool cover` | test  | Coverage report          | See Testing | `go tool cover -html=cov.out` | `toolchain` directive | 1.21                  |

### Performance

| Tool            | Scope | Purpose                 | Use when                                    | Invocation                          | Pin                   | Minimum Go |
| --------------- | ----- | ----------------------- | ------------------------------------------- | ----------------------------------- | --------------------- | ---------- |
| `go tool pprof` | local | CPU and memory profiles | Profile before optimizing (see Performance) | `go tool pprof cpu.prof`            | `toolchain` directive | 1.21       |
| `benchstat`     | local | Compare benchmark runs  | Statistical comparison (see Performance)    | `go tool benchstat old.txt new.txt` | `tool` directive      | 1.24       |

### Release

| Tool         | Scope   | Purpose                             | Use when | Invocation                   | Pin       | Minimum Go     |
| ------------ | ------- | ----------------------------------- | -------- | ---------------------------- | --------- | -------------- |
| `GoReleaser` | release | Binary builds and archive packaging | See CI   | `goreleaser release --clean --snapshot` | `v2.20.3` | Pinned release |

## Tool selection rules

- Use one formatter and one linter as the project standard.
- Use `go vet` as the minimum static analysis and `golangci-lint` for broader checks. Do not enable duplicate linters.
- Use the same tool pin sources locally and in CI.
- Pin every CI tool to an exact version, and see `references/ci.md` for the CI-wide rule.
- An action-provided tool is an exception to the exact-version rule only when the action exposes no exact version input. Pin the action to a stable major tag and treat that tag as the pin source.
- Use the `tool` directive in the main `go.mod` for Go tool dependencies (Go 1.24+).
- Use a separate tools module when tool requirements would change the main module's dependency versions.
- Use a separate tools module when a monorepo shares tools across modules.
- Tool requirements participate in minimal version selection. Verify that a tool upgrade does not raise the main module's direct dependency versions.
- When a tool vendor warns against source builds, use the vendor's pinned binary. Treat the vendor version as the pin. For example, golangci-lint warns against source builds.
- Use `@latest` only in the explicit `go get -tool` upgrade command.
- Update `go.mod`, `go.sum`, and CI together on a tool upgrade.

See `references/packages.md` for library selection and `references/performance.md` for profiling guidance.

## Tool acquisition

- `go get -tool pkg@latest` is an explicit upgrade command.
- Record the resolved version in `go.mod` and `go.sum`.
- Run the full test suite after raising the directive. The upgrade is ready only when the suite passes.
- CI must not run `go install` or `go get -tool` with `@latest`.
- `go install pkg@version` is the exact-version fallback for a tool that cannot be a `tool` dependency.

The `tool` directive in `go.mod` records a tool dependency. `go get -tool pkg` adds the directive and the matching `require`. `go tool pkg` builds and runs the tool from the module. The mechanism keeps the tool version in `go.mod` and `go.sum`.

## Toolchain selection

The `go` directive in `go.mod` is the language version floor. The optional `toolchain` directive selects the toolchain used to build the module when it is newer than the local default:

```text
go 1.27.0

toolchain go1.27.4
```

`GOTOOLCHAIN=auto` (the default) downloads the selected toolchain when needed. `GOTOOLCHAIN=local` refuses to download and fails if the local toolchain is older than the directive. Set `GOTOOLCHAIN=local` in CI when builds must be reproducible and offline.

The `go` directive also enables language changes: raising it changes compilation semantics. Raise it only after the code and tests pass on that version. For modules with `go 1.27` or later, `go mod tidy` merges duplicate `require` blocks. The result has at most two blocks: one for direct dependencies and one for indirect dependencies.

For FIPS 140-3 builds, see `references/security.md`.

## Linter: golangci-lint

Use `golangci-lint` with a `.golangci.yml` at the repo root. Recommended linters to enable beyond the defaults:

```yaml
version: "2"
linters:
  enable:
    - bodyclose # HTTP response body not closed
    - errcheck # unchecked errors
    - exhaustive # missing switch cases on enums
    - forbidigo # ban specific function calls (e.g. fmt.Print in prod)
    - gochecknoinits # flag init() usage
    - gocritic # opinionated style checks
    - ineffassign # ineffectual assignments (value never read)
    - nilerr # returning nil alongside a nil error
    - noctx # HTTP requests without context
    - nolintlint # malformed nolint directives
    - prealloc # slice preallocation opportunities
    - revive # drop-in golint replacement
    - sqlclosecheck # sql.Rows/Stmt not closed
    - tparallel # missing t.Parallel() in table tests
    - wrapcheck # unwrapped errors from external packages
  settings:
    govet:
      enable:
        - shadow # variable shadowing (requires explicit enable; slow)
        - fieldalignment # struct field alignment
```

Enable `gosec` through `golangci-lint` for security scanning. See `references/security.md` and the tool inventory above.

Run: `golangci-lint run ./...`

Install the pinned vendor binary. The vendor warns against source builds.

When adopting linting on a large legacy codebase, split the work across independent categories in parallel to avoid a monolithic fix session:

- Auto-fixable: `golangci-lint run --fix ./...`
- Security linters: `bodyclose`, `sqlclosecheck`, `gosec`
- Error handling: `errcheck`, `nilerr`, `wrapcheck`
- Style/formatting: `gofumpt`, `goimports`, `revive`
- Code quality: `gocritic`, `ineffassign`, `shadow`

## Modernization

Run `go fix ./...` after a toolchain upgrade on Go 1.26+. It applies the standard modernizers and any `//go:fix inline` directives. Review the diff; `go fix` is not a substitute for tests.

Go 1.27's `gofmt` changes column alignment for a small number of files, so a format-only diff may appear after the upgrade. Commit that reformat separately from functional changes.

`go test` on Go 1.27 runs the `stdversion` vet check by default. It reports standard library symbols that are too new for the `go` directive or the file's build tags, which catches a missing version gate before release.
