#!/bin/bash
set -ex

# Log everything
exec > /var/log/personaplex-setup.log 2>&1

echo "=== PersonaPlex GPU Setup ==="
echo "Starting at $(date)"

# Install system deps
apt-get update && apt-get install -y libopus-dev git

# Clone repo
cd /home/ubuntu
git clone https://github.com/NVIDIA/personaplex.git
cd personaplex

# Create venv with system python (DL AMI has Python 3.10+)
python3 -m venv .venv --system-site-packages
source .venv/bin/activate

# Relax dependency bounds and install
sed -i 's/"safetensors >= 0.4.0, < 0.5"/"safetensors >= 0.4.0"/' moshi/pyproject.toml
sed -i 's/"huggingface-hub >= 0.24, < 0.25"/"huggingface-hub >= 0.24"/' moshi/pyproject.toml
sed -i 's/"torch >= 2.2.0, < 2.5"/"torch >= 2.2.0"/' moshi/pyproject.toml
sed -i 's/"aiohttp>=3.10.5, <3.11"/"aiohttp>=3.10.5"/' moshi/pyproject.toml
pip install -e moshi/.

# Fix torch.load for voice prompts (map_location)
sed -i 's/state = torch.load(path)/state = torch.load(path, map_location=self.lm_model.device)/' moshi/moshi/models/lm.py

# Build frontend
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs
cd client && npm install && npx vite build && cd ..

# Set HF token and start server
export HF_TOKEN=${HF_TOKEN:?"Set HF_TOKEN environment variable before running"}
export NO_TORCH_COMPILE=1

echo "=== Starting PersonaPlex server ==="
SSL_DIR=$(mktemp -d)
nohup .venv/bin/python -m moshi.server \
  --ssl "$SSL_DIR" \
  --device cuda \
  --static /home/ubuntu/personaplex/client/dist \
  --host 0.0.0.0 \
  > /var/log/personaplex-server.log 2>&1 &

echo "Server PID: $!"
echo "Setup complete at $(date)"
