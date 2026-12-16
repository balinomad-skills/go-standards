# Go 1.27.5 review

- Go release: 1.27.5, released 2026-12-08.
- Skill version reviewed: 1.2.1.
- Reviewed: 2026-12-15.
- Outcome: no change to skill content.
- Sources: [release history](https://go.dev/doc/devel/release), [Go1.27.5 milestone](https://github.com/golang/go/issues?q=milestone%3AGo1.27.5+label%3ACherryPickApproved).

## Scope

The release names:

- Security fixes: `encoding/json`, `encoding/json/v2`, `mime`, `mime/multipart`, `net/http`.
- Bug fixes: cgo, the go command, the compiler, the runtime, `crypto/fips140`, `crypto/tls`, `encoding/json`, `net`, `net/http`, `testing`, `time`.

The skill files that mention these areas are `references/encoding.md`, `references/security.md`, `references/http-and-servers.md`, `references/build-and-distribution.md`, `references/toolchain.md`, `references/testing.md`, `references/ci.md`, and `references/concurrency.md`.

No skill content covers `mime`, `mime/multipart`, `time.ZoneBounds`, `net.Resolver.LookupNetIP`, `net.UDPConn.WriteMsgUDP`, or the compiler miscompiles. No issue was filed for these gaps; they are separate from this review's no-change outcome.

## Findings

- `references/encoding.md`: no change. The file documents v1 and v2 behavior, nil slice and map handling, struct tags, custom marshaling, and streaming. The release's `encoding/json` and `encoding/json/v2` security fixes do not change any documented behavior.
- `references/security.md`: no change. The ML-DSA availability, TLS 1.3 default, and FIPS module note remain true; the v1.26.0 re-seal keeps the "use module v1.26.0 or later" claim true. The `GOFIPS140` and `GODEBUG=fips140` guidance is unchanged, and the release's `crypto/tls` fix does not change the TLS 1.3 claims.
- `references/http-and-servers.md`: no change. The file makes no claim about proxies, HTTP/2 connection pooling, trailers, or Punycode length checks, which are the `net/http` areas the release names.
- `references/build-and-distribution.md`: no change. The cgo guidance is generic; the 1.27.4 Rust static library regression does not change it.
- `references/toolchain.md`: no change. The file documents the `go` directive, the `toolchain` directive, `GOTOOLCHAIN=auto/local`, and tool acquisition. The release's go command fixes do not change that guidance.
- `references/testing.md`: no change. The file documents fuzz target requirements, including fast, deterministic execution and freedom from global state. The release's fuzz target fixes do not change that guidance.
- `references/ci.md`: no change. The CI matrix requires `go test -race -shuffle=on`. The release's `runtime/race` fix does not change that requirement.
- `references/concurrency.md`: no change. The file requires `-race` for tests and explains data races. The release's `runtime/race` fix does not change that guidance.

## Proposed skill changes

None.

The review references should be updated to Go 1.27.5.
