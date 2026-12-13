---
name: version
description: >-
  Show the installed ingenium plugin version. Use when the user asks "which ingenium
  version", "ingenium version", "is ingenium up to date". Danish: "hvilken version af
  ingenium", "er ingenium opdateret".
---

# ingenium · version

Run `ingenium-launch -Version` with the **Bash** tool — a bash script on the Bash tool's
PATH when the plugin is enabled, never PowerShell (Windows: not on its PATH) — and print
its one line, e.g. `ingenium 0.8.0`. Asked whether it's up to date → also compare with the latest
published version:
`gh api repos/rasmusloje/ingenium/contents/.claude-plugin/plugin.json --jq .content | base64 -d`
— newer upstream → suggest `/plugin update ingenium`.
