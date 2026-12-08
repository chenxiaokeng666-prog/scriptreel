# Third-party software and models

ScriptReel does not bundle any of the items below. `setup.sh` fetches them, or they download on first use.

| Component | Used for | Licence | Source |
|---|---|---|---|
| three.js 0.160.0 | 3D rendering in the page | MIT | npm `three`, integrity-checked by `setup.sh` |
| mlx-audio 0.6.6 | Running the TTS and STT models on Apple Silicon (MLX) | MIT | PyPI `mlx-audio` |
| Chatterbox TTS (`mlx-community/chatterbox-fp16`) | The voice | MIT (Resemble AI) | Hugging Face |
| Parakeet TDT 0.6B v2 (`mlx-community/parakeet-tdt-0.6b-v2`) | Speech-to-text check and word timings | CC-BY-4.0 (NVIDIA) | Hugging Face |
| Apple AVFoundation | MP4 encoding, frame extraction, pitch-preserving time stretch | macOS system framework | built into macOS |
| Google Chrome (headless) | Rendering the frames | Chrome terms | installed by the user |

Attribution: the speech-to-text model is NVIDIA Parakeet TDT 0.6B v2, licensed under CC-BY-4.0.

Videos you make with ScriptReel are yours. The music and sound effects are synthesized from code (`engine/synth.mjs`); no samples are used.
