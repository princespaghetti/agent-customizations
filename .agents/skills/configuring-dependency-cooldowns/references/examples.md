# Configuration Examples

Verified config snippets sourced from official docs and real-world repositories.

## Dependabot

### Basic cooldown

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "weekly"
    cooldown:
      default-days: 7

  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "daily"
    cooldown:
      default-days: 7
```

Source: https://github.com/gradle/gradle/blob/master/.github/dependabot.yml

### Granular semver cooldowns

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "weekly"
    cooldown:
      default-days: 7
      semver-major-days: 30
      semver-minor-days: 14
      semver-patch-days: 3
```

Source: https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference

### Cooldown with exclude list

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "daily"
    cooldown:
      default-days: 7
      exclude:
        - "critical-internal-lib"
```

Dependencies in the `exclude` list bypass cooldown and update immediately. The `exclude` list takes precedence over `include`.

## Renovate

### Global minimumReleaseAge

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended"],
  "minimumReleaseAge": "7 days"
}
```

Source: https://docs.renovatebot.com/key-concepts/minimum-release-age/

### Using best-practices preset (includes 3-day npm default)

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:best-practices"],
  "minimumReleaseAge": "7 days"
}
```

`config:best-practices` includes the `security:minimumReleaseAgeNpm` preset, which sets a 3-day cooldown for npm packages. The global `minimumReleaseAge` here applies to all other ecosystems. To override the npm preset with a consistent global value:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:best-practices"],
  "ignorePresets": ["security:minimumReleaseAgeNpm"],
  "minimumReleaseAge": "14 days"
}
```

Source: https://github.com/renovatebot/renovate/discussions/39963

### With automerge after cooldown passes

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended"],
  "packageRules": [
    {
      "matchUpdateTypes": ["minor", "patch", "digest"],
      "minimumReleaseAge": "7 days",
      "automerge": true,
      "matchPackageNames": ["*"]
    }
  ]
}
```

## npm

### min-release-age in .npmrc

```ini
# .npmrc
min-release-age=7
```

Source: https://docs.npmjs.com/cli/v11/using-npm/config#min-release-age

Value is in days. Requires npm v11.10.0+.

## pnpm

### minimumReleaseAge in pnpm-workspace.yaml

```yaml
# pnpm-workspace.yaml
minimumReleaseAge: 10080
minimumReleaseAgeExclude:
  - "critical-internal-lib@*"
```

Source: https://pnpm.io/settings#minimumreleaseage

Value is in minutes. 1440 = 1 day, 10080 = 1 week. Applies to all dependencies including transitive.

## uv

### exclude-newer in pyproject.toml

```toml
# pyproject.toml
[tool.uv]
exclude-newer = "7 days"
```

Source: https://docs.astral.sh/uv/concepts/resolution/#dependency-cooldowns

Accepts "friendly" durations (e.g., "24 hours", "7 days") or ISO 8601 durations (e.g., "P7D"). Writes resolved timestamp to `uv.lock`. Per-package overrides available via `exclude-newer-package`.

## Layered Configuration

### Dependabot + npm

When both a bot and resolver are present, configure both:

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "weekly"
    cooldown:
      default-days: 7
```

```ini
# .npmrc
min-release-age=7
```

The bot-side cooldown delays when PRs are opened. The resolver-side cooldown ensures that even manual `npm install` or lockfile refreshes in CI respect the delay.

## Handling Both Bots

If a repo has both `.github/dependabot.yml` and a Renovate config:
- Warn that running both bots creates duplicate PRs and conflicting behavior
- Ask the user which bot they want to use for cooldowns
- Only modify the chosen bot's config
- Do not configure both
