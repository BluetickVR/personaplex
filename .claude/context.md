# PersonaPlex — Shared Team Context

## Current State (2026-03-02)
- Repository cloned from github.com/NVIDIA/personaplex
- Python venv created with 3.11 (3.14 incompatible with torch<2.5, upper bounds relaxed in pyproject.toml)
- `pip install -e moshi/.` complete — torch 2.10.0, aiohttp 3.13.3, all imports working
- `npm install` complete in `client/` — 407 packages installed
- Frontend builds successfully (`npx vite build` in client/ → dist/)
- No model weights downloaded yet (needs HF_TOKEN)
- pyproject.toml modified: removed upper bounds on safetensors, huggingface-hub, torch, aiohttp for macOS compatibility

## Platform: macOS (Darwin 23.4.0)
- Python 3.11.11 via Homebrew (in .venv)
- Node.js 20.19.4 via nvm
- opus 1.5.2 installed via Homebrew
- No CUDA GPU — must use `--cpu-offload` or remote GPU for inference
- Run server: `source .venv/bin/activate && NO_TORCH_COMPILE=1 SSL_DIR=$(mktemp -d) python -m moshi.server --ssl "$SSL_DIR" --cpu-offload`

## Architecture Deep Dive

### Backend (Python — `moshi/`)
- **server.py** (484 lines): aiohttp WebSocket server at `/api/chat`. Single-session lock. Three async loops: recv_loop (client→server audio), opus_loop (decode→encode→LM step), send_loop (LM output→Opus→client).
- **models/lm.py** (1178 lines): `LMGen` class — core inference engine. `step()` processes one 80ms audio frame, returns text + 8 audio codebook tokens. CUDA graph optimization. Depformer for per-codebook autoregression.
- **models/compression.py**: Mimi codec (SEANet encoder/decoder + SplitResidualVQ). 24kHz, 12.5Hz frame rate, 8 codebooks.
- **models/loaders.py** (365 lines): Downloads from HuggingFace, supports CPU offload via `accelerate`.
- **modules/streaming.py** (631 lines): Streaming state management for incremental inference without full re-encoding.
- **modules/transformer.py**: Transformer with RoPE, 32 layers, 4096 dim, 32 heads.

### Frontend (React/TS — `client/`)
- **Conversation.tsx** (295 lines): Main chat page. WebSocket connection, audio I/O orchestration.
- **Queue.tsx** (217 lines): Setup page — voice selection, text prompt, model params.
- **audio-processor.ts** (186 lines): AudioWorklet for real-time PCM capture/playback at 44.1/48kHz.
- **protocol/encoder.ts** (90 lines): Binary message encoding/decoding (handshake, audio, text, control, metadata, error, ping).
- **decoder/decoderWorker.ts**: Web Worker for Opus→PCM decoding off main thread.

### Protocol (Binary WebSocket)
```
0x00 Handshake  — version + model negotiation
0x01 Audio      — Opus-encoded frames
0x02 Text       — UTF-8 streamed tokens
0x03 Control    — start/endTurn/pause/restart
0x04 Metadata   — JSON payloads
0x05 Error      — error messages
0x06 Ping       — keepalive
```

### Model Details
- LM: 7B params, bf16 (~14GB VRAM), 32k vocab, 3000 token context
- Mimi: ~200M params, 8 codebooks × 2048 cardinality
- 16 pre-packaged voices (8 natural, 8 variety)
- HuggingFace repo: `nvidia/personaplex-7b-v1`

## Key Dependencies
- Python: torch 2.2-2.4, aiohttp, safetensors, huggingface-hub, einops, sentencepiece, sounddevice, sphn
- System: libopus-dev
- Node: React 18.3, Vite 5.2, Tailwind + DaisyUI, opus-recorder, ws
- Docker: CUDA 12.4.1 base image, UV package manager

## Risks & Gotchas
1. No GPU on this Mac — inference testing requires remote machine or Docker w/ GPU
2. torch.compile disabled (breaks weight_norm) — set `NO_TORCH_COMPILE=1`
3. Single concurrent session — no multi-user support
4. No auth on WebSocket server — wide open
5. Voice switching requires new WebSocket connection
6. Client .env.local points to `moshi.chat` — needs updating for local dev

## Decision Log
| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-03-02 | Project cloned and team initialized | User request |
| 2026-03-02 | Python 3.11 (not 3.14) | torch <2.5 not available for 3.14; relaxed pyproject.toml upper bounds |
| 2026-03-02 | Relaxed pyproject.toml dep bounds | macOS has newer torch/aiohttp/safetensors/hf-hub; pinned upper limits too strict |
