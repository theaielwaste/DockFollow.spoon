# DockFollow

Hammerspoon Spoon that automatically moves the macOS Dock to the monitor with the focused window.

When focus moves to a window on a different screen, DockFollow briefly moves the mouse pointer to the bottom-center edge of that screen so macOS shows the Dock there, then restores the pointer to its previous position.

## Installation

### Manual

1. Clone this repository, or copy the `DockFollow.spoon` directory.
2. Put `DockFollow.spoon` in `~/.hammerspoon/Spoons/`, or double-click the directory if it is packaged as a Spoon.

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

```lua
spoon.DockFollow.maxPushDuration = 0.8     -- max seconds to pulse downward at the bottom edge
spoon.DockFollow.pushInterval = 0.04       -- seconds between downward mouseMoved pulses
spoon.DockFollow.dockHeightThreshold = 60  -- vertical inset (points) used to detect Dock presence
```

## License

MIT License. Copyright (c) 2026 Andrew Bell. See [LICENSE](LICENSE).
