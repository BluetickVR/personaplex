# PersonaPlex — Project Instructions

## What This Is
PersonaPlex is NVIDIA's real-time, full-duplex speech-to-speech conversational AI model. It enables persona control through text role prompts and audio voice conditioning. Based on the Moshi architecture (7B parameter LM + Mimi audio codec).

## Architecture Summary
- **Backend**: Python (aiohttp WebSocket server) at `moshi/` — ML inference, audio codec, streaming
- **Frontend**: React + TypeScript (Vite) at `client/` — Web Audio API, Opus encoding, real-time UI
- **Protocol**: Custom binary WebSocket (0x00-0x06 message types) over HTTPS
- **Model**: 7B param LM + Mimi codec from HuggingFace (`nvidia/personaplex-7b-v1`)

## Key Constraints
- **Single concurrent session** per server instance (async lock in ServerState)
- **GPU required**: ~14GB VRAM minimum (bf16), or use `--cpu-offload`
- **System dep**: `libopus-dev` (macOS: `brew install opus`)
- **HF_TOKEN**: Required — must accept model license at huggingface.co/nvidia/personaplex-7b-v1
- **Torch version**: 2.2.0–2.4.x (2.5+ breaks things). `NO_TORCH_COMPILE=1` recommended.

## Project Structure
```
personaplex/
├── moshi/                  # Python backend (26 files)
│   ├── moshi/server.py     # WebSocket server (port 8998)
│   ├── moshi/offline.py    # Batch inference CLI
│   ├── moshi/models/lm.py  # 7B LM + LMGen (1178 lines, core)
│   ├── moshi/models/compression.py  # Mimi audio codec
│   ├── moshi/models/loaders.py      # Model loading + CPU offload
│   ├── moshi/modules/      # Transformer, streaming, conv, RoPE
│   └── moshi/utils/        # Sampling, logging, connection
├── client/                 # React frontend (42 files)
│   ├── src/pages/Queue/    # Setup page (voice/text prompt selection)
│   ├── src/pages/Conversation/  # Live chat UI
│   ├── src/protocol/       # Binary WebSocket encoder/decoder
│   ├── src/audio-processor.ts   # Web Audio worklet
│   └── src/decoder/        # Opus decoder web worker
├── Dockerfile              # Python backend (CUDA 12.4.1)
├── docker-compose.yaml     # GPU-enabled single service
└── .claude/                # Agent definitions and context
```

## Commands
```bash
# Install backend
pip install moshi/.

# Run server (local, temporary SSL)
SSL_DIR=$(mktemp -d); python -m moshi.server --ssl "$SSL_DIR"

# Run frontend dev
cd client && npm install && npm run dev

# Offline eval
python -m moshi.offline --voice-prompt "NATF2.pt" --input-wav "assets/test/input_assistant.wav" --output-wav "output.wav"

# Docker
docker-compose up --build
```

## Coding Standards
- Python: Type hints, async/await patterns, PyTorch tensor operations
- TypeScript: Strict mode, React hooks, functional components
- Audio: Always Opus-encoded over WebSocket, PCM internally
- Never commit model weights or HF tokens
- Keep streaming state management intact — CUDA graphs depend on consistent state shapes

## Known TODOs
- `client/src/protocol/encoder.ts` — "TODO: log this and don't throw"
- `client/src/pages/Conversation/hooks/useUserAudio.ts` — "TODO: Fix any type for recorder"
- `moshi/moshi/modules/transformer.py` — "TODO: estimation will not work great with FSDP"
- `client/src/pages/Queue/api/validators.ts` — "TODO: add more statuses"

## Team
This project is managed by a Claude Code agent team. See `.claude/agents/` for agent definitions and `.claude/context.md` for shared project context.
