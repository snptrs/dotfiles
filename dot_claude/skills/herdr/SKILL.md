---
name: herdr
description: Change or debug the Herdr desktop app (herdr-app, herdr-core/hc), the terminal and agent app Sean uses. Use whenever the user asks to change Herdr's layout, keys, theme, fonts, panels, tab bar, sidebar or mods, add a Herdr layout or mod (herdr.dev or GitHub), fix something in a Herdr panel, or asks how Herdr does something. Also use when a task mentions ~/.config/herdr-app.
---

# Herdr

Herdr's whole interface is files in `~/.config/herdr-app/`, applied live while the app runs.

## Read first, every time

These are rewritten by Herdr on each start, so they always match the installed version. Trust them over anything below if they disagree.

1. `~/.config/herdr-app/AGENTS.md`: the full manual (layouts, keys, settings, themes, mods, commands).
2. `herdr-app --skill`: driving the window. `hc --skill`: running terminals and agents.
3. `~/.config/herdr-app/herdr.d.ts` and `gpui-kit.d.ts`: the mod APIs. Check a method exists here before using it.

## Sean's setup

- **Layout:** `layouts/sp.json` (cloned from Herdr's `main`). Make layout changes here. Its root sets `"theme": {"light": "paper", "dark": "vague"}`.
- **Theme:** `themes/vague.json`, copied from `~/.config/ghostty/themes/vague` (also his Neovim theme).
- **Settings:** `settings.json` sets terminal font TX-02 15px, UI font Geist. Herdr has no font weight setting.
- **Side panel** (`panel-body` stack in `sp`): Changes (the `reviewer` mod, a clone of `changes`), Issues, PRs. Files is deliberately removed. Which tab bar buttons show is shared state `workspace.panels`, currently `["changes", "issues", "prs"]`.
- **His mods** (all in `mods/`, safe to edit):
  - `issues`: GitHub issues panel and dialog, copied from github.com/jankeesvw/herdr-issues. Locally patched (`openUrl` in `viewer.js` uses macOS `open` first), so never overwrite it with a fresh upstream copy.
  - `prs`: GitHub pull requests panel and dialog, built for Sean in the same style as `issues`.
  - `claude-launcher`: invisible; `cmd-shift-t` (in `keys.json`) opens a "Claude" tab running `claude`. Lives as a 0px block in the `tab-bar` row of `sp`.
  - `changes-tab`: invisible; `cmd-shift-g` opens the Changes panel (`reviewer` mod) as a full tab, or switches to one already open in the space. Also a 0px block in `tab-bar`. It opens the reviewer with `props: {list: "left"}`, which puts the file list in a column left of the diff (sidebar keeps it on top).
  - `my-chrome`: clone of `workspace-chrome` with the Herdr logo removed from the sidebar title bar. `sp` uses it for `brand` and `sidebar-footer`.
  - `my-status`: his status bar.
- Herdr's own config is not tracked in chezmoi.

## Rules

- **Never edit Herdr's shipped layouts or mods** (`main`, `terminals`, `win98`, `files`, `changes`, `tabs`, `spaces`, `agents`, `workspace-chrome`, ...). They're replaced on every start. Clone with `herdr-app do mod.clone --name X --as Y`, edit the clone, and point `sp` at it.
- After every change: `herdr-app check ~/.config/herdr-app/mods/<name>` for mods, then `herdr-app status` (its `errors` must be empty) and look for `*.error` files.
- Look at the result: `herdr-app shot <file>.png` saves the window. Crop with `sips --cropOffset <y> <x> -c <h> <w> in.png --out out.png` (offset `0 0` is ignored; use `1 1` for the top-left).
- Ask before binding a key that's already used in `keys.json`.
- Tell Sean before adding anything that reaches the network, runs programs or reads files outside its folder.

## Gotchas

- `<mod>.<command>` key actions only reach mods whose block is in the shown layout. A 0px block counts as shown.
- Shared state like `workspace.panels` has no CLI command. Set it from a mod with `setShared`; a throwaway mod opened with `herdr-app do mod.open --name tmp` works (its `mod.json` needs an `overlay` size). Delete the throwaway mod afterwards.
- Clicks (panel sizes, the theme picker's choice) live in `layouts/.state/<layout>.json`, keyed by layout name. Don't edit those; renaming a layout loses them, so write anything worth keeping into the layout file.
- Saving a mod file hot-reloads it. A dialog open at that moment shows "interrupted"; reopening it fixes that.
- To test a mod's dialog without clicking, open it from a throwaway mod with `openOverlay({ mod, kind: "dialog", props })`.
- macOS: open URLs with `exec("open", [url])`. Backgrounded `xdg-open` never fails, so a fallback after it never runs.
