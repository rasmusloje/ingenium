---
name: version
description: >-
  Show the installed foundry plugin version. Use when the user asks "which foundry
  version", "foundry version", "is foundry up to date". Danish: "hvilken version af
  foundry", "er foundry opdateret".
---

# foundry · version

Run `foundry-launch -Version` with the **Bash** tool — a bash script on the Bash tool's
PATH when the plugin is enabled, never PowerShell (Windows: not on its PATH) — and print
its one line, e.g. `foundry 0.8.0`. Asked whether it's up to date → also compare with the latest
published version:
`gh api repos/rasmusloje/foundry/contents/.claude-plugin/plugin.json --jq .content | base64 -d`
— newer upstream → suggest `/plugin update foundry`.
