# keen-docs Themes

Theme collection for [keen-docs](../keen-docs). A theme carries **two halves**:

| Half | Where | What it controls |
|---|---|---|
| **Colour** | `src/scss/<id>.scss` → `dist/<id>.css` | The `--base-*` contract + the 13 `--pc-*` app-shell tokens |
| **Shape** | `theme.json` → `keendocs` block | The render contract: layout, hero/breadcrumbs/badges, TOC placement, region toggles, fonts, brand, version control |

This mirrors [`../pure-admin-themes`](../pure-admin-themes) deliberately, so the same
`build → pack → publish` CLI can drive both.

## Quick start

```bash
make install          # sass + the pure-css file: dep
make build            # all themes → <id>/dist/<id>.css
make build THEME=cobalt2
```

## Themes

| id | name | modes |
|---|---|---|
| `cobalt2` | Cobalt2 | dark only |

## A theme is a token file

keen-docs already links the whole `pure-css` bundle — shell, grid, utilities. A theme does **not**
recompile that; it only re-colours it. So the compiled output is essentially:

```css
:root { --base-accent-color: #ffc600; /* … */ --pc-navbar-bg: #0d1f2d; /* … */ }
```

cobalt2 is ~265 lines. That is the point of the `--base-*` contract: *a theme is nothing more than
a set of `--base-*` values*, and because the chrome, the `kd-*` content and every embedded
KeenMate web component read the same variables, overriding them re-themes all of it at once.

## Adding a theme

1. `mkdir -p <id>/src/scss` and write `<id>/theme.json` (`$schema` →
   `../schemas/keen-docs-theme.schema.json`). Any directory holding a `theme.json` **is** a theme —
   discovery is automatic.
2. Author `<id>/src/scss/<id>.scss`: set `$base-*`, then
   `@import '@keenmate/pure-css/src/scss/base-css-variables'`, then emit inside `:root`.
3. `make build THEME=<id>`.

Porting one from `../pure-admin-themes`? See CLAUDE.md — the component layer
(`$card-*`/`$btn-*`/`$table-*`, `output-pc-component-variables`, …) must come out; keen-docs has no
pure-admin dependency.
