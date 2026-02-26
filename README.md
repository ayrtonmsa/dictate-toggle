# Dictate Toggle

Fast, private voice dictation for Linux.

Features:

- Local transcription
- No cloud
- No subscription
- Works offline
- Clipboard integration

Install:

`./install.sh`

Usage:

- Default shortcut: `<Ctrl><Alt>space`
- Press once to start recording, press again to stop and transcribe.
- The transcribed text is copied to clipboard.
- Extra shortcuts:
  - `pt-BR -> en`: `<Ctrl><Alt>e`
  - `en -> pt-BR`: `<Ctrl><Alt>p`

Change shortcut:

`dictate-toggle-set-shortcut --dictate "<Ctrl><Alt>h"`
`dictate-toggle-set-shortcut --pt-to-en "<Ctrl><Alt>e"`
`dictate-toggle-set-shortcut --en-to-pt "<Ctrl><Alt>p"`

Change all three at once:

`dictate-toggle-set-shortcut --all "<Ctrl><Alt>space" "<Ctrl><Alt>e" "<Ctrl><Alt>p"`

Choose language and model (persistent):

`dictate-toggle-set-language-model "pt-BR" "small"`

Supported language inputs:

- `en` (English)
- `pt-BR` (Portuguese, transcribed as `pt`)

Examples:

- English + faster model: `dictate-toggle-set-language-model "en" "base.en"`
- Portuguese + better quality: `dictate-toggle-set-language-model "pt-BR" "small"`
- English + better quality: `dictate-toggle-set-language-model "en" "small.en"`

One-off override (without saving config):

`dictate-toggle --language pt-BR --model small`

Action-based one-off modes:

- Normal dictation: `dictate-toggle --action dictate`
- Speak Portuguese, output English: `dictate-toggle --action pt-to-en`
- Speak English, output Portuguese: `dictate-toggle --action en-to-pt`

List available models:

`dictate-toggle --list-models`

Common models:

- `tiny`, `tiny.en`
- `base`, `base.en`
- `small`, `small.en`
- `medium`, `medium.en`
- `large-v1`, `large-v2`, `large-v3`, `large`
- `distil-large-v2`, `distil-large-v3`

My opinion:
- `small.en` is the best model for English
- `tiny` is the fast model for Portuguese
- `small` is the best model for Portuguese

Translation note:
- `pt-BR -> en` uses Whisper native translation.
- `en -> pt-BR` uses Argos Translate (offline). Install an `en -> pt` Argos package for this direction.
- Install the offline package with:
  - `dictate-toggle-install-translation en pt`
- If your configured model is `*.en`, `pt->en` now auto-switches to the equivalent multilingual model (`base.en -> base`, `small.en -> small`, etc.).

How to use translation properly:

1) Install and prepare translation:
- `./install.sh`
- `dictate-toggle-install-translation en pt`

2) Set a good multilingual model (recommended for pt->en quality):
- `dictate-toggle-set-language-model "pt-BR" "small"`

3) Use dedicated translation shortcuts:
- `pt-BR -> en`: press the `pt->en` shortcut (default `<Ctrl><Alt>e`) once to start, press again to stop.
- `en -> pt-BR`: press the `en->pt` shortcut (default `<Ctrl><Alt>p`) once to start, press again to stop.
- Result is copied to clipboard automatically.

4) Optional: test from terminal before using shortcuts:
- `dictate-toggle --action pt-to-en`
- `dictate-toggle --action en-to-pt`

Troubleshooting:
- If `en->pt` says Argos package is missing, run: `dictate-toggle-install-translation en pt`
- If `pt->en` output is poor, use `small` or `medium` (multilingual), speak clearly, and avoid too much background noise.
- Check current shortcuts with: `dictate-toggle --show-shortcuts`

Contact:
- linkedin: https://www.linkedin.com/in/ayrton-maradona/

Buy me a coffee as BR?
- pix: d49540f7-78f1-4897-ab78-5c502860ab9d
