# CC Pocket — Antigravity X Promo Video Pipeline

Reproducible 60-second (1920×1080, 30fps) English announcement video pipeline for CC Pocket's Google Antigravity (`agy acp`) & Swarm support, targeted at Flutter developers.

## Pipeline Steps

1. **Build the standalone Flutter Web promo harness** (uses shipping CC Pocket widgets backed by deterministic English mock fixtures — never drives live `agy`):
   ```bash
   cd apps/mobile && flutter build web --release \
     -t tool/antigravity_promo_app.dart \
     -o ../../tools/antigravity_promo/web_build
   ```

2. **Record real Flutter Web footage** into `tools/antigravity_promo/raw/`:
   ```bash
   node tools/antigravity_promo/record.mjs probe  # verify coordinates
   node tools/antigravity_promo/record.mjs all
   ```

3. **Generate English male narration (`gemini-2.5-flash-preview-tts` / `Charon`) & BGM (`lyria-002`)** via Vertex AI into `tools/antigravity_promo/audio/`:
   ```bash
   node tools/antigravity_promo/generate_audio.mjs all
   ```

4. **Build `manifest.json` & render `final_x_promo.mp4`** with `kasaneru`:
   ```bash
   node tools/antigravity_promo/build.mjs
   node /Users/kotahayashi/Workspace/kasaneru/bin/kasaneru.mjs check tools/antigravity_promo/manifest.json
   node /Users/kotahayashi/Workspace/kasaneru/bin/kasaneru.mjs render tools/antigravity_promo/manifest.json \
     -o tools/antigravity_promo/final_x_promo.mp4 --crf 17 --concurrency 2
   ```
