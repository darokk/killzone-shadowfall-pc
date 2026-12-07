# Killzone Shadow Fall, native Steam Deck build (experimental)

A native SteamOS/Linux build of the Killzone Shadow Fall PC port: the game runs without Proton,
on the Deck's own Vulkan driver (RADV). It is built for the Deck's Zen 2 CPU and does not start on
CPUs without AVX2.

**Status:** the build starts, passes its CPU check and the Vulkan test on a Steam Deck. It has
**not been played through on the Deck yet**: expect problems and report them with the log.

No game files are included. You need your own dump of the game, **version 01.81** (CUSA00190
tested; CUSA00191, CUSA00002 and CUSA00085 accepted untested), the folder holding `eboot.bin`.

## Install

1. Desktop Mode: unpack the archive anywhere in your home folder, for example
   `~/Games/KillzoneShadowFall`.
2. Copy your dump to the Deck (internal storage or SD card).
3. Run `kzsf.sh` (double-click, or `./kzsf.sh` in a terminal). In the launcher choose the dump's
   folder and press **PLAY** once to check that it starts.
4. For Game Mode, in Steam: *Games → Add a Non-Steam Game*, browse to `kzsf.sh`, then in the
   shortcut's *Properties* set the launch options to `--play`. Do not force a Proton version on it.

## Settings

Everything the Windows launcher offers is in `kzsf.sh` (Desktop Mode), and most of it in the
in-game menu (**R3 + L2**). The performance defaults are the Windows ones: the two-stage GPU
pipeline, writes without GPU readbacks and the faster locks.

Deck-specific behaviour:

- With 8 hardware threads or fewer, the game's ordinary threads run at a slightly lower priority
  (nice 2) than the threads that feed the GPU, which are the port's bottleneck. `GOW3_GUEST_NICE=0`
  in the launch options turns it off, `GOW3_THREAD_PRIORITIES=0` turns off all priority changes.
- The launcher does not update itself on Linux (its updates are the Windows releases).

Lower render resolutions (Graphics → Render resolution, or the upscaler quality modes) trade
sharpness for frame rate; they are off by default.

## Logs

Each run writes its logs to `user/logs/`. With a crash or a problem, send the newest folder.
