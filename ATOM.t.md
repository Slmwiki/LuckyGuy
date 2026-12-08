# Atomic packet

## Who owns what

Your notes are yours: the content of a notebook (NBW) belongs to the person who writes it, together with the notebook file itself – to keep, copy, move or delete. The log (LOG) is written by the system and stays inside the same file. The system – core, format, protocol and scripts – is the project's work and is open source (FOSS): anyone may use, study, change and share it under the licences already decided: SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, TAIL MIT, CONTENT CC-BY-4.0 (see `ORIGIN.t.md`). The notebook application states its licences in its own `README.md` (folder `notebook/` of the branch `main`): the same parts and, in addition, TAIL MIT (the tail of a record). Copyright on the project's work stays with the author (A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy)), copyright on a user's notes stays with that user.

Everything in SlmWiki, down to running the project itself, is laid out as one atomic packet:

```
Id(a;b;c+t)
```

- **Id** is the key (the trunk): the name the packet is bound to.
- **a; b; c** are the three values of the body.
- **t** is the tail: it describes the content and carries a configuration, either a script configuration or a format extension (for example, the agreement on markers).

Counted as values, the same packet is `1h(2;3;4+t)`: the trunk h (the anchor) is value 1, the body holds values 2, 3 and 4, and the tail t rides on value 4. The four values are the four vertices of a tetrahedron. See `GLOSSARY.t.md`, "Values of the packet".

## The lowest level

```
ESP32(SCRIPT; PROTOKOL; FORMAT + TAIL)
```

- **SCRIPT** is the minimal handler that lets you work with the format under the protocol.
- **PROTOKOL** is the agreed fields, the format check, and the advice to the script to read from the end, where what matters most to the machine is kept.
- **FORMAT** is three fields with a key.
- **TAIL** is a script configuration or a format extension.

The atomic packet is the smallest structure; it cannot be split further. It does not compress further either: only the HTML wrapping of the tail and the spaces can be removed. The atom is divisible, but that divisibility is opened through configurations in the tail.

Even the minimal script has a configuration field in the tail, so one script is tuned to different tasks. Sensors do not know the time: the ESP32 gateway sets the time mark and passes the packet on. Higher up, on a Raspberry Pi, packets are processed and documents build up around them in layers.

## The same structure in core entries

| Part | FORMAT | ESP32 example |
| --- | --- | --- |
| Id | a | ESP32 |
| a | d1 | SCRIPT |
| b | d2 | PROTOKOL |
| c | d3 | FORMAT |
| t | T | TAIL |

A document holds the same packet: the body in Markdown, the tail in the last line, `<!--{"d2":[…],"d3":[…],"T":{…}}-->`. The tail is copied together with the text, so the object's properties are not lost in transfer. The checksum `T.chk` checks that the object arrived whole (integrity, not the author's signature; see `ZIGBEE.t.md`). The tail of this file is an example.

## Purpose and where it applies

The atomic packet gives every level one language, from a sensor and an ESP32 gateway up to the notebook. An example is a smart home: many IoT devices work with one format and one protocol, and connecting them happens naturally because they all speak the same language.

‡ Expert assessment. The conclusion holds if all devices implement this format and protocol. Then the main part of connection friction goes away: syntactic compatibility. Any device parses and checks any other device's packet without converters, and unknown tail keys are not lost. A common format alone does not solve:

- the meaning of fields: what a value means and in which units (a shared vocabulary is needed; in the core, VOCABULARY plays this role);
- trust at pairing: authentication and device rights;
- device discovery on the network;
- compatibility with existing standards (Matter, MQTT, Zigbee): this needs an adapter gateway.

Wording for the application: if all devices implement one format and protocol, connection happens naturally at the level of syntax. A single packet removes the syntactic barrier between devices and gives a base on which the vocabulary and the protocol solve the rest.

**Benefits for machines when going up from ESP32 to Raspberry Pi**

- Reading from the end, index face first: selection by key, links and tags without parsing the content (PROTOCOL, FORMAT).
- Minimal structure: the packet does not compress or split further; divisibility is opened through configurations (‡ the examples in this file take 66–121 bytes).
- One script for different tasks: behaviour is set by a configuration in the tail, not by new firmware.
- Unknown keys are kept: no level has to understand another level's keys, and nothing is lost (FORMAT).
- Dialects on the same banks: a text form on the ESP32, JSON and .t.md on the Pi, the four fields shared (FORMAT).
- Time mark at the gateway: the sensor needs no clock, and event keys sort by time (FORMAT).
- Append only, merge by time: packets that arrive late take their place, nothing is overwritten (PROTOCOL).
- Versions and forks: a new version points to the previous one; the machine sees a fork by itself (FORMAT).
- Checksum: the Pi checks that the object arrived whole (Card 1; ‡ the sums of the journal files match on recomputation).
- Strict import and event log: a wrong packet is marked • and goes to LOG; nothing is silently corrected (PROTOCOL).
- Rights by layers: a device and a model write only to NBW, the core changes only through a proposal, ♡ is not given to a machine (PROTOCOL).
- Layers like an onion: on the Pi the atom is wrapped in .t.md, then in a .t.json package with its sources and their sha256, while the atom itself does not change (Card 4; see `PACK.t.md`).
- Slices for a role: the Pi hands another machine a slice with the build time and the source versions (PROTOCOL).
- One format for human and machine: the document is read by eye, the tail is checked by a parser (Card 4).
- Gateway resilience: 20–30 sensors at once without overload in synthetic tests.

Not found in the project materials, owner confirmation needed: what exactly is implemented on the Raspberry Pi; the figures of the gateway tests.

## Synthetic test

‡ Simulation, not a measurement on hardware. There is no physical ESP32, and the Espressif QEMU emulator does not emulate the Wi-Fi radio, so the gateway and the air are modelled as discrete events. Scripts and full tables: `synth-esp32/` (run `python3 run_tests.py`, 5 runs per configuration).

The model of an average ESP32 is taken from the datasheet (ESP32 Series Datasheet v5.3, ESP-IDF v5.4.2): 2 LX6 cores up to 240 MHz, 520 KB SRAM, Wi-Fi 802.11 b/g/n. Sensors send to the gateway over ESP-NOW (1 Mbit/s by default, body up to 250 B). 50 sensors cannot connect through SoftAP: the ESP32 limit is 15 stations, 10 by default. Gateway queue of 6 packets (as in the ESP-IDF example), Wi-Fi buffers of 32. The CPU cost of processing is not in the datasheet; it is an assumption in two profiles, fast and slow.

Scenario: 50 sensors start within a 2 ms window, each immediately sends 10 packets `Id(a;b;c+t)` of 66–121 B, then 1–20 packets per second. The gateway checks the format, puts a time mark into the tail and forwards to the Raspberry Pi.

‡ Simulation results:

- Air capacity (estimate from 802.11 timings): at 1 Mbit/s the channel carries about 510 packets per second, so the ceiling is 50 sensors at 10 packets per second. At 6 and 24 Mbit/s, about 2700 and 4700.
- Simultaneous start: 500 packets cross the air in about 1.25 s at 1 Mbit/s and 0.13 s at 24 Mbit/s. If the gateway forwards to the Pi by wire (Ethernet), losses are at most 1.2 % and only from retries in the air, and the gateway queue holds 1 packet at a time.
- If the gateway forwards over Wi-Fi into the same air, it shares the channel equally with 50 sensors and gets about 1/51 of the air. The 6-packet queue overflows; 77–82 % of the start burst is lost.
- Memory on a fixed channel: a queue of 6 → 1024 packets (1.5 → 256 KB) cuts losses from 43 % to 0.2 % at 1 packet per second, but the median delay grows to 1 s. At 10 packets per second the air is overloaded and losses stay at 75 % with any queue.
- CPU: the fast and the slow profile give the same losses; the processor is not the bottleneck.
- Packets of about 1 KB, 20–30 sensors, 1 packet per second: forwarding by wire, losses are at most 0.1 %, which agrees with the gateway's resilience at 20–30 sensors. Forwarding into the same air, 18–45 %.

Conclusion: the limit is set by the air's capacity, not by the gateway's memory. Memory only smooths the start burst at the cost of delay and does not help under sustained overload.

‡ What this means for the gateway: raise the ESP-NOW rate from 1 to 6–24 Mbit/s; take forwarding to the Pi out of the shared air (Ethernet or UART), and if it is Wi-Fi, send in batches (losses 36 → 13 % at 5 packets per second); a gateway queue of 64 packets (16 KB); a random start delay on the sensor.

‡ The model is optimistic about the air: all devices hear each other, there is no interference, no neighbouring networks and no beacons. The figures must be confirmed by a measurement on hardware.

## Vocabulary

| Term | What it is |
| --- | --- |
| Packet (atomic packet) | `Id(a;b;c+t)`: a key and three values, the last one with a tail. The smallest structure; it is not split or compressed further. |
| Hexagon | The unfolding of a document. A hexagon on screen standing on a vertex is a rigid frame of four triangles: the top triangle, a rectangle split by a diagonal into two, and the bottom triangle. |
| Trunk | The top vertex of the hexagon. The binding, key Id: an ID, a time or an author. |
| Body | The rectangle in the middle of the hexagon. It has four supports: a packet with four values. |
| Tail | The bottom vertex and the bottom triangle, where the tail usually goes. It describes the content of the document it is attached to and carries the configuration. In the copyright, the tail is the authorship. |
| Diagonal | 1) The screen diagonal. 2) The working diagonal under the finger of the working hand. 3) In the hexagon, the line that splits the middle rectangle into two triangles. |
| Tetrahedron | The level where we worked with tetrahedra in volume, stretching them onto a projection, a flat screen. A square split into 4 parts is the same tetrahedron on a plane. |
| 金符人·✶ (jīn fú rén) | The author, A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy), nickname "Lucky Guy": "the one who brings the gold standard". Source: the summary table svod.html (SlmWiki, 12.04.2024). |
| 金标准·✶ (jīn biāozhǔn) | The author's historical name: a pseudonym given to the author by language models (Chinese LLMs); literally "gold standard". The historical base: it never changes, and checks for backward compatibility are made against it. The count of authorship now starts from SOLOMON ✶; the name is not part of the COPYRIGHT block. Source: svod.html. |
| SCRIPT, PROTOCOL, FORMAT, TAIL | See "The lowest level". |

‡ Which of the two diagonals of the rectangle to draw (from which corner) is not stated in the description.

## Atomic copyright

‡ Updated 3 Dec 2026 (the author's decision): the project's own values are SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, CONTENT CC-BY-4.0; their place is `ORIGIN.t.md`. The schema `copyright-atom.schema.json` checks the form, not the values: the keys SCRIPT, PROTOCOL, FORMAT, CONTENT and T are required, TDM is optional, a value is any SPDX identifier or `proprietary`, `T.origin` is any non-empty string (the author of this atom). The current form of the block is in `docs/spec/SPEC-T-FORMATS-v0.t.md`, section 3.3. The block and the rules below (FORMAT CC-BY-4.0, `T.origin` the constant SOLOMON) are the previous dialect `fmt: 1`: read, not written.

The atomic copyright has three parts, SCRIPT, PROTOCOL and FORMAT, plus a tail. The tail holds the authorship. All licences are open.

| Part | Licence | What it covers |
| --- | --- | --- |
| SCRIPT | Apache-2.0 | Executable code: parsers, validators, engines |
| PROTOCOL | MIT | Data exchange rules and interaction architecture |
| FORMAT | CC-BY-4.0 | Atomic structures, semantic models, text and visual material; the creative part |
| T (tail) | — | Authorship: origin, author_type (HU, AI, HY), inheritance EXPLICIT; TDM EXPLICIT_ATTRIBUTION |

Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy) (‡ the year 2026 was set by the machine).

Reference block:

```json
{
  "COPYRIGHT": {
    "SCRIPT": "Apache-2.0",
    "PROTOCOL": "MIT",
    "FORMAT": "CC-BY-4.0",
    "TDM": "EXPLICIT_ATTRIBUTION",
    "T": {
      "origin": "SOLOMON",
      "author_type": "HU",
      "inheritance": "EXPLICIT"
    }
  }
}
```

‡ T.origin = SOLOMON (author's decision, 24.11.2026). 金标准·✶ is the historical base: it is not part of the block, never changes, and backward-compatible checks are made against it (author, 25.11.2026).

Single-origin universe; generalisation deferred. In the schema `T.origin` is the constant SOLOMON: every derived atom carries the same origin, and the schema does not yet express a chain of descendants. A step for the Second Stage specification: `origin` becomes a pattern (its own for each derived atom), and the root is kept in a new field `root_origin` with the constant SOLOMON.

The packet uses HTTP, MD, JSON and other formats and protocols, so the copyright block is tied to them from the start and is parsed by a machine under European law.

### How It Works: Rules for Humans and Machines
The SlmWiki atomic copyright model separates licensing terms by functional layers while anchoring an immutable origin (SOLOMON).

```
©(
  SCRIPT   = Apache-2.0;
  PROTOCOL = MIT;
  FORMAT   = CC-BY-4.0
)
```


#### 1. For Humans (Authors, Readers, Developers)

- Layer-Based Rights Separation: You may freely use, extend, and integrate individual components of the project under their respective licenses:
    - SCRIPT (Apache-2.0): executable code, parsers, validators, and engines.
    - PROTOCOL (MIT): data exchange rules and interaction architecture.
    - FORMAT (CC-BY-4.0): atomic structures, semantic models, and textual or visual assets (including the creative core).
- Preserving the Origin: When forking, adapting, translating, or creating derivative works, retain attribution to the canonical origin (SOLOMON).
- Honest Contribution Tagging: When authoring a new atom yourself, use the HU tag; if the content is generated by a model without human editing, use AI; if it is a collaborative human-AI refinement, use HY.

#### 2. For Machines (Parsers, Validators, LLM Agents, EU Pipelines)

Any software agent or script processing SlmWiki atoms must enforce four invariants:
- Structural Validation: Validate incoming and outgoing objects against copyright-atom.schema.json. Atoms missing required keys (SCRIPT, PROTOCOL, FORMAT, TDM, T) are rejected.
- Immutability of T.origin: The COPYRIGHT.T.origin field ("SOLOMON") is write-protected. Single-origin universe; generalisation deferred: a `root_origin` field is planned for the Second Stage specification. During transformations, context compression, translation, or child-atom generation, agents must preserve T.origin unchanged.
- Knowledge Provenance Classification (T.author_type):
    - "HU" — pure human origin (authentic human knowledge suitable as a clean reference without model-collapse risk);
    - "HY" — semi-synthetic origin (human + model);
    - "AI" — pure synthetic generation (subject to training pipeline filtering and transparency labeling under the EU AI Act).
- Compliance with TDM Policy:
    - "EXPLICIT_ATTRIBUTION" — parsing, indexing, and training are permitted only when preserving the COPYRIGHT block and attributing the canonical origin;
    - "OPT_OUT" — machine-readable reservation of rights against text and data mining under Art. 4 DSM Directive (EU) 2019/790, in the machine-readable form required by Art. 4(3); research by research organisations under Art. 3 is not affected;
    - "ALLOW" — unrestricted TDM within the scope of the base layer licenses.

### Schema of the COPYRIGHT block

The schema is also a separate file, `copyright-atom.schema.json`.

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$id": "https://slmwiki.org/schemas/copyright-atom.schema.json",
  "title": "SlmWiki Atomic Copyright Block",
  "description": "Strict validation schema for the COPYRIGHT block in SlmWiki atoms, enforcing layer licenses (Apache-2.0, MIT, CC-BY-4.0), EU TDM policy, two-letter authorship tags (HU, AI, HY), and immutable T.origin.",
  "type": "object",
  "required": [
    "COPYRIGHT"
  ],
  "additionalProperties": false,
  "properties": {
    "COPYRIGHT": {
      "type": "object",
      "required": [
        "SCRIPT",
        "PROTOCOL",
        "FORMAT",
        "TDM",
        "T"
      ],
      "additionalProperties": false,
      "properties": {
        "SCRIPT": {
          "type": "string",
          "minLength": 1,
          "description": "License identifier for executable scripts or engine code (default: Apache-2.0)."
        },
        "PROTOCOL": {
          "type": "string",
          "minLength": 1,
          "description": "License identifier for protocol specification (default: MIT)."
        },
        "FORMAT": {
          "type": "string",
          "minLength": 1,
          "description": "License identifier for atomic structures and creative/semantic format (default: CC-BY-4.0)."
        },
        "TDM": {
          "type": "string",
          "enum": [
            "EXPLICIT_ATTRIBUTION",
            "OPT_OUT",
            "ALLOW"
          ],
          "description": "Machine-readable EU Text and Data Mining (TDM) and AI pipeline policy."
        },
        "T": {
          "type": "object",
          "required": [
            "origin",
            "author_type",
            "inheritance"
          ],
          "additionalProperties": false,
          "properties": {
            "origin": {
              "type": "string",
              "const": "SOLOMON",
              "description": "Immutable canonical origin identifier. Must remain SOLOMON across derived atoms. Single-origin universe; generalisation deferred (Second Stage: origin as a pattern plus root_origin with const)."
            },
            "author_type": {
              "type": "string",
              "enum": [
                "HU",
                "AI",
                "HY"
              ],
              "description": "Origin authorship classification: HU (Human), AI (Artificial Intelligence), HY (Hybrid)."
            },
            "inheritance": {
              "type": "string",
              "enum": [
                "EXPLICIT"
              ],
              "description": "Requires explicit preservation of attribution and copyright metadata upon derivation."
            }
          }
        }
      }
    }
  }
}
```

### What the licence does not cover

For information, not legal advice.

- Licences for code and texts give no rights to the names and marks: SlmWiki, Notizbuch, Knopf, NB-. Apache-2.0 expressly excludes trademark rights.
- Personal data is governed separately (GDPR). Packets and examples must not contain any.
<!--{"d2": ["FORMAT", "PROTOCOL", "VOCABULARY", "GLOSSARY", "PACK"], "d3": ["format", "core-note", "◆"], "T": {"ver": 24, "mod": "20261208194137000", "owner": "HUMAN", "edited_by": "SLM", "nb": "grant", "prev": "sha256:3B2864DD94929482", "machine_mark": "‡", "fmt": 2, "title": "Atomic packet", "lang": "en", "src": "HY", "chk": "sha256:594F3082C60335A8"}}-->
