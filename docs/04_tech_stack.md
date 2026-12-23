# Tech Stack

## Frontend
- **Flutter** (Dart)
- **Riverpod** for state management
- **flutter_localizations** for i18n

## Backend (Future)
- **Appwrite** (self-hosted) — when conversation history sync is needed

## AI (Future)
- **On-device LLM**: `flutter_litert_lm` + Qwen 3 0.6B
- **Fallback**: OpenRouter free model

## Development
- **GitHub** for version control
- **Codespace** for development (2-core)
- **GitHub Actions** for CI/CD

## Hosting
- **Cloudflare Pages** (free tier, unlimited traffic)
- Domain: `monika.pages.dev` (or custom later)

## Testing
- **Flutter Test** for unit tests
- **Widget Test** for UI (later)
- **Integration Test** for conversation engine (later)

## Future: Android App

Once Web version is stable:
- `flutter create --platforms android .`
- Build APK: `flutter build apk --release`
- Publish to Google Play Store (internal testing first)