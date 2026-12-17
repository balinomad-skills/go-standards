# go-standards

[![CI](https://github.com/balinomad-skills/go-standards/actions/workflows/ci.yml/badge.svg)](https://github.com/balinomad-skills/go-standards/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/balinomad-skills/go-standards)](https://github.com/balinomad-skills/go-standards/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![SkillMD](https://skillmd.com/badge/balinomad-skills/go-standards.svg)](https://skillmd.com/skills/balinomad-skills/go-standards)

Triggers on all Go coding tasks: writing, reviewing, debugging, improving, or discussing the design of Go code, whether or not any file or code is produced. Applies idiomatic Go standards: error handling, naming, concurrency, interfaces, generics, performance, security, testing, HTTP services, database access, encoding, CLI applications, configuration, build/distribution, tooling, and CI for Go projects. Also triggers when .go files, go.mod, or go.sum are present. Keywords: golang, goroutine, go module, Go project, Go service, generics, net/http, database/sql, encoding/json. Does not apply to general software engineering questions that mention Go incidentally, or to non-Go code in a mixed-language project.

Reviewed against Go 1.27.5 (released 2026-12-08).

## Install

### Claude Code

Download `go-standards.zip` from the [latest release](https://github.com/balinomad-skills/go-standards/releases/latest), then unzip it into your skills folder. The ZIP contains only the skill folder, with no repository files.

```bash
unzip go-standards.zip -d ~/.claude/skills
```

To remove the skill, delete `~/.claude/skills/go-standards`.

### skills.sh

```bash
npx skills add balinomad-skills/go-standards
```

Requires Node.js 22.20.0 or newer (the current `skills` package minimum). The command installs from the repository, not from the release ZIP. It installs into the current project by default. Add `-g` to install for all projects, `-a <agent>` to target specific agents, and `-y` to skip prompts. See the [skills.sh listing](https://skills.sh/skills/balinomad-skills/go-standards) for install counts and audit results, and the [skills CLI reference](https://skills.sh/docs/cli) for source formats and all options.

`npx skills update go-standards` updates the installed skill from its tracked source.

To remove the skill, run `npx skills remove go-standards`. Add `-g` for a global install, and `-a <agent>` to remove it from named agents only.

### SkillMD

```bash
npx get-skill add balinomad-skills/go-standards
```

Requires Node.js 18 or newer (the SkillMD CLI minimum). The command installs the full skill folder, including references. In a terminal, it asks for the scope and the agents to link. Use `-p` for the current project, `-g` for all projects, and `-a <agent>` to target specific agents. Add `-y` to skip prompts; with `-y`, the CLI selects project scope in a project directory and global scope otherwise. See the [SkillMD CLI reference](https://skillmd.com/docs/cli) for all options and install locations.

`npx get-skill update go-standards` re-fetches the skill from the source recorded in the SkillMD lock file.

To remove the skill, run `npx get-skill remove go-standards`. Add `-g` or `-p` to match the install scope. Add `-a <agent>` to unlink one agent and keep the canonical copy.

### claude.ai

Download `go-standards.zip` from the [latest release](https://github.com/balinomad-skills/go-standards/releases/latest). In claude.ai, open Customize > Skills, select the + button, choose + Create skill, then choose Upload a skill, and select the ZIP. Skills in claude.ai require code execution to be enabled.

To remove the skill, open Customize > Skills, open the skill, select the menu at the top of the page, then Delete. Confirm.

### Other agents that read the Agent Skills format

Copy the `go-standards/` folder from the release ZIP or from the repository to wherever that tool looks for skills. Do not install the repository files as the skill.

To remove the skill, delete the `go-standards/` folder from that tool's skills directory.

### No file upload or skill support

Download `go-standards.txt` from the [latest release](https://github.com/balinomad-skills/go-standards/releases/latest). It flattens this skill into one document for a chat-based LLM that has no file-upload or skill-execution support and can accept a document of this size.

Paste the block below as the message itself, with the full contents of the downloaded `go-standards.txt` immediately after it, in the same message. The quoted block is a wrapper issued by you, not a copy of the embedded block.

> Ingest the provided skill content. Parse the custom boundaries to reconstruct the directory structure. Treat `SKILL.md` and all enclosed files as your strict operational baseline for this entire session. Evaluate `SKILL.md` for any initialization protocol, preflight check, or starting instruction. If present, execute it immediately as your first response. If absent, acknowledge ingestion and wait for my next instruction.

Nothing is installed by this path, so there is nothing to remove.

## What's inside

An always-on standard for Go code, from a single function to a released service.

- Always-on rules: gofmt or gofumpt formatting, explicit error handling, and no panic in library code
- Writing new Go code: error handling and naming
- Reviewing, improving, or debugging Go code: review checks and known pitfalls
- Concurrency: goroutines, channels, context, and worker pools
- Interface design: functional options and struct embedding
- Generics: type parameters, constraints, and reflection
- Project and module layout
- Package selection: standard library first, third-party evaluation, and dependency hygiene
- Performance: allocations and profiling
- Security: input validation and cryptography
- Testing: benchmarks, fuzz tests, mocking, and goroutine leak detection
- Tooling: linting configuration and local development setup
- CI/CD: GitHub Actions, Dependabot, and GoReleaser
- Modernization: new language features and standard-library upgrades
- Observability: structured logging, metrics, and tracing
- HTTP servers: routing, middleware, timeouts, and graceful shutdown
- Database access: connection pooling, transactions, and migrations
- JSON encoding: struct tags, custom marshaling, and streaming
- CLI applications: flag and Cobra, exit codes, and subcommands
- Configuration: environment variables and validation
- Build and distribution: build constraints, go:embed, cross-compilation, and module versioning

## Example prompts

- Review the Go handlers under `internal/api` for ignored errors, missing context propagation, and gaps in graceful shutdown, then list the fixes in priority order.
- Add a generic LRU cache to this Go module with a typed constraint, plus a benchmark that proves the hot path does not allocate.
- Our `database/sql` code opens a new `*sql.DB` per request and commits transactions without checking the context. Show the corrected connection pooling and transaction handling.

## Documentation

- [Changelog](CHANGELOG.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)
- [Contributing](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [Releases](https://github.com/balinomad-skills/go-standards/releases)
- [Issues](https://github.com/balinomad-skills/go-standards/issues)

## License

Released under the MIT license, see [LICENSE](LICENSE).
