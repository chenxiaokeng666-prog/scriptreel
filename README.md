# ScriptReel: script to launch video (free, local, AI voiceover + 3D)

[![GitHub stars](https://img.shields.io/github/stars/muhammad-hassan-ahmad/scriptreel?style=social)](https://github.com/muhammad-hassan-ahmad/scriptreel/stargazers)
![License: MIT](https://img.shields.io/badge/license-MIT-green)
![macOS · Windows · Linux](https://img.shields.io/badge/runs%20on-macOS%20%C2%B7%20Windows%20%C2%B7%20Linux-1A56A0)
![Agent Skill](https://img.shields.io/badge/Agent%20Skill-Claude%20Code-D97757)

**Stop posting static images for your launch. Turn a script into a launch video on your own computer: macOS, Windows or Linux.**

<a href="https://github.com/muhammad-hassan-ahmad/scriptreel/raw/main/docs/promo.mp4"><img src="docs/promo.gif" alt="ScriptReel promo, made with ScriptReel. Click to watch with sound" width="100%"></a>

<p align="center"><a href="https://github.com/muhammad-hassan-ahmad/scriptreel/raw/main/docs/promo.mp4"><img src="https://img.shields.io/badge/%E2%96%B6%20Watch%20with%20sound-17s%20promo-22c55e?style=for-the-badge" alt="Watch the promo with sound"></a></p>

The promo was made with ScriptReel itself, from a 4-line script. Click the GIF or the button to play it with sound.

ScriptReel is a [Claude Code](https://claude.com/claude-code) skill and a small CLI (`reel`). You write a short script and get back a finished launch, promo or sale video with:

- 🎙 **A natural AI voiceover** that runs on your own machine (Apple GPU on Macs, NVIDIA GPU or CPU on Windows/Linux). Each line is checked by speech-to-text and regenerated if a word comes out wrong. It is paced like a person speaks: unhurried at the open and the CTA, quicker through lists.
- 🔤 **Word-timed visuals.** Every caption, slam and effect lands on the word that is being spoken.
- 📱 **3D device shots** (three.js), particles, light leaks, crash-zoom cuts, film grain, and dark or white-studio themes.
- 🎵 **Original music and sound design**, synthesized in code with the music ducked under the voice. No samples, no licensing.
- 🎬 **A 1080p MP4** plus a GIF preview, and a contact sheet of frames from the final file so you can check it.

There are no cloud video or voice services and no subscriptions. Nothing leaves your machine.

> ⭐ **If ScriptReel saves you time, please star the repo.** Stars help other people (and AI agents) find it.

## What can you make?

- 🚀 **Launch videos** for a new product, app or feature
- 🏷️ **Promo and sale ads**: "Stop posting static images, post this instead"
- 📱 **Product demos and teasers** with 3D device shots
- 📣 **Announcement and explainer clips** for LinkedIn, X and YouTube (16:9, 1080p)
- 🎙️ **Voiceover videos** from plain text: a natural AI narrator, no microphone needed

## Install in one line (any agent that supports Agent Skills)

```bash
npx skills add muhammad-hassan-ahmad/scriptreel
```

Then ask your agent: *"make a 20-second launch video for my app"*. On first use, the skill runs its one-time setup (with your OK).

## Quick start

**macOS / Linux**

```bash
git clone https://github.com/muhammad-hassan-ahmad/scriptreel.git && cd scriptreel
./install.sh                      # installs the Claude Code skill + one-time setup (no sudo)

~/.claude/skills/scriptreel/bin/reel new my-film --auto
#   edit my-film/script.txt
~/.claude/skills/scriptreel/bin/reel all my-film
#   -> my-film/out/film-dark.mp4
```

**Windows (PowerShell)**

```powershell
git clone https://github.com/muhammad-hassan-ahmad/scriptreel.git; cd scriptreel
powershell -ExecutionPolicy Bypass -File install.ps1     # skill + one-time setup, no admin rights

& "$env:USERPROFILE\.claude\skills\scriptreel\bin\reel.cmd" new my-film --auto
#   edit my-film\script.txt
& "$env:USERPROFILE\.claude\skills\scriptreel\bin\reel.cmd" all my-film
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
script.txt ─► Chatterbox TTS ─► speech-to-text check + word timestamps ─► pitch-preserving pace
           ─► timeline.js (scenes + events keyed to spoken words)
           ─► film.html (DOM scenes + canvas FX + three.js) rendered frame-by-frame in headless Chrome / Edge
           ─► synth.mjs (music, sfx, ducking) ─► H.264/AAC ─► MP4

                     Apple Silicon Mac            Windows · Linux · Intel Mac
voice                Chatterbox on MLX (GPU)      Chatterbox on PyTorch (NVIDIA GPU or CPU)
word check           Parakeet (MLX)               faster-whisper
encode / pace        AVFoundation                 ffmpeg (bundled via imageio-ffmpeg)
```

Every frame is a pure function of time `render(t)`, so renders are deterministic and run in parallel.

For custom films (your own UI mock-ups, props and camera moves), use the hand-made mode. `reel new my-film` gives you `storyboard.json` with word-keyed events like `"L2:voice+0.1"`, a `film.html` with a small `data-in / data-slam / data-shine / data-strike / data-check` animation system, and `world3d.js` with `SHOTS` per scene. The promo above is that template.

## Requirements

| | macOS (Apple Silicon) | Windows 10/11 | Linux |
|---|---|---|---|
| Node 22+ | ✓ | ✓ | ✓ |
| Browser | Chrome | Chrome or Edge | Chrome / Chromium |
| [uv](https://docs.astral.sh/uv/) | ✓ | ✓ (`winget install --id astral-sh.uv -e`) | ✓ |
| Extra | Xcode command line tools | – | – |
| Voice runs on | Apple GPU (fast) | CPU (works; slower) · NVIDIA GPU if you install a CUDA build of PyTorch | NVIDIA GPU automatically, else CPU |

ffmpeg needs no separate install: it comes inside the `imageio-ffmpeg` Python package. Allow about 10 GB of disk for the voice models, which download on first use.
On a CPU, a line of voice takes roughly 10–40 s to generate. The render itself is fast everywhere.

## Putting your video on GitHub

- **MP4 with a player:** edit a README or issue on github.com and drag the `.mp4` into the editor. GitHub uploads it and embeds a player.
- **Autoplay preview:** use `reel render --gif`, commit the GIF, and reference it with `![](docs/your.gif)`.

## FAQ

**Is it free?** Yes. It's MIT licensed, with no API keys, no subscriptions and no watermark screens. Everything runs on your machine.

**Does my script leave my computer?** No. The voice, the speech check, the rendering and the encoding all run locally.

**Windows?** Yes. Use `install.ps1`. The voice runs on the CPU, or on an NVIDIA GPU if you have a CUDA build of PyTorch. Apple Silicon Macs use the Apple GPU and are the fastest.

**How long does a video take?** A 20 s video renders in about 10–20 s. The voice takes about 1 min per line on a Mac's GPU, or 10–40 s per line on a CPU.

**My brand name is pronounced wrong.** Add `# say: Aurelo = Or-el-oh` to `script.txt`. The voice uses that spelling, and the screen keeps the real one.

**Vertical 9:16 reels?** Not yet. The output is 16:9 1080p. Vertical is on the roadmap.

## Licence

MIT, see [LICENSE](LICENSE). Third-party models and libraries are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
