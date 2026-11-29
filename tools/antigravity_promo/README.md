# CC Pocket — Antigravity X Promo Video Pipeline

Reproducible 60-second (1920×1080, 30fps) English announcement video pipeline for CC Pocket's Google Antigravity (`agy acp`) & Swarm support, targeted at Flutter developers.

## Pipeline Steps

1. **Record real native iOS Simulator (60fps, 1206×2622) & macOS Metal (30fps, 1920×1140) footage** from the standalone mock-backed Flutter promo harness (`apps/mobile/tool/antigravity_promo_app.dart` — never drives live `agy`):
   ```bash
   node tools/antigravity_promo/record_native.mjs ios
   node tools/antigravity_promo/record_native.mjs macos
   ```
   *(A legacy Flutter Web / Playwright recorder is also kept in `record.mjs`.)*

2. **Generate English male narration (`gemini-2.5-flash-preview-tts` / `Charon`) & BGM (`lyria-002`)** via Vertex AI into `tools/antigravity_promo/audio/`:
   ```bash
   node tools/antigravity_promo/generate_audio.mjs all
   ```

3. **Build `manifest.json` & render `final_x_promo.mp4`** with `kasaneru`:
   ```bash
   node tools/antigravity_promo/build.mjs
   node /Users/kotahayashi/Workspace/kasaneru/bin/kasaneru.mjs check tools/antigravity_promo/manifest.json
   node /Users/kotahayashi/Workspace/kasaneru/bin/kasaneru.mjs render tools/antigravity_promo/manifest.json \
     -o tools/antigravity_promo/final_x_promo.mp4 --crf 17 --concurrency 2
   ```
