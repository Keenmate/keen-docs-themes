# keen-docs Themes - Makefile
# Build, pack, and publish theme packages
#
# Usage:
#   make build                  Build all themes
#   make build THEME=cobalt2    Build only cobalt2
#   make clean                  Clean all dist dirs

# --- Windows recipe-shell fix -------------------------------------------------
# GNU make on Windows picks Git's bare `usr/bin/sh.exe` as the recipe shell.
# Launched from cmd.exe / PowerShell, that sh runs npm/npx's Unix shell-shims,
# whose `#!/usr/bin/env bash` searches PATH for `bash` — and on a stock Windows
# PATH the first hit is `C:\Windows\System32\bash.exe` (WSL bash), which can't
# see Windows paths and dies with "No such file or directory". Pinning the
# recipe shell to Git's FULL bash launcher rebuilds PATH with `/usr/bin` first
# so `env bash` resolves to MSYS bash regardless of the launching shell. The
# `?` in the check matches the space in "Program Files" (a literal space would
# make $(wildcard) split into two never-matching patterns); guarded so it's a
# no-op when Git isn't at the default location.
ifeq ($(OS),Windows_NT)
  ifneq ($(wildcard C:/Program?Files/Git/bin/bash.exe),)
    SHELL := C:/Program Files/Git/bin/bash.exe
  endif
endif
# -----------------------------------------------------------------------------

.PHONY: help install build pack publish validate lint clean

THEME ?=

# Theme discovery: any directory holding a theme.json IS a theme (same rule as
# pure-admin-themes). `make build THEME=x` narrows it to one.
THEMES := $(patsubst %/theme.json,%,$(wildcard */theme.json))
TARGETS := $(if $(THEME),$(THEME),$(THEMES))

help:
	@echo "keen-docs Themes"
	@echo ""
	@echo "  make install                Install dependencies (sass)"
	@echo "  make build   [THEME=name]   Compile src/scss/<id>.scss -> dist/<id>.css"
	@echo "  make clean                  Remove dist/ directories"
	@echo ""
	@echo "  discovered themes: $(THEMES)"
	@echo ""
	@echo "  pack / publish / validate / lint await the keendocs CLI"
	@echo "  (mirroring ../pure-admin-cli); see CLAUDE.md."
	@echo ""

install:
	npm install

# Compile with plain sass. pure-admin-themes drives this through the `pureadmin`
# CLI; keen-docs has no CLI yet, so the Makefile calls sass directly and the
# target names are kept identical so the CLI can slot in without a reword.
# --silence-deprecation=import mirrors pure-admin-themes: the theme entry uses
# @import so its $base-* overrides land in the same global scope pure-css's
# !default variables read (see CLAUDE.md "The @import / !default mechanism").
build:
	@for t in $(TARGETS); do \
	  if [ ! -f "$$t/theme.json" ]; then echo "  no such theme: $$t"; exit 1; fi; \
	  mkdir -p "$$t/dist"; \
	  echo "  building $$t"; \
	  npx sass --no-source-map --silence-deprecation=import \
	    --load-path=node_modules \
	    "$$t/src/scss/$$t.scss" "$$t/dist/$$t.css"; \
	done

pack publish validate lint:
	@echo "'$@' needs the keendocs CLI (not built yet) — see CLAUDE.md."
	@exit 1

clean:
	@for t in $(THEMES); do rm -rf "$$t/dist"; done; rm -rf dist; echo "  cleaned"
