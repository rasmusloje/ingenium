# CLAUDE.md — ingenium

Guidance for Claude Code when working in this repo.

## Always bump the plugin version (semantic versioning)

Whenever you change the **framework** — anything shipped as part of the plugin:
`skills/**`, `scripts/**`, `bin/**`, `ingenium.config.template`, or the plugin
metadata itself — you MUST bump `version` in `.claude-plugin/plugin.json` in the
**same change**, following [semver](https://semver.org):

- **patch** (`0.1.1 → 0.1.2`) — wording, docs, label/prompt tweaks, bug fixes; no
  behavioral contract change.
- **minor** (`0.1.2 → 0.2.0`) — new capability or skill, backward-compatible.
- **major** (`0.2.0 → 1.0.0`) — breaking change to a skill's contract, config keys,
  or the taxonomy setup produces.

**Why it's non-negotiable:** the installed plugin is a version-keyed cache
(`~/.claude/plugins/cache/ingenium/ingenium/<version>/`). Without a version bump, a
reinstall/update won't reliably pull the new content — the edits ship to the repo
but never reach anyone's session.

Never edit framework files and leave `version` untouched.
