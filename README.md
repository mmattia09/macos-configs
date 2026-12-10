# macOS Configs

Personal configuration files for my macOS setup: keyboard remapping, tiling window
management and video-editing keyboard layouts. Everything here is plain text so it can be
diffed, versioned and restored on a fresh machine.

```
.
├── karabiner/
│   ├── 01…11-*.json        # Karabiner-Elements complex modifications, one rule per file
│   ├── karabiner.json      # the complete Karabiner config, ready to drop in
│   └── script_helpers/     # shell scripts the rules shell out to
├── aerospace.toml          # AeroSpace tiling window manager config
└── finalcutpro.commandset  # Final Cut Pro keyboard command set (binary plist)
```

---

## Table of contents

- [The layered idea behind this setup](#the-layered-idea-behind-this-setup)
- [`karabiner/` — Karabiner-Elements](#karabiner--karabiner-elements)
  - [Rule reference](#rule-reference)
  - [Installing the rules](#installing-the-rules)
- [`aerospace.toml` — AeroSpace](#aerospacetoml--aerospace)
- [`finalcutpro.commandset` — Final Cut Pro](#finalcutprocommandset--final-cut-pro)

---

## The layered idea behind this setup

The three files are not independent — they are designed around one central idea: **turn
otherwise wasted keys into modifiers**, so that the hands never leave the home area.

| Physical key | What it becomes |
| --- | --- |
| `caps lock` (held) | `⌃⌥⇧` — the "hyper"/super modifier used by AeroSpace and by the shell-command rules |
| `caps lock` (tapped) | `_` (underscore) |
| `tab` (held) | `⌘` |
| `tab` (tapped) | `tab` |
| `fn` | `⌃⌥⌘ + E` (a single-key trigger for whatever app listens on that chord) |
| `home` / `end` | Instant Finder shortcuts to two frequently used locations |
| `page up` / `page down` | `⌘+` / `⌘-` (zoom), handy with presenter remotes and external keypads |

Because Caps Lock emits `⌃⌥⇧`, every AeroSpace binding in `aerospace.toml`
(`alt-ctrl-shift-*`) is reachable as **Caps Lock + key**, and adding `⌘` on top
(`cmd-alt-ctrl-shift-*`) is **Caps Lock + Tab + key**.

The two layers also compose in a less obvious way: since Karabiner turns `page up`/`page
down` into `⌘=`/`⌘-` while letting the held modifiers through, **Caps Lock + Page Up/Down**
arrives at AeroSpace as `cmd-alt-ctrl-shift-equal`/`-minus` — which is exactly what the
window resize bindings listen for.

---

## `karabiner/` — Karabiner-Elements

[Karabiner-Elements](https://karabiner-elements.pqrs.org/) is a low-level keyboard
customizer for macOS. This folder holds the configuration twice over:

- **[`karabiner.json`](karabiner/karabiner.json)** — the complete config as
  Karabiner-Elements writes it, so a fresh machine can be set up by copying one file. The
  only edit is the removal of the `machine_specific` block, which holds a per-device UUID
  and local paths; Karabiner writes a fresh one on first run.
- **`01…11-*.json`** — the same 11 complex modifications split one per file, so each remap
  can be read, diffed and copied on its own. Reassembled they are byte-identical to the
  `rules` array of the full config.

The numbers preserve the original rule order, which is also the order Karabiner evaluates
them in when two rules could match the same key.

### Rule reference

<details>
<summary><b>01 — <code>recut cut → X to B</code></b> · press <kbd>X</kbd> to cut in Recut</summary>

<br>

Active **only when [Recut](https://getrecut.com/) is the frontmost app**
(`^co\.tinywins\.recut$`). Remaps <kbd>X</kbd> to <kbd>B</kbd>, which is Recut's "cut
selection" command. Any modifier may be held (`"optional": ["any"]`), so `⌘X` also arrives
as `⌘B`.

The point is muscle memory: <kbd>X</kbd> is the blade key in Final Cut Pro, so the same
finger does the same job in both apps.

**File:** [`01-recut-cut-to-x-to-b.json`](karabiner/01-recut-cut-to-x-to-b.json)

</details>

<details>
<summary><b>02 — <code>recut delete → Z to Delete</code></b> · press <kbd>Z</kbd> to delete in Recut</summary>

<br>

Recut only. Remaps <kbd>Z</kbd> to <kbd>⌫</kbd> (`delete_or_backspace`), putting "remove
this take" under the left pinky instead of on the far side of the keyboard. Modifiers pass
through as optional.

**File:** [`02-recut-delete-to-z-to-delete.json`](karabiner/02-recut-delete-to-z-to-delete.json)

</details>

<details>
<summary><b>03 — <code>recut playback at 2x → E to L L</code></b> · one key for double-speed playback</summary>

<br>

Recut only. A single press of <kbd>E</kbd> sends <kbd>L</kbd> <kbd>L</kbd> in rapid
succession. Recut uses the classic JKL transport, where each extra <kbd>L</kbd> steps the
playback rate up — so two of them means **2× forward playback** from one keystroke.

**File:** [`03-recut-playback-at-2x-to-e-to-l-l.json`](karabiner/03-recut-playback-at-2x-to-e-to-l-l.json)

</details>

<details>
<summary><b>04 — <code>volume up and down for Apple Music</code></b> · <kbd>Caps Lock</kbd>+<kbd>Space</kbd> toggles the music volume</summary>

<br>

Global. `⌃⌥⇧ + Space` (i.e. **Caps Lock + Space** with rule 11 active) runs the shell
script:

```
/Users/$(whoami)/script_helpers/toggle_music_volume.sh
```

The script is a one-key ducking switch for when someone starts talking: an `osascript` call
that reads Music's `sound volume` and flips it between **100** (anything below 100 jumps
back to full) and **10**.

> **Dependency:** the rule shells out to an absolute path, so it is a no-op unless the
> script sits at `~/script_helpers/toggle_music_volume.sh` and is executable:
>
> ```bash
> cp -R karabiner/script_helpers ~/ && chmod +x ~/script_helpers/*.sh
> ```

**Script:** [`script_helpers/toggle_music_volume.sh`](karabiner/script_helpers/toggle_music_volume.sh)

**File:** [`04-volume-up-and-down-for-apple-music.json`](karabiner/04-volume-up-and-down-for-apple-music.json)

</details>

<details>
<summary><b>05 — <code>page up/down → ⌘+/⌘-</code></b> · turn the paging keys into zoom keys</summary>

<br>

Global, two manipulators in one rule:

| From | To |
| --- | --- |
| <kbd>Page Up</kbd> | `⌘` + `=` (zoom in) |
| <kbd>Page Down</kbd> | `⌘` + `-` (zoom out) |

Modifiers are optional, so the mapping fires however the keys are pressed. Useful on
full-size keyboards, remote presenters and numeric keypads whose paging keys would
otherwise go unused — and it makes zooming a single, non-chorded keystroke in browsers,
editors and timelines.

Because held modifiers pass through untouched, **Caps Lock + Page Up/Down** comes out as
`⌃⌥⇧⌘=` / `⌃⌥⇧⌘-`, which AeroSpace binds to `resize smart +50` / `-50`. Same two keys:
zoom the content on their own, resize the window with the super key held.

**File:** [`05-page-up-down-to-cmd-cmd.json`](karabiner/05-page-up-down-to-cmd-cmd.json)

</details>

<details>
<summary><b>06 — <code>accenti vocali</code></b> · Italian accented vowels on a US keyboard</summary>

<br>

The biggest rule in the set: **10 manipulators** that let a US/ANSI layout type Italian
accents without switching input source or holding dead keys.

It works by **simultaneous key detection** — press a vowel together with a digit within
**65 ms** (`basic.simultaneous_threshold_milliseconds: 65`), in any order
(`key_down_order`/`key_up_order` are `insensitive`).

| Chord | Output | How it is produced |
| --- | --- | --- |
| <kbd>A</kbd>+<kbd>1</kbd> | `à` | `` ` `` dead key, then `a` |
| <kbd>A</kbd>+<kbd>2</kbd> | `á` | `⌥E` dead key, then `a` |
| <kbd>E</kbd>+<kbd>1</kbd> | `è` | `` ` `` then `e` |
| <kbd>E</kbd>+<kbd>2</kbd> | `é` | `⌥E` then `e` |
| <kbd>I</kbd>+<kbd>1</kbd> | `ì` | `` ` `` then `i` |
| <kbd>I</kbd>+<kbd>2</kbd> | `í` | `⌥E` then `i` |
| <kbd>O</kbd>+<kbd>1</kbd> | `ò` | `` ` `` then `o` |
| <kbd>O</kbd>+<kbd>2</kbd> | `ó` | `⌥E` then `o` |
| <kbd>U</kbd>+<kbd>1</kbd> | `ù` | `` ` `` then `u` |
| <kbd>U</kbd>+<kbd>2</kbd> | `ú` | `⌥E` then `u` |

So **`1` = grave** (the common Italian accent) and **`2` = acute** (needed for `perché`,
`né`, `poiché`…). `detect_key_down_uninterruptedly` is enabled so ordinary fast typing of
a vowel followed by a digit is not mistaken for a chord.

> Requires a layout where `` ` `` and `⌥E` behave as dead keys (US / U.S. International /
> ABC). On a true Italian layout the outputs would differ.

**File:** [`06-accenti-vocali.json`](karabiner/06-accenti-vocali.json)

</details>

<details>
<summary><b>07 — <code>end → open ~/hub/%temp in Finder</code></b> · one key to the scratch folder</summary>

<br>

Global. <kbd>End</kbd> runs `open '/Users/mattia/hub/%temp'`, opening the personal
scratch/downloads-staging folder in Finder. Modifiers optional.

> **Machine-specific:** the path is hard-coded to `/Users/mattia`. Change it when
> restoring on another account.

**File:** [`07-end-to-open-temp-folder.json`](karabiner/07-end-to-open-temp-folder.json)

</details>

<details>
<summary><b>08 — <code>home → open /Volumes/vvault in Finder</code></b> · one key to the external drive</summary>

<br>

Global. <kbd>Home</kbd> runs `open /Volumes/vvault`, jumping straight to the `vvault`
volume (the media/archive drive). Modifiers optional. Together with rule 07, the
`Home`/`End` pair becomes a two-key file-navigation cluster.

> Silently does nothing when the volume is not mounted.

**File:** [`08-home-to-open-vvault-volume.json`](karabiner/08-home-to-open-vvault-volume.json)

</details>

<details>
<summary><b>09 — <code>tab → ⌘ when held, tab when tapped</code></b> · dual-role Tab key</summary>

<br>

Global dual-role remap:

- **Tapped alone** (`to_if_alone`) → a normal <kbd>Tab</kbd>.
- **Held with another key** → <kbd>⌘</kbd> (`left_command`).

This puts Command under the left pinky's *home row* neighbour, so `⌘C`, `⌘V`, `⌘T`, `⌘W`
are all reachable without the thumb stretching under the palm. Combined with rule 11,
holding **Caps Lock + Tab** produces the full `⌃⌥⇧⌘` "hyper" chord used by the
`cmd-alt-ctrl-shift-*` AeroSpace bindings.

> **Note:** while Tab is held it *is* Command, so app-switching with `⌘Tab` has to be done
> with the physical Command key.

**File:** [`09-tab-to-command-hold-tab-alone.json`](karabiner/09-tab-to-command-hold-tab-alone.json)

</details>

<details>
<summary><b>10 — <code>fn → ⌃⌥⌘+E</code></b> · the globe key as a single-shot trigger</summary>

<br>

Global. The <kbd>fn</kbd> / 🌐 key, which macOS otherwise reserves for its own switcher,
is turned into the chord `⌃⌥⌘ + E` — a rare combination that no app claims by default, so
it can be bound as a global hotkey in a launcher, a recorder, or any app that listens for
it. Modifiers optional.

**File:** [`10-fn-to-ctrloptcmd-e.json`](karabiner/10-fn-to-ctrloptcmd-e.json)

</details>

<details>
<summary><b>11 — <code>caps lock → ⌃⌥⇧ when held, <code>_</code> when tapped</code></b> · the keystone of the layout</summary>

<br>

Global dual-role remap, and the one every other shortcut is built on:

- **Held** → `⌃⌥⇧` (`left_shift` with `left_control` + `left_option`) — the "hyper" modifier.
- **Tapped alone** (`to_if_alone`) → `_` (`⇧` + `-`), i.e. an underscore.

Holding Caps Lock is what makes the AeroSpace `alt-ctrl-shift-*` bindings and the
shell-command rule 04 comfortable to reach; tapping it gives a dedicated
underscore key for `snake_case` file and variable names. Caps Lock's original function is
given up entirely.

**File:** [`11-caps-lock-to-hyper-underscore-alone.json`](karabiner/11-caps-lock-to-hyper-underscore-alone.json)

</details>

### Installing the rules

**A. Take everything** — quit Karabiner-Elements, copy the full config into place, start it
again:

```bash
cp karabiner/karabiner.json ~/.config/karabiner/karabiner.json
```

The numbered files are **bare rule objects** (`description` + `manipulators`), so they are
not a drop-in config on their own. Two ways to use them individually:

**B. Merge into an existing profile** — put the rule objects into
`~/.config/karabiner/karabiner.json` under
`profiles[0].complex_modifications.rules`:

```bash
jq -s '{profiles:[{complex_modifications:{rules:.}}]}' karabiner/[0-9]*.json
```

**C. Install as an importable asset** — wrap them in the asset format and drop the result
into `~/.config/karabiner/assets/complex_modifications/`, then enable the rules from
*Karabiner-Elements → Complex Modifications → Add rule*:

```bash
jq -s '{title:"macos-configs",rules:.}' karabiner/[0-9]*.json > ~/.config/karabiner/assets/complex_modifications/macos-configs.json
```

Karabiner-Elements picks up changes to its config automatically; assets are read when the
"Add rule" sheet is opened.

---

## `aerospace.toml` — AeroSpace

Config for [AeroSpace](https://nikitabobko.github.io/AeroSpace/), an i3-like tiling window
manager for macOS that works without disabling SIP. Lives at
`~/.config/aerospace/aerospace.toml`.

**General behaviour**

- `config-version = 2`, with `persistent-workspaces` listed explicitly. Version 2's only
  behavioural change is that this list is no longer inferred from the right-hand side of
  the workspace bindings, so it has to be spelled out — otherwise the lettered and unused
  numeric workspaces would stop existing while empty. AeroSpace warns on every reload
  without the key, from 0.21.0 on.
- Starts at login; no startup commands.
- Container normalization enabled (flatten single-child containers, alternate orientation
  when nesting).
- Default layout `tiles`, orientation `auto` (horizontal on wide monitors, vertical on
  tall ones); accordion padding `30`.
- QWERTY key mapping; the mouse re-centers on the newly focused monitor.
- Gaps: `10` inner (both axes), outer `30` left/right, `15` top, `20` bottom.

**Main mode bindings.** Two modifier groups are used throughout — under the Karabiner
layout above, **`SUPER` = Caps Lock** and **`SUPER+⌘` = Caps Lock + Tab**:

| Binding | Action |
| --- | --- |
| `SUPER H J K L` | Move the focused window (vim directions) |
| `SUPER+⌘ H J K L` | `join-with` — merge the window into the neighbouring container |
| `SUPER 1…5 M F Z C X W O R` | Focus a workspace (all but `C` launch their app if empty) |
| `SUPER+⌘ 1…5 M F Z C X W O R` | Move the window to that workspace **and** follow it |
| `SUPER Page Up` / `Page Down` | Resize the window smart `+50` / `-50` |
| `SUPER T` / `A` | Layout: tiles / accordion |
| `SUPER+⌘ T` | Layout: floating ⇄ tiling |
| `⌥Tab` | Workspace back-and-forth |
| `⌥⇧Tab` | Move the current workspace to the next monitor (wrapping) |
| `SUPER+⌘ \` | Enter *service* mode |

Floating sits on `SUPER+⌘ T` rather than on `F`, which is now the Finder workspace. The
resize bindings are written as `cmd-alt-ctrl-shift-equal`/`-minus` because that is what
Karabiner's page-key rule actually delivers — see
[the note above](#the-layered-idea-behind-this-setup).

**Service mode** (a one-shot mode that returns to `main`). It sits on `SUPER+⌘ \` rather
than on `S`: the left hand already holds Caps Lock + Tab, so a key under that same hand is
easy to brush by accident, and in service mode none of the bindings above work while
`backspace` closes every window but the focused one. The menu bar shows `(S)` — AeroSpace
prefixes the title with the first letter of any non-`main` binding mode — so you can tell
at a glance that you are in it; `esc` gets you out.

| Key | Action |
| --- | --- |
| `esc` | Reload the config and exit the mode |
| `r` | Flatten the workspace tree (reset the layout) |
| `backspace` | Close all windows except the current one |

**Workspaces.** Numbers are free-form; letters are dedicated to one app each.

| Workspace | Contents | Auto-launched app (`open -b`) |
| --- | --- | --- |
| `1` | Video editing — Recut (`co.tinywins.recut`), Final Cut Pro (`com.apple.FinalCutApp`) | — |
| `2` `3` `4` `5` | Free | — |
| `M` | Music | `com.apple.Music` |
| `F` | Finder | `com.apple.finder` (opens `~`) |
| `Z` | Zen Browser | `app.zen-browser.zen` |
| `C` | Coding — Claude | — (assigned, never launched) |
| `X` | Calendar — Notion Calendar | `com.cron.electron` (still its old Cron id) |
| `W` | Messaging — WhatsApp | `net.whatsapp.WhatsApp` |
| `O` | Notes — Obsidian | `md.obsidian` |
| `R` | Reminders | `com.apple.reminders` |

Apps reach their workspace through `on-window-detected` rules, which fire when a window
appears. Every lettered workspace except `C` additionally **launches its app on demand**:
the binding runs `workspace <WS>` and then, guarded by
`aerospace list-windows --workspace <WS> --count`, an `open -b <bundle-id>` — so the app
is started only when the workspace is empty, and focusing a workspace that already has
windows never steals focus or spawns duplicates. `C` deliberately opts out: Claude lands
there when it is running, but `SUPER + C` is a plain workspace switch and never starts it.

Two Karabiner interactions to keep in mind:

- Rule 09 turns a held **Tab** into ⌘, so the `⌥Tab` / `⌥⇧Tab` bindings need a quick,
  deliberate Tab tap.
- Rule 01 rewrites <kbd>X</kbd> into <kbd>B</kbd> **while Recut is frontmost**, whatever
  modifiers are held — so `SUPER + X` does not reach AeroSpace from inside Recut, and the
  calendar workspace has to be reached another way there. Every other app is unaffected.

---

## `finalcutpro.commandset` — Final Cut Pro

A Final Cut Pro command set: an Apple **binary plist** mapping command identifiers to key
equivalents, covering ~124 commands. Import it via *Final Cut Pro → Commands → Import…*,
or copy it to `~/Library/Application Support/ProApps/Command Sets/`.

To inspect it as readable JSON without changing the file:

```bash
plutil -convert json -o - finalcutpro.commandset
```

The layout is built for **one-hand, no-modifier editing**: the left hand stays on the
letter keys for edit operations while the right hand works the mouse/trackpad.

**Single-key edit commands**

| Key | Command | Key | Command |
| --- | --- | --- | --- |
| `X` | Blade at playhead | `S` | Freeze frame |
| `W` | Detach audio | `D` | Create compound clip |
| `N` | Add default video effect | `V` | Enable / disable edit |
| `Q` | Trim end | `Z` | Trim start |
| `C` | Delete | `H` | Retime hold |
| `M` | Add marker | `T` | Zoom to fit |
| `A` | Arrow / range-selection tool | `R` | Range-selection tool |
| `G` | Insert gap | `<` | Cut |

**Transport (JKL, extended)**

| Key | Command |
| --- | --- |
| `J` | Jog backward |
| `K` | Stop |
| `L` / `E` | Jog forward (two keys for the same command) |
| `Space` or `⌃Space` | Play / pause |
| `?` / `⌃⇧?` | Play around current frame |
| `⌘L` | Loop playback |
| `⇧⌘F` | Play fullscreen |
| `Tab` | Next clip |
| `⌥←` / `⌥→` | Jump to previous / next subframe |
| `fn←` / `fn→` | Jump to previous / next frame |
| `⇧fn←` / `⇧fn→` | Jump backward / forward 10 frames |

**Audio levels** — clustered on the right-hand punctuation keys:

| Key | Command |
| --- | --- |
| `[` | Volume up |
| `'` | Volume down |
| `;` | Volume zero |
| `]` | Volume −∞ (mute) |
| `⌘⌃W` | Toggle waveform |
| `⌃⌥↑` / `⌃⌥↓` | Bigger / smaller audio in clip appearance |
| `⌃T` | Apply audio cross-fades to aligned clips |

**Multicam**

- `1`–`9` cut/switch to angles 1–9, with `U` `I` `O` `P` as alternates for angles 1–4.
- `⌃⇧←` / `⌃⇧→` select previous / next angle.
- `⇧⌘←` / `⇧⌘→` select previous / next **video** angle.
- `⌥⇧←` / `⌥⇧→` select previous / next **audio** angle.

**Transform, position and timeline**

| Binding | Command |
| --- | --- |
| `,` / `.` | Nudge left / right |
| `⌥↑` / `⌥↓` | Nudge up / down |
| `⌥⇧↑` / `⌥⇧↓` | Nudge up / down (large step) |
| `⌃⌥⌘ ←→↑↓` | Pan left/right, tilt up/down |
| `⌘←` / `⌘→` | Select previous / next item |
| `⌃⌘←` / `⌃⌘→` | Extend previous / next item |
| `⌘↑` / `⌘↓` | Select upper / lower item |
| `⌘⌥↑` | Lift from spine (also `è`) |
| `⌘⌥↓` | Collapse to spine (also `à`) |
| `⌦` | Replace with gap |
| `ò` | Toggle override connections |
| `⇧⌘-` | Decrease thumbnail size |
| `⌃⇧1` | Organize layout |
| `` ⌘` `` | Toggle events library |

**Effects, retiming and color**

| Binding | Command |
| --- | --- |
| `⌘M` | Add default audio effect |
| `⌥R` | Show retime editor |
| `⇧X` | Retime blade speed |
| `⌘R` | Render selection |
| `⇧⌘V` | Paste some attributes |
| `⌥D` | Break apart clip items |
| `⌥T` | Add basic lower third |
| `⌘T` / `⇧Z` | Add basic title |
| `⌘⌃S` | Color board — switch to saturation tab |
| `⇧⌥⌘←` / `⇧⌥⌘→` | Previous / next decision (Cinematic editor) |
| `⌘⌥W` | Insert placeholder |
| `⇧⌘R` | Import XML |
| `⌃1` | Add keyword group 1 |
| `⇧⌘-` | Decrease thumbnail size |

Standard system commands (`⌘C`, `⌘V`, `⌘Z`, `⌘A`, `⌘F`, `⌘D`, `⌘Q`, `⌘W`, `⌘H`, `⌘,`,
`⌘⌫` move to trash) keep their usual meanings. The command set also contains several
commands with **no** key assigned (most Color Board puck nudges, join selection, keyword
editor) — they are present but deliberately left unbound.

---

## Restoring on a new machine

1. Install [Karabiner-Elements](https://karabiner-elements.pqrs.org/),
   [AeroSpace](https://nikitabobko.github.io/AeroSpace/) and Final Cut Pro.
2. Install the Karabiner config with one of the commands in
   [Installing the rules](#installing-the-rules), then enable it in the app.
3. Copy `aerospace.toml` to `~/.config/aerospace/aerospace.toml` and reload
   (`SUPER+⌘ S`, then `esc`).
4. Import `finalcutpro.commandset` from *Final Cut Pro → Commands → Import…*.
5. Install the helper scripts rule 04 depends on:

   ```bash
   cp -R karabiner/script_helpers ~/ && chmod +x ~/script_helpers/*.sh
   ```

6. Fix the machine-specific bits: the `/Users/mattia` path in rule 07 and the
   `/Volumes/vvault` mount in rule 08.
