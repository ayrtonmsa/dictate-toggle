#!/usr/bin/env bash
set -e

echo "Installing dependencies..."

sudo apt update

sudo apt install -y \
    ffmpeg \
    python3-venv \
    python3-pip \
    pipewire-audio \
    libnotify-bin \
    xclip \
    alsa-utils

echo "Creating Python environment..."

python3 -m venv ~/.local/share/dictate-toggle/venv

~/.local/share/dictate-toggle/venv/bin/pip install \
    faster-whisper \
    argostranslate

echo "Dependencies installed."
