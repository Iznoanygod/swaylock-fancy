# swaylock-fancy

A port of [betterlockscreen](https://github.com/betterlockscreen/betterlockscreen) to
Wayland / [swaylock-effects](https://github.com/jirutka/swaylock-effects).

It pre-renders your wallpaper once per output (blurred, dimmed, pixelated, ...) with
ImageMagick, bakes a translucent login box into the bottom-left corner, and locks with
swaylock-effects, using the same layout as betterlockscreen: the clock and greeter on
the left, the password ring on the right, status text above the ring.

![preview](examples/preview.png)

## Dependencies

- **swaylock-effects, built with the patch in `patches/`** (see below). Stock
  swaylock-effects can only draw the clock inside the ring; the patch adds
  `--time-pos`, `--date-pos`, `--message-pos` and `--layout-pos` to draw text next to it,
  and lets `--indicator-y-position` count from the bottom edge. Unpatched
  swaylock-effects still works but without a clock; plain swaylock also centres the ring.
- ImageMagick (`magick` or `convert`)
- `jq`
- One of `swaymsg` (sway), `hyprctl` (Hyprland) or `wlr-randr` to read the output layout
- Optional: `swaybg` (wallpaper outside sway), `swayidle` (for `--off`),
  `dunstctl` / `makoctl` (notifications are paused while locked), `fc-match`

Arch: `pacman -S swaylock-effects imagemagick jq` · Fedora: `dnf install swaylock-effects ImageMagick jq`

## Install

```bash
./build-swaylock.sh   # patched swaylock-effects -> ~/.local/share/swaylock-fancy/swaylock
```

```bash
./install.sh          # ~/.local/bin + example config in ~/.config/swaylock-fancy/
```

`build-swaylock.sh` fetches a pinned swaylock-effects commit, applies the patch and
installs only the binary, leaving your distro's swaylock alone; its header lists the
build dependencies per distro. It uses the `swaylock` PAM service, so
`/etc/pam.d/swaylock` must exist (it does if any swaylock package is installed).
`./install.sh system` installs the script to `/usr/local/bin` instead.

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

- The greeter text and box are baked into the image, so changing them needs `-u`.
- `--span` is not supported; each output gets its own image.
- DPMS is handled through `swayidle` / compositor commands instead of `xset`.
- Caps Lock is shown in the status-text spot above the ring rather than under the box.

## The swaylock-effects patch

`patches/swaylock-effects-text-pos.patch` adds these options (offsets are logical px
from the ring centre to the text baseline):

| Option | |
|---|---|
| `--time-pos X,Y` | draw the clock's time outside the ring |
| `--date-pos X,Y` | draw the date outside the ring (default: a line below the time) |
| `--message-pos X,Y` | draw status text (verifying, wrong, caps lock, attempts) outside the ring |
| `--layout-pos X,Y` | draw the keyboard layout outside the ring |
| `--{time,date,message,layout}-font-size N` | font sizes (logical px) |
| `--{time,date,message,layout}-align left\|center\|right` | alignment at X |
| `--indicator-x-position=-N`, `--indicator-y-position=-N` | negative values count from the right / bottom edge |

Without these options it behaves like stock swaylock-effects.
