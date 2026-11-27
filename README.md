# Kira Chat! — Open Source Mobile AI Assistant Repository (v4 Clean & Optimized)

Kira Chat! is a sleek, modern, open-source Android AI Assistant designed for low-end, mid-range, and flagship smartphones.

Pre-configured out of the box with the Human Lymphatic System Knowledge Base, Kilo AI Base Engine, native Add Files (RAG) document indexing, and Live Basic Internet Access (google.com / DuckDuckGo fallback).

## Key Features & Optimizations
1. Pre-Installed Kilo AI Base Engine: Works immediately upon installation.
2. Add Files (Native Mobile RAG): Attach .pdf, .txt, .md, .json, and .csv documents with smart sliding-window chunking.
3. Live Web Access (google.com / Web Gateway): One-tap toggle for real-time web search.
4. Low-End Phone Optimizations: Cloud API & Kilo Engine ~120MB RAM, Offline GGUF ~480MB RAM.
5. Modern Sleek UI: Dark theme (#12121C), animated transitions, clipboard copy, source attribution chips, and quick prompt cards.
6. Persistent Settings: Web access, AI mode, and custom API keys automatically saved to device storage.

## Compilation Guide
```bash
flutter pub get
flutter build apk --release --split-per-abi
```

APKs output to `build/app/outputs/flutter-apk/`:
- `app-armeabi-v7a-release.apk` (For 32-bit low-end phones)
- `app-arm64-v8a-release.apk` (For 64-bit modern phones)
