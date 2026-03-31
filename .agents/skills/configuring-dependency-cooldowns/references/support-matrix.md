# Support Matrix

## Tool Capabilities

| Tool | Type | Config Key | Units | Config Location | Covers Transitives | Exemptions Supported | Notes |
|------|------|-----------|-------|-----------------|--------------------|--------------------|-------|
| Dependabot | Bot-side | `cooldown.default-days` | days (integer) | `.github/dependabot.yml` (per ecosystem entry — no global option) | Yes (lockfile updates) | Yes, via `include` / `exclude` lists | Security updates bypass cooldown by default. Also supports `semver-major-days`, `semver-minor-days`, `semver-patch-days`. Must be added to each `package-ecosystem` entry individually. |
| Renovate | Bot-side | `minimumReleaseAge` | duration string (e.g., "7 days") | `renovate.json` / `.renovaterc` | Depends on config scope; does not cover transitive deps introduced during lockfile maintenance | Yes, via `matchUpdateTypes` / `matchPackageNames` | Relies on release timestamps; `config:best-practices` preset includes 3-day default for npm. Adds "pending" status check until cooldown passes. |
| npm | Resolver-side | `min-release-age` | days (integer) | `.npmrc` | Yes | No built-in exclusion support yet | Requires npm v11.10.0+ (February 2026). |
| pnpm | Resolver-side | `minimumReleaseAge` | minutes (integer) | `pnpm-workspace.yaml` | Yes, including transitive | Yes, via `minimumReleaseAgeExclude` (package@version format) | Requires pnpm v10.16+. 1440 = 1 day, 10080 = 1 week. Also supports `trustPolicy: no-downgrade` for provenance checking. |
| uv | Resolver-side | `exclude-newer` | relative duration string (e.g., "7 days") or RFC 3339 timestamp | `pyproject.toml` under `[tool.uv]` | Yes | Yes, via `exclude-newer-package` per-package overrides | Requires uv v0.9.17+ for relative durations. Requires registries to support PEP 700 `upload-time` (PyPI does). Writes resolved timestamp to `uv.lock`. |

## Coverage Gaps

### Dependabot

- Cooldown applies only to version updates, not security updates (this is by design and desirable).

### Renovate

- `minimumReleaseAge` is set independently from your package manager's config. When Renovate delegates to a package manager for lockfile updates, transitive dependencies may be introduced without the cooldown check. Renovate recommends configuring your package manager's native cooldown as well if available.
- Requires reliable `last-modified` headers from registries. Some private registries (e.g., Google Artifact Registry for Maven) may not return accurate timestamps.
