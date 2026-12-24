# LICENSIA

**A universal Creative Commons and legal awareness platform for web and Android.**

## Introduction

Creators, students, developers, and businesses share and reuse content every day, such as images, music, code, articles, and videos. Many of them don't understand licenses. They don't know what they may reuse, what attribution is required, or what the legal consequences of getting it wrong are.

LICENSIA makes licensing and basic legal rights easy to understand. It is a web and Android application. It helps anyone choose the right Creative Commons license, check how a work may be used, and learn the legal basics of copyright in plain language.

## Problem

- Creative Commons and other licenses are confusing to non-lawyers.
- Creators don't know how to protect their work or share it on their own terms.
- Users reuse content without proper attribution and may infringe copyright by accident.
- Legal awareness material is scattered, jargon-heavy, and rarely localized.

## Vision

A world where everyone can create, share, and reuse content confidently and legally.

## Core Features

| Area | Feature |
|------|---------|
| License Chooser | A guided questionnaire (commercial use? remixing allowed? attribution?) that recommends a CC license (CC BY, BY-SA, BY-NC, BY-ND, BY-NC-SA, BY-NC-ND, CC0). |
| License Explainer | Plain-language summaries and icons for each license, with a side-by-side comparison. |
| Reuse Checker | Paste a work's URL or license name to see what you can and can't do with it. |
| Attribution Generator | Create a correct TASL attribution (Title, Author, Source, License) to copy or embed. |
| Legal Awareness Hub | Short lessons and quizzes on copyright, fair use, public domain, and plagiarism. |
| Myth Busters | Quick answers to common copyright misconceptions. |
| Creator Toolkit | Generate a license badge, embed code, and a license notice for your work. |
| Multilingual and Accessible | Multiple languages, a screen-reader-friendly UI, and a low-bandwidth mode. |
| Offline Mode (Android) | Access guides and the license chooser without a connection. |

> LICENSIA offers educational information, not legal advice. For specific legal matters, consult a qualified professional.

## Target Users

- Students and educators
- Artists, photographers, writers, musicians, and developers
- Bloggers, YouTubers, and small businesses
- Open-source and open-education communities

## Proposed Tech Stack

- **Web:** React / Next.js, TypeScript, Tailwind CSS
- **Android:** Kotlin with Jetpack Compose (or Flutter / React Native for a shared codebase)
- **Backend:** Node.js (NestJS) or Python (FastAPI), PostgreSQL
- **Auth and storage:** Firebase or Supabase
- **i18n:** Translatable content files for all learning material

## Roadmap

1. **Phase 1 – MVP:** License Chooser, License Explainer, Attribution Generator (web).
2. **Phase 2:** Android app, Reuse Checker, user accounts, saved licenses.
3. **Phase 3:** Legal Awareness Hub, quizzes, multilingual support.
4. **Phase 4:** Browser extension, public API, community contributions.

## Impact

LICENSIA reduces accidental infringement and helps creators share their work on their own terms. It also supports open knowledge and builds legal awareness among everyday internet users.

---
*Project status: concept / planning.*
