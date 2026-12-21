# swaylock-fancy

A port of [betterlockscreen](https://github.com/betterlockscreen/betterlockscreen) to
Wayland / [swaylock-effects](https://github.com/jirutka/swaylock-effects).

It pre-renders your wallpaper once per output (blurred, dimmed, pixelated, ...) with
ImageMagick, bakes a translucent login box into the bottom-left corner, and locks with
swaylock-effects, placing the clock and the password ring inside that box.

## Dependencies

- **swaylock-effects** (provides the `swaylock` binary). Plain swaylock works too, but
  without the clock and with the ring stuck in the middle of the screen.
- ImageMagick (`magick` or `convert`)
- `jq`
- One of `swaymsg` (sway), `hyprctl` (Hyprland) or `wlr-randr` to read the output layout
- Optional: `swaybg` (wallpaper outside sway), `swayidle` (for `--off`),
  `dunstctl` / `makoctl` (notifications are paused while locked), `fc-match`

Arch: `pacman -S swaylock-effects imagemagick jq` · Fedora: `dnf install swaylock-effects ImageMagick jq`

## Install

```bash
./install.sh          # ~/.local/bin + example config in ~/.config/swaylock-fancy/
./install.sh system   # /usr/local/bin
```

## Usage

Generate the cached images (re-run this when you change wallpaper or monitors):

```bash
swaylock-fancy -u ~/Pictures/wallpaper.jpg
```

Lock:

```bash
swaylock-fancy -l dimblur
```

| Option | |
|---|---|
| `-u, --update <PATH>` | image or directory (random pick); repeat once per output for different images |
| `-l, --lock [EFFECT]` | lock with a cached effect |
| `-s, --suspend [EFFECT]` | lock, then suspend |
| `-w, --wall <EFFECT>` | set the cached image as wallpaper |
| `--display <N\|NAME>` | only draw the box on output N (1-based) or named NAME |
| `--off <N>` | power outputs off after N seconds while locked |
| `--fx a,b,c` | effects to render (default: all) |
| `--dim N`, `--blur N`, `--pixel N,N`, `--color HEX` | effect settings |
| `--text TEXT`, `--desc TEXT` | text next to the ring / description box bottom-right |
| `--time-format FMT`, `--date-format FMT` | strftime formats of the clock |
| `--show-layout` | show the keyboard layout |
| `-- ARGS` | pass extra arguments to swaylock |

Effects: `resize` (none), `dim`, `blur`, `dimblur`, `pixel`, `dimpixel`, `color`.

### sway config

```
bindsym $mod+Escape exec swaylock-fancy -q -l dimblur

exec swayidle -w \
    timeout 300 'swaylock-fancy -q -l dimblur' \
    timeout 330 'swaymsg "output * power off"' resume 'swaymsg "output * power on"' \
    before-sleep 'swaylock-fancy -q -l dimblur -- --daemonize'
```

`--daemonize` makes swaylock fork once the screen is locked, so `swayidle -w` lets the
system sleep only after the lock is up.

## Configuration

Copy `examples/swaylock-fancyrc` to `~/.config/swaylock-fancy/swaylock-fancyrc`. Colors,
the font, the ring size and the box geometry are all there. Geometry is in logical
pixels and is scaled per output, so HiDPI screens get a sharp box. Changes to the box
(text, size, colours of the box) need a fresh `-u`; ring and clock colours apply on the
next lock.

`~/.config/swaylock-fancy/custom-pre.sh` and `custom-post.sh` are sourced before locking
and after unlocking, as in betterlockscreen.

## Differences from betterlockscreen

- The clock is drawn **inside** the ring: swaylock-effects cannot place the clock text
  separately. The greeter text is baked into the image next to the ring.
- swaylock-effects uses one indicator position for every output. On multi-monitor
  setups the box is placed relative to the shortest output, so on a taller monitor it
  sits a little above the bottom edge. Use `--display` to show the box on one output only.
- `--span` is not supported; each output gets its own image instead.
- DPMS is handled through `swayidle` / compositor commands instead of `xset`.
- The verifying / wrong texts are swaylock-effects' own, so they can't be renamed.
