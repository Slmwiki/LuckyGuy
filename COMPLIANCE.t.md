# EU data principles in the data itself

Notizbuch is not another note-taking app but an architecture that embeds European data-protection principles into the data itself, rather than relying on settings or contractual promises. This page maps each principle named in the Prototype Fund application to the mechanism that carries it and says where that mechanism stands today.

This is an architectural approach in the spirit of these laws, not a legal certification and not legal advice.

## The map

| Principle | Mechanism in Notizbuch | Where it stands |
| --- | --- | --- |
| Data portability (GDPR Art. 20; Data Act) | Data lives in one self-contained HTML file and in `.t.md` / `.t.json` files that open in any editor or browser, without a server, an account or the original tools. Structure, links and metadata travel inside the file, in the tail. | In the repository now: every file here is such a file; format described in `docs/spec/SPEC-T-FORMATS-v0.t.md`, packages in `PACK.t.md`. |
| Data protection by design (GDPR Art. 25) | Offline-first, no server dependency, no cloud account. Packets and examples carry no personal data. Access layers separate owner data (NBW), the log (LOG), the system core (SYS) and private data (♡). | Format and rules in the repository now (`ATOM.t.md`); the notebook application in the repository now as clone4 beta (`notebook/`): one HTML file, runs offline, loads nothing from the network. |
| Erasure (GDPR Art. 17) | Deletion markers in the history; cryptographic erasure: data is encrypted, and destroying the key makes it unreadable. | Draft (AES-256-GCM, PBKDF2-HMAC-SHA256 600,000 iterations, external holder keys); implementation and tests are milestone 1. |
| Integrity and traceability | Every record carries a version, a checksum `chk` and the previous checksum `prev`; history is append-only; corrections are new records that link to the old one. | In the repository now: `sha256sum -c SHA256SUMS` and `python3 tools/tmd.py check` (branch `tools`) verify every file. |
| Ownership and data sovereignty | Content belongs to the person who writes it, the log to the system, the core to the open-source project. | In the repository now: `ATOM.t.md`, section "Who owns what". |
| Transparency of AI-made content (AI Act Art. 50) | Every part carries its origin: HU human, HY human and AI together, AI machine. Machine entries are marked ‡. | In the repository now: copyright block in `ATOM.t.md`, schema `copyright-atom.schema.json`, ‡ marks in `JRN-GRANT.t.md`. |
| Human oversight of AI | AI writes drafts and proposals; a person approves every commit. | Practised in this repository: machine work is marked ‡ and nothing is published without the author's decision. In the notebook: milestone 3 (rule-following of models, switchable ♡ layer). |
| Text and data mining reservation (DSM Directive (EU) 2019/790, Art. 4) | A machine-readable TDM field in the copyright block of each entry. | In the repository now: `ATOM.t.md`, field `TDM`. |
| Freedom from vendor lock-in | Open formats, open licences, Python standard library only, no Google dependency; a FOSS Android build. | Licences and tools in the repository now; Android APK via HTML2APK is milestone 2. |

## How to check it yourself

1. Download the repository raw (`git clone`), not as rendered pages.
2. `sha256sum -c SHA256SUMS`: every file arrived whole.
3. Open any `.t.md` file in a plain text editor: the last line is the tail with version, checksum, origin and licence.
4. Read `JRN-GRANT.t.md`: every step of the application, dated, machine entries marked ‡.

## Related

`README.t.md` · `ATOM.t.md` · `docs/spec/SPEC-T-FORMATS-v0.t.md` · `ORIGIN.t.md` · `JRN-GRANT.t.md`
<!--{"d2": ["README", "ATOM", "SPEC-T-FORMATS-v0", "ORIGIN", "JRN-GRANT"], "d3": ["compliance", "eu-law", "en"], "T": {"owner": "AL", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "EU data principles in the data itself", "src": "HY", "ver": 3, "mod": "20261208185416000", "chk": "sha256:84BC3D118E5EF674", "edited_by": "SLM", "prev": "sha256:036E97750A690625"}}-->
