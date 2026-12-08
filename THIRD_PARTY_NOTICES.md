# Third-party software and models

ScriptReel does not bundle any of the items below. `setup.sh` / `setup.ps1` fetch them, or they download on first use.

| Component | Used for | Licence | Source |
|---|---|---|---|
| three.js 0.160.0 | 3D rendering in the page | MIT | npm `three`, integrity-checked by `setup.sh` |
| mlx-audio 0.6.6 | Running the TTS and STT models on Apple Silicon (MLX) | MIT | PyPI `mlx-audio` |
| Chatterbox TTS (`mlx-community/chatterbox-fp16`) | The voice | MIT (Resemble AI) | Hugging Face |
| Parakeet TDT 0.6B v2 (`mlx-community/parakeet-tdt-0.6b-v2`) | Speech-to-text check and word timings | CC-BY-4.0 (NVIDIA) | Hugging Face |
| chatterbox-tts 0.1.7 | Chatterbox on PyTorch (Windows / Linux / Intel Mac). Includes Resemble's imperceptible Perth audio watermark | MIT (Resemble AI) | PyPI `chatterbox-tts` |
| faster-whisper 1.2.1 + Whisper `small.en` | Speech-to-text check on Windows / Linux | MIT | PyPI / Hugging Face |
| imageio-ffmpeg 0.7.0 (FFmpeg binary) | Encoding, frame extraction and pace on Windows / Linux | BSD-2-Clause (wrapper); FFmpeg under LGPL/GPL | PyPI `imageio-ffmpeg` |
| Apple AVFoundation | MP4 encoding, frame extraction, pitch-preserving time stretch | macOS system framework | built into macOS |
| Google Chrome (headless) | Rendering the frames | Chrome terms | installed by the user |

Attribution: the speech-to-text model is NVIDIA Parakeet TDT 0.6B v2, licensed under CC-BY-4.0.

Videos you make with ScriptReel are yours. The music and sound effects are synthesized from code (`engine/synth.mjs`); no samples are used.
