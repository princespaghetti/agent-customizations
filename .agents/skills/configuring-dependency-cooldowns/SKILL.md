---
name: configuring-dependency-cooldowns
description: >
  Configures dependency cooldowns across bot-side tools (Dependabot, Renovate)
  and resolver-side package managers (npm, pnpm, uv) to delay adoption of newly
  published versions, protecting against supply chain attacks. Use when the user
  mentions cooldowns, dependency update delays, minimum release age, exclude-newer,
  supply chain protection, or wants to slow down automated dependency updates.
  Also use when the user references recent supply chain attacks (Trivy, tj-actions)
  and wants to protect their pipelines. Trigger even if the user just says
  "set up cooldowns" or "add release age delays" without specifying a tool.
---

# Configuring Dependency Cooldowns

Cooldowns delay the adoption of newly published dependency versions, protecting against supply chain attacks that are typically discovered and remediated within hours or days. The strongest posture is layered: bot-side delay (when PRs are opened) plus resolver-side delay (when packages are actually installed).

## Workflow

### 1. Detect bot configuration

Look for:
- `.github/dependabot.yml` or `.github/dependabot.yaml` (Dependabot)
- `renovate.json`, `renovate.json5`, `.renovaterc`, `.renovaterc.json`, or a `"renovate"` key in `package.json` (Renovate)

If **both** Dependabot and Renovate configs exist:
- Warn the user that running both bots creates duplicate PRs and conflicting behavior.
- Ask which bot they want to use for cooldowns.
- Only modify the chosen bot's config.

If neither is found, skip bot-side configuration and continue to step 2.

### 2. Detect resolver-side package managers

Look for:
- `.npmrc` or `package.json` with no `pnpm-workspace.yaml` → **npm**
- `pnpm-workspace.yaml` OR `pnpm-lock.yaml` → **pnpm**
- `pyproject.toml` with `[tool.uv]` or `uv.toml` → **uv**

If no bot config AND no supported resolver is found, inform the user and exit gracefully.

### 3. Use the bot config as source of truth for ecosystems

Do not scan for manifest files — the bot config already declares which ecosystems it manages. Use those declared ecosystems as the list to add bot-side cooldowns to.

**One additional check:** Look for `.github/workflows/*.yml` (and `*.yaml`) and flag if `github-actions` is not in the bot config, since this is the ecosystem teams most commonly miss and the one most relevant to CI/CD supply chain attacks.

### 4. Add bot-side cooldown configuration

For each configured ecosystem:

**Dependabot:** Add a `cooldown` block to each ecosystem entry that lacks one:
```yaml
cooldown:
  default-days: 7
```
Must be added to each `package-ecosystem` entry individually — Dependabot has no global cooldown option. Preserve existing cooldown config if present.

**Renovate:** Add `"minimumReleaseAge": "7 days"` at the appropriate scope. If the user has ecosystem-specific `packageRules`, add it there. Otherwise add it at the top level. Preserve existing `minimumReleaseAge` config if present.

### 5. Add resolver-side cooldown configuration

For each detected package manager:

**npm:** Add `min-release-age=7` (value in days) to `.npmrc`. Create `.npmrc` if it doesn't exist. Requires npm v11.10.0+.

**pnpm:** Add `minimumReleaseAge: 10080` (value in minutes; 10080 = 7 days) to `pnpm-workspace.yaml`. Requires pnpm v10.16+. **Only do this if `pnpm-workspace.yaml` already exists.** If pnpm was detected via `pnpm-lock.yaml` alone (no `pnpm-workspace.yaml`), skip this and tell the user: "Detected pnpm but skipping resolver-side config — creating `pnpm-workspace.yaml` would activate workspace mode on a non-workspace project. Add `minimumReleaseAge: 10080` to `pnpm-workspace.yaml` manually once you have that file."

**uv:** Add `exclude-newer = "7 days"` under `[tool.uv]` in `pyproject.toml`. Requires uv v0.9.17+.

Preserve existing config if present. Do not overwrite.

### 6. Flag GitHub Actions coverage gap

If the repo contains `.github/workflows/` but `github-actions` is not in the bot config, flag this specifically and suggest the user add it. Do not add ecosystem entries automatically — the user may have intentional reasons for their current config.

### 7. Summarize changes

Report:
- Which config files were modified (bot-side and/or resolver-side)
- Which ecosystems now have cooldowns and at which layer (bot, resolver, or both)
- Whether GitHub Actions is covered (and flag if not)
- The default cooldown period used and how to adjust it
- If both bot-side and resolver-side were configured, note that this is the recommended layered approach
- If Dependabot is configured for `github-actions`, include: "Verify that updates continue flowing for frequently-released Actions after enabling cooldowns."

## Default Policy

- **Default cooldown: 7 days.** Most supply chain attacks are discovered within hours to days; a 7-day window avoids the blast radius without letting vulnerabilities go unpatched for too long.
- **User override:** Accept an argument for custom duration (e.g., `3 days`, `14 days`). Respect whatever the user specifies and convert to the correct units for each tool.
- **Security updates:** Dependabot security updates bypass cooldowns by default, which is the desired behavior. Renovate users should consider using `matchUpdateTypes` to exempt security-related updates if they have that workflow.
- **Do not broadly exempt packages.** The point of a cooldown is coverage. Exceptions should be explicit and intentional, not a long exclude list.

## Tone and Guidance

- Explain *why* cooldowns matter in a brief sentence: supply chain attacks are typically remediated within hours/days; a cooldown window avoids the blast radius.
- Acknowledge that cooldowns are one layer — they delay updates but don't verify integrity. SHA pinning (for GitHub Actions) and lockfiles (for package managers) address immutability separately.
- Do not oversell. Cooldowns are a practical risk reduction, not a complete supply chain security solution.

## Reference Material

Consult `references/support-matrix.md` for tool capabilities and `references/examples.md` for verified config snippets.
