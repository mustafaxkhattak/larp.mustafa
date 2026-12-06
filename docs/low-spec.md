# Low-Spec Profile (8 GiB / 6 GB VRAM class)

GTA VI's console budgets are constants, not sizes read from the PC: a Series S
title asks for a 7,776 MB stream pool, which a 6 GB laptop card cannot hold.
Without a smaller budget the driver moves the excess to system RAM, frames take
seconds, and the device is eventually removed.

The layer's **low-spec profile** replaces those console-sized defaults with
budgets that fit a small PC. It is automatic and needs no `options.ini` edit.

## What it changes

| Budget | Normal | Low spec |
|---|---|---|
| Stream budget (`stream_budget = default`) | the title's 7,776 MB (Series S) | a quarter of the card, clamped to 1,024–3,072 MB (1,536 MB on a 6 GB card) |
| Texture detail (`texture_detail = default`) | the title's own choice (0 levels down) | 2 levels down |
| DirectStorage workers | one per logical processor | at most 6 |
| Pipeline-compilation workers up to 16 GiB of RAM | 4 | 3 |
| Pipeline hold-at-menu workers | one per logical processor, up to the memory cap | same cap (3 up to 16 GiB) |

A stream budget or texture detail you set yourself always wins. The profile
only fills in values left at `default`.

## How it decides

The profile is on automatically when either is true:

- the PC has **16 GiB of RAM or less** (a 16 GiB PC reports about 15.4 GiB), or
- the high-performance graphics adapter has **6 GB of video memory or less**.

Override it in a shell that starts `larp.exe` directly:

```bat
set LARP_LOW_SPEC=1
```

or turn it off on a PC that meets the thresholds:

```bat
set LARP_LOW_SPEC=0
```

`series-s.cmd` and `series-x.cmd` go through `bin\launch.ps1`, which clears
every `LARP_*` variable before starting; add the variable there (or use the
launcher below) if you need to force it.

`LARP_LOW_SPEC_TEXTURE_DROP=0..2` changes the default texture drop without
leaving the profile.

## Launching

Use `series-s.cmd`, or copy
[`launchers/6-Play-Low-Spec.bat`](launchers/6-Play-Low-Spec.bat) beside
`series-s.cmd` and run that. The launcher sets the profile explicitly, skips the
intro, and keeps the pipeline workers at 3.

Do **not** set `LARP_PRELOAD_THREADS=high`: on a 16 GiB PC that raises the
compilation workers to about 12, each costing roughly 0.5 GB, and the run can
run out of memory before the menu appears. The low-spec launcher leaves the
automatic cap in place (or sets `3` explicitly).

## Settings that help most

In the `F10` menu (or `data\<title id>\settings.ini`):

- **Upscaler:** DLSS/FSR **Performance** at 1080p.
- **Frame Generation:** **Off** or **2x** on a 6 GB card; 4x adds little when
  the card is already full.
- **Texture Detail:** leave at `default` (the profile picks 2 levels down) or
  set it explicitly.
- **Ray Tracing:** off, and the untested ray-tracing rows at `default`.

Also:

- Set `Larp\bin\larp.exe` to **High Performance** in Windows *Settings >
  System > Display > Graphics* on a hybrid laptop, so the dedicated GPU is
  used.
- On NVIDIA, run `larp.exe nv-profile --mb 1024` once as Administrator for a
  6 GB card (the shader heap must fit beside the game's memory).
- Close browsers, overlays, and other games before launching.

## Cost

Three compilation workers take longer to make the first-run pipeline set than
twelve. The low-spec profile therefore **caps the menu hold at 60 s**
(`LARP_PIPELINE_HOLD_MAX_S`): the title gets its input after that and the rest
of the set is made in the background while you play, with the pipeline a draw
asks for jumping the queue. Workers run at normal priority during the hold on
low-spec, then drop below normal. Set `LARP_PIPELINE_HOLD_MAX_S=0` to wait for
the whole set (the old behaviour), or a larger value for a longer head start.
Set `LARP_PIPELINE_PRIORITY=normal` to keep the workers at normal priority
after the hold too, so the cache finishes warming during a session; it costs
some frame pacing. Later runs load the cache. A bigger stream budget is not
better on a small card: it only moves the same textures from the heaps to
system memory and the PCIe bus.
