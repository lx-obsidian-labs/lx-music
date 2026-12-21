# LX Music — Product Requirements Specification

**Status:** Initial source-informed product baseline  
**Product owner:** LX Obsidian Labs

## 1. Vision

LX Music is intended to support music discovery and independent creators through a listener experience, local playback and a creator submission workflow. The long-term streaming and creator-platform vision is broader than the current device-local implementation.

## 2. Users

- **Listener:** discovers tracks, searches music and plays available audio.
- **Creator/artist:** creates an artist identity and submits audio with descriptive metadata and a rights declaration.
- **Operator/moderator:** future role requiring explicit permissions, moderation tools and audit records; not established as a production service.

## 3. Source-observed capability baseline

- Local account registration and login.
- Listener/artist account selection.
- Discover/search and feed presentation.
- Local playback and queue controls.
- Device audio library access.
- Audio submission form and local file validation.
- Artist profile, likes, follows, comments, playlists, listening history and notifications represented in application/database code.

The exact completeness and user-visible behavior of every listed area still requires end-to-end tests.

## 4. Product requirements for a future service

A production platform must define:
- Secure account lifecycle, recovery, session management and account deletion.
- Hosted media ingestion, storage, transcoding, delivery and playback authorization.
- Creator identity and rights verification.
- Copyright complaints, takedown, counter-notice and repeat-infringer policy.
- Content moderation and reporting.
- Abuse prevention, rate limits and audit trails.
- Privacy, retention, export and deletion.
- Licensing, royalties, payouts, territories and commercial terms before monetization.
- Accessibility, performance and device compatibility.

## 5. Non-goals of the current prototype

The current implementation does not establish:
- Hosted streaming or a remote music catalogue.
- Cross-device account synchronization.
- Independent copyright or malware verification.
- Creator payouts, royalty accounting or subscription billing.
- Production-grade multi-user social networking.
- A public moderation console or legal takedown workflow.

## 6. Acceptance criteria

- Registration rejects malformed required fields and duplicate identifiers.
- Login and logout restore and clear the local session as expected.
- Users can browse and search locally available track records.
- Supported local audio files play, pause, seek and move through the queue.
- Upload validation rejects missing metadata, missing rights declaration and unsupported/oversized files.
- Local persistence survives app restart.
- User-facing errors are clear and do not expose secrets or raw internal exceptions.
- Privacy, rights and account deletion behavior is documented before production.
