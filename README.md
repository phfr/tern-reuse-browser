# Reuse Browser

A plugin for the [Tern](https://github.com/stencil-hq/tern) terminal.

Tern always opens a clicked web link in a new browser block. With this plugin,
the link loads in the browser block already on screen in the same tab, or in a
new browser tab of that block with Shift held.

Tested with Tern 1.0.2 on macOS.

## Install

```sh
tern plugin install git@github.com:phfr/tern-reuse-browser.git
```

If a copy is already installed, add `--force` to replace it.

To use a checkout where it is, so that edits apply at once:

```sh
tern plugin link DIR
```

`link` has no `--force`: remove an installed copy first.

To remove the plugin:

```sh
tern plugin remove reuse-browser
```

If you linked it, use `tern plugin unlink reuse-browser` instead.

## What a click does

| Click or situation | Result |
| --- | --- |
| Cmd-click | Loads the link in the visible browser block of the tab. A docked block is preferred over a floating one. |
| Shift+Cmd-click | Opens the link in a new browser tab of that block, keeping the page that was open. |
| Either, no visible browser block in the tab | Opens a new block. |
| Option+Cmd-click | Opens the default browser, as Tern does without the plugin. |
| Link right-click menu | Unchanged. Its Open link in Tern always opens a new block. |

Some things are left alone:

- Hidden or stashed floating browsers, and blocks an agent drives, are never
  reused.
- GitHub pull request, issue and Actions pages stay with Tern's GitHub block
  while Settings > General > Links > Open GitHub pages in Tern is on.
- Nothing changes when Settings > General > Links > Open web links in is
  Default browser.

## Limitations

- Cmd-click replaces the page that was open; Cmd+[ goes back.
- Only clicks with Cmd held are handled. With Settings > General > Links > Open links with
  set to Click, a plain click still opens a new block, because the plugin cannot
  tell it from the items of the link menu.
- Links in panes on remote hosts open a new block.

## Tests

```sh
tests/run.sh
```

This needs `tern` on the `PATH`. It plays the scenarios in `tests/` in a
simulated window, without loading real pages or touching your running Tern or
its settings, and exits with an error if a check fails. Screenshots and logs go
to `tests/out/`.
