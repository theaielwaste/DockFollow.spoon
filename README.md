# DockFollow

Hammerspoon Spoon that automatically moves the macOS Dock to the monitor with the focused window.

When focus moves to a window on a different screen, DockFollow briefly moves the mouse pointer to the bottom-center edge of that screen so macOS shows the Dock there, then restores the pointer to its previous position.

## Installation

### Manual

1. Download [`DockFollow.spoon.zip`](https://github.com/theaielwaste/DockFollow.spoon) from this repository, or clone it.
2. Unzip it if needed, then double-click `DockFollow.spoon`. Hammerspoon installs it in `~/.hammerspoon/Spoons/`.

You can also copy the `DockFollow.spoon` directory into `~/.hammerspoon/Spoons/`.

### SpoonInstall

```lua
hs.loadSpoon("SpoonInstall")
spoon.SpoonInstall.repos.DockFollow = {
    url = "https://github.com/theaielwaste/DockFollow.spoon",
    desc = "DockFollow.spoon repository",
    branch = "main",
}
spoon.SpoonInstall:andUse("DockFollow", {
    repo = "DockFollow",
    start = true,
})
```

If this Spoon is accepted into the official repository, SpoonInstall can also install it from there.

## Usage

```lua
hs.loadSpoon("DockFollow"):start()
```

Call `spoon.DockFollow:stop()` to stop watching focus changes.

## Configuration

| Variable | Default | Meaning |
| --- | --- | --- |
| `moveDelay` | `0.15` | Seconds to wait at the bottom edge before pushing the pointer 1px further down. |
| `restoreDelay` | `0.05` | Seconds to wait after that push before restoring the original mouse position. |

```lua
hs.loadSpoon("DockFollow")
spoon.DockFollow.moveDelay = 0.15
spoon.DockFollow.restoreDelay = 0.05
spoon.DockFollow:start()
```

## License

MIT License. Copyright (c) 2026 Andrew Bell. See [LICENSE](LICENSE).
