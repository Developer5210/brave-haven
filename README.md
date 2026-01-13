# Brave Haven

Brave Haven is a stealth-first personal safety and emotional insightC Analysis mobile app built to help users privately document experiences, understand communication patterns, and trigger discreet safety actions when needed. It is designed to look harmless on the surface while protecting sensitive features behind secure access.

---

## Why Brave Haven exists

Many users cannot openly install or use a “safety app” without risk. Brave Haven focuses on:
- **Discretion**: the app can appear like a normal notes app to anyone else.
- **Private logging**: users can journal (text or voice) to capture what’s happening.
- **Clarity through patterns**: AI helps highlight emotional trends and concerning communication patterns.
- **Fast safety actions**: trusted contacts, SOS workflows, and voice-triggered actions (wake/safe word) are designed for urgent situations.

Brave Haven is meant to feel like a calm, supportive guide—helping users make sense of difficult interactions without overwhelming them with technical analytics.

---

## Who it’s for

Brave Haven is designed for individuals who may be experiencing:
- emotionally exhausting relationships,
- controlling or manipulative communication,
- escalating conflict patterns,
- or situations where discreet documentation and quick alerts could matter.

It can also be used more generally for private journaling and emotional reflection.

---

## Core product principles

### 1) Stealth-first experience
Brave Haven uses a dual-layer approach:
- **Decoy layer**: looks like a simple notes app.
- **Protected layer**: unlocks Brave Haven’s real features via secure access (PIN-based in your described design).

Common stealth behaviors include returning to the decoy experience when the app is backgrounded so protected screens don’t remain visible.

### 2) Offline-first reliability
User entries are stored locally first (SQLite), so journaling works even without internet. Sync to the cloud (Firestore) happens later through a controlled sync flow.

### 3) Human-readable insights
AI analysis can produce numeric signals internally, but the user-facing goal is to convert results into **plain-language, supportive insights** (no charts/percentages for normal users).

---

## Key features

### A) Profiles (person-based organization)
Brave Haven organizes logging and analysis around “profiles” (e.g., a partner, ex, family member). This keeps journaling, patterns, and history grouped by person.

### B) Journaling and AI-assisted reflection
Users can add entries in two main ways:
- **Text entries** (typed journals / chat-style messages)
- **Voice entries** (recorded, transcribed, then analyzed)

The assistant responds with supportive, human-friendly guidance and can reference patterns over time.

### C) AI analysis (4-model pipeline + custom flags)
The AI service analyzes content using four model families:
- **Sentiment**
- **Tone**
- **Emotion**
- **Toxicity**

Additionally, users can define:
- **Custom red flags** (concerning behaviors/phrases)
- **Custom green flags** (healthy/supportive behaviors/phrases)

These custom flags are included in analysis requests so the system can reflect the user’s personal context.

### D) Pattern and trend awareness (over time)
Beyond single messages, Brave Haven aims to identify repeated trends such as:
- “rising anger over the week”
- “recurring dismissiveness”
- “increasing negativity”
- “repeated controlling language”

### E) Trusted contacts and emergency workflows
The app includes trusted contacts so alerts and updates can be sent when needed. Your environment also includes Twilio configuration variables (suggesting SMS/WhatsApp alert capability may be part of the broader system).

### F) Wake word / safe word trigger (voice-activated actions)
A major safety concept is a user-defined word/phrase that can trigger actions such as:
- sending SOS alerts,
- starting evidence recording,
- sharing location,
- notifying trusted contacts.

(Exact actions depend on the configuration and what is enabled in the build.)

### G) Evidence and incident history
Brave Haven stores event history and related artifacts (e.g., recordings, timestamps, context) so the user can review what happened later.

---

## High-level architecture

### Client (Flutter)
The Flutter app follows a layered approach:
- **Presentation layer**: chat UI, message bubbles, recorder widgets, etc.
- **Domain layer**: use cases (send text, send voice, load conversation, summaries)
- **Data layer**: local SQLite storage, remote calls via Firebase Functions, Firestore sync

State management is handled via **Cubit** (as per your architecture notes).

### Local storage (SQLite)
Entries are stored locally with metadata such as:
- message id
- sender (user/AI)
- content
- timestamps
- sync status

This supports fast UI and offline use.

### Cloud sync (Firestore)
A sync module uploads unsynced entries to Firestore in batches and marks them as synced locally after success.

### Middleware (Firebase Functions)
Firebase callable functions are used as a secure bridge between the app and the AI service:
- **Text analysis callable**: receives text + custom flags, forwards to AI endpoint, returns result.
- **Audio analysis callable**: receives base64 audio, converts to a consistent WAV format server-side (via ffmpeg), forwards to AI endpoint, returns result.

This keeps AI endpoints off the client and centralizes preprocessing and access control.

### AI service (Google Cloud Run / FastAPI)
AI is hosted as a microservice on Cloud Run and is called by Firebase Functions. It supports:
- **text analysis**
- **voice analysis** (transcription + analysis)

> Important consistency note: Some earlier drafts/diagrams may mention OpenAI (ChatGPT/Whisper). The implementation described here is based on your current setup: transformer-based models hosted on Cloud Run, and server-side audio transcription inside that service (plus audio conversion handled by Firebase Functions).

---

## AI analysis and outputs

### Current internal scoring
You described that model outputs are normalized to a numeric range (e.g., -1 to +1) and interpreted as:
- negative → red/concerning direction
- positive → green/healthy direction
- near-neutral (e.g., around -0.10 to +0.10) → neutral

### Desired user-facing output
Your client wants the AI to respond in **plain English**, like a supportive guide, for example:
- “This message sounds manipulative.”
- “This week shows more anger than usual.”
- “There are a few concerning patterns appearing repeatedly.”

Instead of presenting raw numeric scores, the product direction is:
- keep numeric analysis internally for consistency and trend detection,
- convert it into warm, human-readable summaries for the user.

---

## Technology stack

### Mobile
- Flutter (front end)
- Local storage: SQLite
- State management: Cubit (Bloc)

### Backend / Cloud
- Firebase (authentication, Firestore, callable functions)
- Firebase Functions (Python) as middleware
- Google Cloud Run (FastAPI) hosting AI inference + voice analysis

### AI/ML
- Four separate analysis model families (sentiment, tone, emotion, toxicity)
- Custom red/green flag matching (user-defined)
- Voice pipeline: app records → base64 → Firebase Function converts → AI service transcribes → analysis

---

## Interfaces and data flow

### Text analysis flow
1. User types an entry in Flutter.
2. App stores entry in SQLite.
3. App calls Firebase callable function for analysis (includes custom flags).
4. Firebase Function calls Cloud Run `/analyze/text`.
5. AI service returns analysis.
6. App stores the AI response and shows it in the UI.

### Voice analysis flow
1. User records audio in Flutter.
2. App encodes audio to base64.
3. App calls Firebase callable function for audio analysis.
4. Firebase Function converts audio into a consistent WAV format (mono, 16k).
5. Firebase Function sends audio to Cloud Run `/analyze/voice`.
6. AI service transcribes + analyzes.
7. App stores transcription and AI response; UI shows a voice entry + transcript + guidance.

---

## Security and privacy notes (product intent)

Brave Haven is built around “minimize risk” design:
- hidden/protected feature access,
- decoy surface experience,
- local-first storage to reduce dependency on network,
- backend calls routed via Firebase Functions instead of exposing AI endpoints directly.

Exact security posture depends on final auth rules, device hardening, and deployment configuration.

---

## Safety disclaimer

Brave Haven is a support and documentation tool. It is not a substitute for emergency services. If someone is in immediate danger, local emergency services should be contacted.

---

## Current direction and next steps

Based on your client’s direction, the highest-priority product change is:
- **Transform AI outputs into human-readable, warm, supportive language** (no numeric dashboards for normal users),
while keeping the internal scoring and trend detection as the engine behind the scenes.

---

## Ownership and development summary

Brave Haven is developed with:
- Flutter (mobile UI)
- Firebase (backend + data sync + callable middleware)
- Google Cloud Run (AI inference service)
- 4 AI/ML model families for text/voice emotional and safety-related insight
- Custom user-defined red/green flags to personalize detection
