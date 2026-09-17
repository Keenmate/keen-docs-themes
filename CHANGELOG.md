# Changelog

All notable changes to keen-docs themes are documented here. Format based on
[Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

### Added

- **Repo scaffolding**, mirroring `../pure-admin-themes`: Makefile (theme discovery by
  `theme.json`, `build` / `clean`, the Windows recipe-shell fix), `package.json`, `.gitignore`,
  `.keendocs.example.json`, and `schemas/keen-docs-theme.schema.json`.
- **`schemas/keen-docs-theme.schema.json`** — adapted from `pure-admin-theme.schema.json`. Drops
  `variantCssClass`, `coreVersion` and the component-only feature flags (`compactMode`,
  `sidebarIconMode`, `highContrast`); adds the **`keendocs` render-contract block** (`layout`,
  `pageHead`, `toc`, `regions`, `fonts`, `brand`, `versionControl`).
- **`cobalt2`** — first theme, ported from `pure-admin-themes/cobalt2`. Palette and the whole
  `$base-*` block kept verbatim; pure-admin's component layer removed. Compiles to a ~265-line
  token file (4 rules, no framework copy).

### Notes

- Depends on `@keenmate/pure-css` via `file:../pure-css`, because the theme path needs a pure-css
  fix: `_base-css-variables.scss` used `@use 'variables/index' as *`, which makes Sass refuse to
  expose a member already named in the importing scope — so every theme that overrode any
  `$base-*` failed to compile. Switch to a published version range once that ships.
