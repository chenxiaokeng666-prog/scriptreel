# ScriptReel

**Stop posting static images for your launch. Turn a script into a launch video, on your Mac.**

![ScriptReel promo, made with ScriptReel](docs/promo.gif)

▶ Full-quality promo (17 s, 1080p, with sound): [`docs/promo.mp4`](docs/promo.mp4). It was made with this tool from a 4-line script.

ScriptReel is a [Claude Code](https://claude.com/claude-code) skill and a small CLI (`reel`). You write a short script and get back a finished launch, promo or sale video with:

- 🎙 **A natural AI voiceover** that runs on your Mac's GPU. Each line is checked by speech-to-text and regenerated if a word comes out wrong. It is paced like a person speaks: unhurried at the open and the CTA, quicker through lists.
- 🔤 **Word-timed visuals.** Every caption, slam and effect lands on the word that is being spoken.
- 📱 **3D device shots** (three.js), particles, light leaks, crash-zoom cuts, film grain, and dark or white-studio themes.
- 🎵 **Original music and sound design**, synthesized in code with the music ducked under the voice. No samples, no licensing.
- 🎬 **A 1080p MP4** plus a GIF preview, and a contact sheet of frames from the final file so you can check it.

There are no cloud video or voice services and no subscriptions. Nothing leaves your machine.

## Quick start

```bash
git clone https://github.com/muhammad-hassan-ahmad/scriptreel.git && cd scriptreel
./install.sh                      # installs the Claude Code skill + one-time setup (no sudo)

~/.claude/skills/scriptreel/bin/reel new my-film --auto
#   edit my-film/script.txt
~/.claude/skills/scriptreel/bin/reel all my-film
#   -> my-film/out/film-dark.mp4
```

Or just ask Claude Code: *"make a 20-second launch video for my app, here's what it does…"*. The skill writes the script, renders the film, and checks the frames.

## The script is the whole input

```text
# brand: Aurelo Band
# cta: Try it free →
# device: phone            # phone | watch | none
# theme: dark              # dark | light (white studio)
# say: Aurelo = Or-el-oh      # pronunciation for unusual names
L0 | hook | Tired of boring product posts? Stop scrolling.
L1 | slow | Meet *Aurelo Band*.
L2 | line | It tracks your *focus*, your *sleep*, and your *energy*, all day.
L3 | line | Set it up in *seconds*, and it learns *your* rhythm.
L4 | slow | Aurelo Band. Try it free today.
```

| style | what you get |
|---|---|
| `hook` | Punch sentences slam on screen, each recorded as its own take. Sentences that start with "No / Stop / Don't…" get a red strike. |
| `slow` | The reveal: music drop, flash, 3D device, big title. The last line becomes the wordmark plus CTA end card. |
| `line` | Kinetic captions, with each word appearing as it is spoken, next to a rotating 3D device. |
| `list` | Like `line`, at natural speed (good for feature lists and acronyms). |

`*stars*` highlight words and add a sound hit.

## Commands

```
reel new <dir> [--auto]     new film (auto: script-only; default: hand-made promo template to customise)
reel voice <dir>            local AI voice -> vo/*.wav + words.json
reel timeline <dir>         word timings -> timeline.js
reel stills <dir>           a few frames + contact sheet, to check the look fast
reel audio <dir>            music + sfx + voice mix -> mix.wav
reel render <dir> [--theme light|dark] [--gif] [--bitrate 6000000]
reel all <dir>              everything above, in order
reel doctor                 check the toolchain
```

## How it works

```
script.txt ─► Chatterbox TTS (MLX, GPU) ─► Parakeet STT check + word timestamps ─► pace (AVAudioUnitTimePitch)
           ─► timeline.js (scenes + events keyed to spoken words)
           ─► film.html (DOM scenes + canvas FX + three.js) rendered frame-by-frame in headless Chrome
           ─► synth.mjs (music, sfx, ducking) ─► AVFoundation H.264/AAC ─► MP4
```

Every frame is a pure function of time `render(t)`, so renders are deterministic and run in parallel.

For custom films (your own UI mock-ups, props and camera moves), use the hand-made mode. `reel new my-film` gives you `storyboard.json` with word-keyed events like `"L2:voice+0.1"`, a `film.html` with a small `data-in / data-slam / data-shine / data-strike / data-check` animation system, and `world3d.js` with `SHOTS` per scene. The promo above is that template.

## Requirements

- macOS on Apple Silicon. MLX runs the voice, and AVFoundation does the encoding.
- Node 22+, Google Chrome, Xcode command line tools (`xcode-select --install`), and [uv](https://docs.astral.sh/uv/).
- About 10 GB of disk for the voice models, downloaded on first use.

## Putting your video on GitHub

- **MP4 with a player:** edit a README or issue on github.com and drag the `.mp4` into the editor. GitHub uploads it and embeds a player.
- **Autoplay preview:** use `reel render --gif`, commit the GIF, and reference it with `![](docs/your.gif)`.

## Licence

MIT, see [LICENSE](LICENSE). Third-party models and libraries are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
