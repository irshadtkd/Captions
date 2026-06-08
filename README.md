# AI YouTube Title Generator (iOS)

SwiftUI app for **YouTube vloggers** — upload a video and get **10 catchy video title options** plus **trending hashtags**.

## Features

- Upload video (Photo Library or Files) — MP4, MOV, AVI up to 200 MB / 90 seconds
- Languages: English, Malayalam, Tamil, Hindi (titles in selected language)
- **10 headline-style YouTube titles** optimized for CTR (not subtitles or transcript lines)
- **20 English hashtags** (trending + niche)
- Content classification for accuracy (vlog, Islamic, music, etc.)
- **Gemini (AI Studio)** or **Groq** free tier + optional **WhisperKit** on-device STT

## Setup

1. Open `captions.xcodeproj` in Xcode 16+
2. Set your **Development Team** under Signing
3. Add free API keys in **Settings** ([AI Studio](https://aistudio.google.com/apikey) / [Groq](https://console.groq.com/keys))
4. Run on iPhone or Simulator (iOS 17+)

## ChatTube.io — can you implement it?

[ChatTube](https://chattube.io/) is a **different product**: chat with **YouTube URLs** (summaries, Q&A, transcripts) via browser extension and paid credits. It does **not** generate upload titles from local video files.

| ChatTube | This app |
|----------|----------|
| Paste YouTube link | Upload video file |
| Chat / summarize video | Generate 10 title options |
| Needs YouTube transcript API | Uses on-device frames + audio + AI |
| Subscription service | Your own free API keys |

**You can add ChatTube-like features later** (optional roadmap):

- Paste YouTube URL → fetch captions via YouTube Data API → generate titles
- “Ask about my video” chat using Gemini (your existing pipeline)

That requires new screens, YouTube API compliance, and backend or API keys — not a copy of ChatTube’s service.

## Privacy

Video/audio is sent only to the AI provider you choose. API keys are stored in UserDefaults on device.
