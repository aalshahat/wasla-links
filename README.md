<div align="center">

<img src="https://wasla-links.vercel.app/api/icon?size=512" width="140" height="140" alt="Wasla Links" />

# Wasla Links · وصلة

### One link shortener. Every platform. Your own API keys.

A bilingual (Arabic 🇪🇬 / English 🇬🇧) link-shortening app for **web and Android**,
built on top of the official APIs of **Cuttly, Bitly, TinyURL and Short.io** —
no account, no tracking, your keys never leave your device.

[![Website](https://img.shields.io/badge/🌐_Live_Demo-wasla--links.vercel.app-FF3B30?style=for-the-badge)](https://wasla-links.vercel.app)
[![Latest Release](https://img.shields.io/github/v/release/aalshahat/wasla-links?style=for-the-badge&color=0B0B0B&label=Android%20APK)](https://github.com/aalshahat/wasla-links/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Vercel](https://img.shields.io/badge/Deployed_on-Vercel-000000?style=for-the-badge&logo=vercel&logoColor=white)](https://wasla-links.vercel.app)
[![PWA](https://img.shields.io/badge/PWA-Installable-5A0FC8?style=for-the-badge&logo=pwa&logoColor=white)](https://wasla-links.vercel.app)

[![Last Commit](https://img.shields.io/github/last-commit/aalshahat/wasla-links?style=flat-square&color=FF3B30)](https://github.com/aalshahat/wasla-links/commits/main)
[![Repo Size](https://img.shields.io/github/repo-size/aalshahat/wasla-links?style=flat-square)](https://github.com/aalshahat/wasla-links)
[![Top Language](https://img.shields.io/github/languages/top/aalshahat/wasla-links?style=flat-square)](https://github.com/aalshahat/wasla-links)
[![Issues](https://img.shields.io/github/issues/aalshahat/wasla-links?style=flat-square)](https://github.com/aalshahat/wasla-links/issues)

**[🌐 Try the web app](https://wasla-links.vercel.app)** ·
**[📱 Download the APK](https://github.com/aalshahat/wasla-links/releases/latest)** ·
**[🐛 Report a bug](https://github.com/aalshahat/wasla-links/issues/new)**

</div>

---

## ✨ Features

| | Feature | Description |
|---|---|---|
| 🔗 | **Four providers** | Cuttly · Bitly · TinyURL · Short.io — switch anytime, each with your own API key |
| 🌍 | **Bilingual** | Full Arabic (RTL) and English (LTR) interfaces on web and Android |
| 📱 | **Native Android app** | Flutter + Dart, five polished screens, QR codes, share sheet |
| 🌐 | **Installable web app** | Same providers in the browser, installable as a PWA |
| 🎨 | **One identity** | Unified icon and dark minimal design across every platform |
| 📊 | **Click statistics** | Live click counts where the provider supports them (Cuttly, Bitly) |
| 🧾 | **Link history** | Search, copy, share and delete — with a provider badge on every link |
| 🔐 | **Private by design** | No sign-up, no analytics — keys and history live only on your device |

## 🚀 Quick Start

### Use it now

1. Open **[wasla-links.vercel.app](https://wasla-links.vercel.app)** or install the **[Android APK](https://github.com/aalshahat/wasla-links/releases/latest)**.
2. Pick a provider and paste **your own API key** (see the table below).
3. Paste a long URL, optionally choose a custom alias, and shorten. Done.

### Run it locally

**Web** — static front-end plus Vercel serverless proxies in `api/`:

```bash
npm i -g vercel
vercel dev
```

**Flutter app:**

```bash
cd app
flutter pub get
flutter run                  # device or emulator
flutter build apk --release  # Android APK
flutter build web            # web build
```

## 🔑 Supported Providers

| Provider | Where to get your key | Custom alias | Click stats |
|---|---|:---:|:---:|
| [**Cuttly**](https://cutt.ly) | Account → *Edit Account* → API Key | ✅ | ✅ |
| [**Bitly**](https://bitly.com) | Settings → *API* → Access Token | ✅ | ✅ |
| [**TinyURL**](https://tinyurl.com) | Token from [api.tinyurl.com](https://api.tinyurl.com) | ✅ | ❌ paid |
| [**Short.io**](https://short.io) | Integrations → API Key + an active domain | ✅ | ❌ |

> **Your keys stay yours.** They are stored locally on your device
> (`localStorage` on web, app storage on Android) and are sent only at
> shortening time — through a tiny allowlisted proxy on this site's own
> domain to work around browser CORS limits. Nothing is stored server-side.

## 🏗️ Architecture

```mermaid
flowchart LR
    subgraph Clients
        W[🌐 Web / PWA]
        A[📱 Flutter Android]
    end
    subgraph Vercel
        P1[api/cuttly]
        P2[api/proxy<br/>allowlisted]
        I[api/icon]
    end
    W --> P1 & P2
    A -->|direct| C
    P1 --> C[Cuttly API]
    P2 --> B[Bitly API]
    P2 --> T[TinyURL API]
    P2 --> S[Short.io API]
```

- **Web:** vanilla HTML/CSS/JS, Arabic RTL + English LTR, PWA installable.
- **Android:** Flutter (Dart), Material 3, local-only storage.
- **Proxies:** stateless Vercel functions with a strict provider/path
  allowlist — they forward your key to the provider and log nothing.
- **CI/CD:** pushes to `main` auto-deploy the web app to Vercel;
  GitHub Actions builds the APK and publishes a Release on version tags.

## 🗂️ Project Structure

```text
wasla-links/
├── index.html              # Web app (bilingual, RTL/LTR)
├── manifest.webmanifest    # PWA manifest
├── sw.js                   # Service worker
├── api/
│   ├── cuttly.js           # Cuttly proxy
│   ├── proxy.js            # Bitly / TinyURL / Short.io proxy
│   └── icon.js             # Unified app icon (web)
├── app/                    # Flutter app (Dart)
│   ├── lib/
│   │   ├── screens/        # Home · Links · Stats · Providers · Settings
│   │   ├── providers/      # One client per shortener API
│   │   ├── services/       # Local state & storage
│   │   └── l10n/           # Arabic / English strings
│   └── android/            # Android config & launcher icon
└── .github/workflows/      # APK build & release automation
```

## 🗺️ Roadmap

- [x] Cuttly web app with CORS proxy
- [x] GitHub + Vercel auto-deploy, PWA install
- [x] Android APK via GitHub Releases
- [x] Flutter rewrite — four providers, unified icon
- [x] Arabic / English on web and Android
- [ ] More providers (Rebrandly, T.LY, …)
- [ ] Signed release keystore & store listing
- [ ] Optional account sync

## 🧰 Built With

![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=flat-square&logo=javascript&logoColor=black)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=flat-square&logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=flat-square&logo=css3&logoColor=white)
![Kotlin](https://img.shields.io/badge/Kotlin-7F52FF?style=flat-square&logo=kotlin&logoColor=white)
![Vercel](https://img.shields.io/badge/Vercel-000000?style=flat-square&logo=vercel&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white)

## 🤝 Contributing

Issues and pull requests are welcome. For a new provider, add a client in
`app/lib/providers/` and a matching allowlist entry in `api/proxy.js`.

---

<div align="center">

An independent front-end built on the providers' official APIs — every user brings their own key.

**[🌐 Website](https://wasla-links.vercel.app)** · **[📱 APK](https://github.com/aalshahat/wasla-links/releases/latest)** · **[🐛 Issues](https://github.com/aalshahat/wasla-links/issues)**

Made with ❤️ in Egypt 🇪🇬

</div>

## 🔐 Security

- Provider API keys belong to each user and are only sent to the provider
  they chose (via the same-origin proxy on web). Signed-in keys sync to
  Firestore under per-user rules (`firestore.rules`) — only the account
  owner can read or write their documents.
- The Firebase web/Android API keys in this repo are public client
  identifiers, not secrets; access is controlled by Firestore rules and
  API-key restrictions in Google Cloud Console.
- Found a vulnerability? Please report it privately via
  [GitHub Security Advisories](https://github.com/aalshahat/wasla-links/security/advisories/new)
  instead of a public issue. See also
  [`/.well-known/security.txt`](https://wasla-links.vercel.app/.well-known/security.txt).
