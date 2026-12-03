# Product

<!-- impeccable:product-schema 1 -->

## Users

One person: the owner of this fork, on his own Ryzen notebook (1920x1080 panel,
AMD Barcelo integrated GPU, touchpad). He works in it all day (code editor,
browser, terminal running Claude Code) and moves between several workspaces
with three-finger swipes and Super+Tab. The redesigned surfaces are for him
alone; they do not have to suit other Ryoku users or upstream.

## Product Purpose

Ryoku is a complete Wayland desktop (Hyprland, a Quickshell shell, a Hub for
settings) that is ready to live in the moment it is installed. This fork is the
owner's personal edition of it: the same desktop, with surfaces reshaped to his
taste. Success is a desktop he enjoys using and that never stutters.

## Positioning

A finished desktop with taste already applied and every choice behind a control
you can find, not a pile of dotfiles. In this fork, the owner's taste overrides
Ryoku's house style wherever he asks for it.

## Operating Context

- The workspace overview (`modules/overview/`) opens with Super+Tab or a
  three-finger swipe up and closes with a swipe down; three fingers sideways
  switch workspaces, also while the overview is open.
- Workspaces are grouped into desktops of ten ids each (desktop d owns ids
  d*10+1 .. d*10+10).
- He keeps a dark, mostly black wallpaper, and Game Mode stays off unless he is
  gaming.

## Capabilities and Constraints

- Platform: a Linux desktop shell in Qt Quick/QML (Quickshell 0.3, Qt 6.11) on
  Hyprland 0.57, not a browser: no HTML or CSS, and web tooling does not apply.
- The overview must keep working exactly as it does now: desktops (groups of
  ten), dragging a window to another workspace or desktop, closing and focusing
  windows from it, and the gestures and shortcuts above.
- The overview should show, besides the workspaces: the clock, date and weather;
  the details of each workspace (its number, window count, open apps, focused
  window title); system state (battery, CPU, memory, network, volume); and the
  media playing (cover, title, artist, play/pause).
- Performance is a hard constraint on an integrated GPU: no per-frame resize of
  layered or clipped items, no live window capture; animation must hold 60 fps.
- UI text is in English (the system language).

## Brand Commitments

- The workspace overview does not follow Ryoku's paper-and-ink house style. The
  owner asked for it to be "elegante, retrô e bem moderno" (elegant, retro and
  very modern), with rounded corners and smooth transitions, and for the
  transition between workspaces to be improved.

## Evidence on Hand

- Live data the shell already exposes: windows, workspaces and outputs (`Wm`),
  battery, network, audio, media players (MPRIS), weather, CPU and memory
  services under `shell/services/`.
- No customer, benchmark or marketing content exists or is needed.

## Product Principles

- Smoothness before spectacle: a transition that drops frames is worse than no
  transition.
- Everything he needs at a glance in one place, without opening another panel.
- His taste over the house style, his workflow over defaults.
