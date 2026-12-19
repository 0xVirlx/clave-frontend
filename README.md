# Clave

A custom frontend for the T3 Code desktop app: the model and effort picker you
can reach without opening a dialog, the context window in the composer where you
actually look, a structural layer that replaces shadows with rules, and an OLED
theme to go with it.

![Clave on a thread: the project and the machine in the sidebar, the conversation, and the context meter in the composer](assets/clave-thread.png)

Built from T3 Code `v0.1.17-nightly.20261214.6235` with the picker redesign by
[@Deepusleepy](https://github.com/Deepusleepy/t3code/tree/feat/model-picker-redesign),
then changed by [0xVirlx](https://github.com/0xVirlx). MIT, same as upstream.
Not affiliated with, endorsed by, or supported by T3 Tools, Inc.

## Read this first

> A custom frontend has full access to your T3 Code desktop app. It can read your
> conversations and projects, use your connected environments and run commands with
> your permissions. This one is unofficial, and every update can change its code.
> Only install it if you trust the source.

## Requirements

- T3 Code desktop, Nightly channel, `0.1.17-nightly.20261214.6235` or a newer
  nightly. It was built against that tag and has not been tested against others.
- Linux, macOS or Windows. The frontend is web files; the desktop app decides
  what it may do.

## Install

```sh
curl -fsSL -o clave.zip https://github.com/0xVirlx/clave-frontend/releases/latest/download/clave-frontend-dist.zip
sha256sum clave.zip   # compare with SHA256SUMS below
mkdir -p ~/.local/share/clave-frontend
unzip -q clave.zip -d ~/.local/share/clave-frontend
```

The archive holds the contents of the folder, not the folder, so `index.html`
ends up directly inside `~/.local/share/clave-frontend`.

Then, in T3 Code: **View → Use Custom Frontend… → Browse…**, pick
`~/.local/share/clave-frontend`, and choose **Trust and Use**. The window
reloads. To go back: **View → Restore Bundled Frontend**.

The Linux desktop app hides its menu bar: tap **Alt** to reveal it.

### Theme

`theme.json` is Pitch, the OLED theme these screenshots were taken with:

```sh
t3 theme set theme.json --id pitch
```

Without it the frontend still works and uses whatever theme you have. The
structural layer (rules, radii, tabular numbers, the context meter) does not
depend on the theme.

## What it changes

**In the composer.** The model picker opens as a list inside the composer with
`Ctrl+1…4`, and each row carries its own effort levels, so choosing a model and
choosing how hard it thinks are one gesture instead of two. Permissions are a
slider in the same place, with their tone visible and able to stay open.

![The picker in the composer: providers, models, the effort slider for the chosen one, and permissions](assets/clave-picker.png)

**Context, in view.** `ctx ▬▬▬▬ 71%` sits in the composer footer, left of the
controls.

![The composer footer: context bar and percentage beside the model](assets/clave-context.png)

A 3px rule fills as the conversation eats the window, the percentage is
tabular so it does not jump, and the auto-compaction threshold is marked with a
1px tick on the track. Hovering prints used tokens, window size and threshold.
None of these numbers are new: the same `ContextWindowSnapshot` feeds the thread
details panel, so there is one source of truth and it is now visible where you
decide whether to keep going.

**Ctrl+Enter stays put.** Outside macOS `mod` *is* Control, so the stock
`mod+enter` binding meant "send and go to the next thread" and quietly moved you
somewhere else when you reached for the chord that queues a message. Here the
chord keeps you in the thread: while a turn runs it queues (or steers, depending
on your follow-up setting), and when nothing runs it sends in place. The
`composer.sendAndNextThread` command is still there, bound to the same keys on
macOS and available to rebind anywhere.

**Speed, in view.** `tok/s 42` sits beside the context meter and shares its
rail: the same 32×3 hairline, with a filled curve riding on it while the turn
runs and staying there when it finishes, so the shape of the last turn is still
readable. The meter samples the text being written — reasoning as well as
answers — on a 200 ms clock, so the curve rises and dips with the writing and a
pause reads as a dip; the figure is an estimate at four characters to the token
and carries a tilde. When a provider reports its output count like a stream, the
exact figure wins, without the tilde. A provider that reports once per message,
as Pi does, arrives in batches: its counts inform the turn's speed so far, and
during a tool call or another quiet stretch, when no text is moving, the meter
reads that running average instead of freezing or repeating the last turn's
average. Where there is neither, it reads the last finished turn from its token
count and its wall time, which is an average and says so. Nothing is invented:
with no measurement to stand on the meter stays away, and it forgets the last
number when you change threads.

The estimate reaches the context rail too, as a translucent stretch past the
solid fill, so the window visibly fills while a turn runs. The printed
percentage stays the server's own count; only the rail looks ahead.

**Every role, checked.** The theme is JSON, so nothing type-checks it: a role left
out, or a foreground authored as if it sat on its own fill, disappears. That is
how the draft pen came to be drawn in black on black. `claveTheme.test.ts` now
fails if a role is missing or if warning, error and update foregrounds fall under
3:1 against the canvas.

**Structure.** Radii drop to 2px on buttons, inputs, menus, popovers, bubbles and
code blocks. Overlays separate with a 1px hairline instead of a shadow. Threads,
the sidebar and the chat header are not divided by rules: they separate the way
T3 Code always has, with spacing and the row's own surface. Focus is a
1px outline, not a glow. Icons keep a 1.5px stroke, numbers stay tabular, and
scrollbars thin to a hairline. Colors are not touched here: they belong to the
theme.

**Kept from upstream on purpose.** The sidebar row still shows the machine
(`environment:wide`) and the provider logo (`agents`) on the second line, because
knowing which box and which model a thread is on matters more than the tidier
two-line row. The right panel keeps `Local checkout`, branch, `Commit`,
`Changes`, project scripts and the terminal drawer.

## Files

```
install.sh                     copy the bundle into ~/.local/share/clave-frontend
theme.json                     Pitch: OLED dark theme, 60 roles, violet accent, CSS layer
patches/clave-changes.patch    our diff on top of the picker redesign
SOURCE.md                      how this build was produced, step by step
NOTICE.md                      attribution and trademark note
LICENSE                        MIT, from T3 Code
```

## Checksums

```
SHA256SUMS                     in every release, next to the archive
```

## Removing it

```sh
bash install.sh --uninstall     # or: rm -rf ~/.local/share/clave-frontend
```

Switch to **View → Restore Bundled Frontend** first, or T3 Code keeps pointing at
a folder that is gone and shows a blank window until you do.

## Credit

T3 Code is MIT, © T3 Tools Inc. The inline model and effort picker is the work of
[@Deepusleepy](https://github.com/Deepusleepy/t3code). Everything else here, good
or bad, is ours.

Mirror: `git.voidlan.cc/vicio/clave-frontend`, kept in step with this repository.
