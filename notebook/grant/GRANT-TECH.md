{"id": "GRANT-TECH", "title": "Application: technical implementation", "tags": ["grant"], "links": ["PROJECT"]}
---
# Application: technical implementation

_Submitted text of the Prototype Fund application «NotizBuch – a personal data architecture built on EU law» (Jahrgang 03: Innovation), published as submitted. Repository: https://codeberg.org/LuckyGuy/NotizBuch_

- Runtime: single-file HTML application; embedded data, UI and logic; no server dependency.
- Data model: packet Id(a;b;c+tail), comprising key, three body fields and extensible metadata. Unknown fields must survive parsing and serialization.
- Integrity: SHA-256 over canonical content; core-controlled versioning, timestamps and signatures; numbered, checksummed revisions.
- History: append-only event log; deletion markers; auditable state transitions; immutable, balanced transaction records.
- Cryptography (draft): AES-256-GCM with authenticated id and version; PBKDF2-HMAC-SHA256 (600,000 iterations) for key derivation and holder-key wrapping; recovery codes. External key storage; optional future key server. Cryptographic erasure through key destruction.
- Access layers: NBW (owner data), LOG (event log), SYS (system core), ♡ (private data). AI writes drafts to NBW and submits proposals; human approval is required for commits.
- Notizbuch Core 3.0: Taker module for filesystem integration, including Obsidian-compatible folders. Metadata, links and revision history travel with documents in the packet tail; source files remain accessible.
- Interoperability: llms.txt, JSON packet exchange and script-controlled gateway; schema validation and rejection reports on import.
- Extensibility: tail-based metadata schema; backward-compatible .md and .json serialization.