# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project Overview

Theme collection for **keen-docs**. Mirrors `../pure-admin-themes` on purpose — same anatomy
(theme discovery by manifest, `src/scss/<id>.scss` → `dist/<id>.css`, a `content` markdown blurb,
`pc-mode-{mode}` dark switching) so the same `build → pack → publish` CLI can drive both once the
`keendocs` CLI exists.

## Key Commands

```bash
make install                 # npm install (sass + the pure-css file: dep)
make build                   # all themes
make build THEME=cobalt2     # one theme
make clean                   # remove dist/
```

`pack` / `publish` / `validate` / `lint` intentionally fail with a pointer: they need the
`keendocs` CLI (mirroring `../pure-admin-cli`), which does not exist yet. Target names match
pure-admin-themes so the CLI can slot in without a reword.

## What a keen-docs theme IS

**A token file, not a framework copy.** This is the single biggest difference from
pure-admin-themes. A pure-admin theme `@import`s core + utilities and compiles a whole framework
stylesheet. keen-docs already links the full `pure-css` bundle (shell + grid + utilities), so a
theme only *re-colours* it: the output is `:root { --base-*; --pc-* }` and a stray shell tweak.
cobalt2 compiles to ~265 lines.

Two halves, both in `theme.json`:

1. **Colour** — the `--base-*` contract, exactly as in pure-admin-themes. Set `$base-*` in SCSS,
   emit with pure-css's two mixins.
2. **Shape** — a `keendocs` block: the *render contract* (`layout` / `pageHead` / `toc` /
   `regions` / `fonts` / `brand` / `versionControl`) that `KeenDocs.Themes.render_block/1` merges
   over its defaults. Data only, never executable layout code (deterministic / no-RCE invariant).

## What keen-docs themes do NOT have

keen-docs is a **pure-css-only** consumer — no pure-admin dependency. When porting a theme from
`../pure-admin-themes`, delete:

- the component vocabulary: `$card-*`, `$table-*`, `$btn-*`, `$modal-*`, `$input-group-*`,
  `$checkbox-*`, `$*-focus-border-color`, alert opacity knobs, `--page-loader-*`
- `@import '@keenmate/pure-admin-core/src/scss/{variables/index,core,utilities}'`
- `@include output-pc-component-variables` / `output-pc-alert-variables-{light,dark}` — those
  mixins moved to pure-admin-core in pure-css rc08; **pure-css is foundation-only** and ships
  only `output-base-css-variables` + `output-pc-css-variables`
- `variantCssClass` (`pa-color-*` is pure-admin's component variant axis)

Keep the palette, the whole `$base-*` block, and any `.pc-*` **shell** rule (e.g.
`.pc-sidebar__toggle--active`) — `pc-*` is pure-css's namespace, not pure-admin's.

## The app-shell brand surface — 13 tokens

pure-css's shell CSS *reads* these but never *defines* them, deliberately: the shell is a distinct
brand surface (a yellow navbar) independent of the `--base-*` card/page palette. Since
`--base-main-bg` is always emitted, deriving the navbar from it would let the base palette win and
erase the brand colour. Setting them in the theme is the only way to colour the shell; leave one
unset and pure-css falls back to `--base-*`.

```
--pc-navbar-bg --pc-navbar-border-color --pc-navbar-text --pc-navbar-text-secondary
--pc-sidebar-bg --pc-sidebar-text --pc-sidebar-text-secondary
--pc-sidebar-submenu-bg --pc-sidebar-submenu-hover-bg
--pc-sidebar-submenu-active-bg --pc-sidebar-submenu-active-text
--pc-footer-bg --pc-footer-border-color
```

Recompute with: read `var(--pc-*)` from the vendored `pure-css.css`, subtract the `--pc-*` it defines.

## The `@import` / `!default` mechanism (do not "fix")

A theme sets `$base-*` **before** pulling in pure-css, and `!default` keeps those values. That
requires one shared global scope, so the theme uses `@import`, never `@use`:

```scss
$base-accent-color: #ffc600;          // first
@import '@keenmate/pure-css/src/scss/base-css-variables';   // then
:root { @include output-base-css-variables; @include output-pc-css-variables; }
```

> **Note:** this needs pure-css ≥ the fix where `_base-css-variables.scss` `@import`s
> `variables/index` rather than `@use ... as *`. With `@use ... as *` Sass refuses to expose a
> member whose name already exists in the importing scope, so *every* theme that overrode anything
> died on `This module and the new module both define a variable named $base-accent-color`. Hence
> the `file:../pure-css` dependency — switch to a published range once that ships.

## Dependencies

- `@keenmate/pure-css` — **file dependency** on `../pure-css` (must exist locally), mirroring how
  pure-admin-themes file-depends on `../pure-admin/packages/core`.
- `sass` — the compiler. No CLI yet, so the Makefile calls it directly.
