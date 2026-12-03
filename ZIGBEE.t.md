# The atom and Zigbee

Zigbee is a whole stack: radio, network, security, an application vocabulary. The atom `Id(a;b;c+t)` is a record format on top of any transport. They are not rivals but layers: Zigbee carries bytes around the house, the atom turns them into a record that lives on, in the journal, on the Pi, in the notebook. Zigbee connects to our system through an adapter gateway.

```
Zigbee sensor ──802.15.4──> coordinator ──adapter──> Id(a;b;c+t) ──> Pi ──> .t.md
ESP32 sensor  ──ESP-NOW───> NB-gw ──────────────────> Id(a;b;c+t) ──> Pi ──> .t.md
```

## What is what

| | Zigbee | Atom `Id(a;b;c+t)` |
| --- | --- | --- |
| What it is | A protocol stack: IEEE 802.15.4 physical layer and MAC, network (mesh), security, application layer, Zigbee Cluster Library (ZCL) [1][2] | A record format + a reading protocol (tail from the end, `T.chk`) + a minimal script |
| Who maintains it | Connectivity Standards Alliance (formerly Zigbee Alliance) [1][2] | A. Lunev aka SOLOMON ✶; licences PROTOCOL MIT, FORMAT CC-BY-4.0 |
| Radio | 2.4 GHz, 250 kbit/s per channel [1][2] | Not set. Currently ESP-NOW (1 Mbit/s by default [4]), UART to the Pi; any channel will do |
| Size | ‡ An 802.15.4 frame is up to 127 B, the payload less (per the 802.15.4 standard, not checked word for word) | ≤ 250 B on ESP-NOW v1, ≤ 1470 B on v2 [4]; ‡ examples 66–121 B |
| Network | Mesh: coordinator, routers, end devices [2] | Not set. Star: sensors → gateway → Pi |
| Meaning of fields | ZCL: clusters (temperature, on/off, …) with attribute numbers [1][2] | A key + three fields + a tail; the meaning is in the vocabulary (VOCABULARY) |
| Security | 128-bit keys, CCM* (encryption and integrity), network key and link keys, frame counter [2][3] | `T.chk`: integrity but **not** authenticity. Encryption and signature: see "For security people" |
| Time | ‡ ZCL has Time attributes, but a mark on every frame is not required | The gateway sets the mark `ts`; the sensor does not know the time |
| Where the record lives | In the device and the vendor's hub; outward through the hub's API | In the text: the tail is copied together with the record and is not lost |
| Certification | Zigbee 3.0: a common certification programme [1] | None; checking is done by tests and the schema |

The main difference: Zigbee answers "how to deliver a command to a lamp", the atom answers "how to keep and check a record of what happened". Zigbee ends at the hub. The atom begins at the gateway and reaches the file the person keeps (compliance by design: data in one file, portability, control).

### Matter, Thread, MQTT in brief

‡ Machine reference, not checked against sources in this session.

| | What it is | How it meets the atom |
| --- | --- | --- |
| Thread | IPv6 mesh on the same IEEE 802.15.4, without an application vocabulary | Transport, like Zigbee: an adapter on the border router |
| Matter | The CSA application layer on top of IP (Thread, Wi-Fi, Ethernet); its data model grew out of ZCL | An adapter turns cluster/attribute into `Id(a;b;c+t)`; the tail keeps the original numbers |
| MQTT | A publish/subscribe broker on top of TCP, any payload | The atom goes into the message as it is: topic = `Id`, body = the atom string. The shortest fit |

### Zigbee → atom adapter

‡ Machine proposal, not a decision.

```
Id = device address or a name from the vocabulary
a  = attribute value
b  = cluster:attribute (link to the ZCL vocabulary)
c  = tags
t  = {"ts", "src":"zigbee", "ieee":…, "lqi":…}
```

Example: `T-kitchen(21.5;0x0402:0x0000;temp+{"src":"zigbee","ts":"20261124031000000"})`: cluster 0x0402 (Temperature Measurement), ‡ number per ZCL, not checked. Unknown tail keys are not lost, so everything Zigbee knows travels on.

## Households in Germany

Confirmed (Bitkom Research for Bitkom e.V., telephone survey, people aged 16 and over):

- 2025: 48 % use smart-home applications (2022: 43 %, 2023: 44 %, 2024: 46 %); n = 1,156 [5].
- 2025: 59 % of users have six or more applications at home [5].
- 2024: on average 7 smart-home applications per user; a third (34 %) across the whole home; n = 1,193 [6][7].
- 2024: among people aged 65–74, 30 % use them; aged 75 and over, 6 % [7].

Not confirmed:

- ‡ "About 6 devices on average" is not in the Bitkom sources found. There is "7 applications per user" (2024), and an application ≠ a device.
- ‡ "Advanced users with 35+ devices" was found neither at Bitkom nor in open sources. Statista (paid) was not checked.

What this means for us:

- Half of homes are already mixed: several vendors, several applications. An adapter and a common record format are more needed here than yet another stack.
- ‡ 7 applications gives the order of magnitude: tens of sensors per home. The simulation holds 20–30 sensors per gateway (see ATOM.t.md, "Synthetic test"), with margin.
- Older people use it little (6 % aged 75 and over). This is our target group: big buttons, short labels, data in one file kept by the family, not in the vendor's cloud.

## For security people

‡ Machine-written section. Checked on the host: `script/sec_check.py`, output `script/sec_check.txt`. Not run on an ESP32: the ESP32 is confirmed only by simulation.

### Telemetry and the gateway log

| What | Where | What is inside | Who sees it |
| --- | --- | --- | --- |
| Data | queue in the gateway's RAM (64 packets) → UART → Pi | the packet as it came + `ts` (or `ts_gw`), optionally `src` | anyone with access to the Pi or the wire |
| LOG `•` | the same wire, after the data | reason, `ts`, `raw` (the whole packet), `src` (the sensor's MAC) | the same |
| stat | every 60 s | counters rx, ok, bad, chk_ok, chk_bad, drop_q, inq, `ts` | the same |
| boot | at start | the gateway's MAC, queue size | the same |

- Nothing is stored on the gateway itself: after a restart the queue is empty. The log exists only on the Pi.
- The mark `ts` is the gateway's time. Until the `now` command from the Pi it looks like `boot+<ms>`. The Pi sets the clock with an unsigned line.
- The sensor's MAC is always written in LOG, even with `src:false`. ‡ A device MAC in a home may count as personal data (GDPR): it is tied to the household. It must be decided whether to keep it or a hash.
- Neither the data nor the log is encrypted. UART is a wire inside the case, not the air.

### Threats and what exists now

| Threat | Now in `script/` | Check |
| --- | --- | --- |
| Interception in the air | Open. ESP-NOW is not encrypted without a key [4]; the script sets no keys | — |
| Sender spoofing | Open. The gateway accepts a packet from any MAC and with any `Id`; a MAC is easy to fake | `sec_check`: a foreign `Id` from a foreign MAC is accepted |
| Content tampering | Open to an attacker. `T.chk` has no key: change the value, recompute `chk` | `sec_check`: a forged packet with a correct `chk` is accepted |
| Packet without `chk` | Accepted: `chk` is optional | `sec_check`: accepted |
| Packet replay | Open. The gateway sets a new `ts`, so a replay looks fresh. In the simulation packets carry a counter `n`, but the gateway does not check it | `sec_check`: replay accepted |
| DoS on the queue | Partly. Memory is limited (64), nothing crashes, losses are counted (`drop_q`). But there is no limit per sender: one source of junk fills the queue with LOG atoms, and an honest packet is dropped | `sec_check`: 100 junk → queue 64, honest one dropped |
| Jamming the air | Not solvable by a protocol (nor for Zigbee) | — |
| Physical access | Open. A line on UART changes the configuration without a password: `chk:off`, `max`, channel. MicroPython files can be read from flash | `sec_check`: `chk` switched off from the wire |
| Corruption in transit | Closed: `T.chk`, size ≤ 250 B, UTF-8, tail parsed from the end; wrong packets are not corrected and not forwarded | host tests (31/31 in this branch) |
| Injection through LOG | Closed: the original packet is escaped in JSON and does not break the line | host tests (31/31 in this branch) |

### What `T.chk` gives

`T.chk` = SHA-256 of the canonical JSON, first 16 hex digits. This is **integrity, not authenticity**: it catches accidental corruption and truncation in transfer and copying, but not an attacker: there is no key, anyone can recompute it. 64 bits of hash are more than enough against accidental corruption, but not against a collision search (‡ about 2³² attempts by the birthday paradox). Proof of "who wrote it" needs a signature.

### What to add

‡ Machine proposal, in order of usefulness.

1. **A key per device + a signature in the tail.** `T.sig` = HMAC-SHA256 (the sensor's key) over the same fields as `chk`. The gateway checks it against an "Id → key" table. The mark `ts` is added after signing and is not part of it. Works for any transport, including the Zigbee and MQTT adapters.
2. **A counter against replay.** `T.n` grows with every packet and is part of the signature; the gateway remembers the last `n` of each `Id` and drops older ones to LOG (`replay`). The sensor keeps the counter in RTC memory/flash.
3. **ESP-NOW encryption.** CCMP with an LMK key per pair of devices [4]. Limit: at most 17 encrypted peers, 7 by default (`CONFIG_ESP_WIFI_ESPNOW_MAX_ENCRYPT_NUM`); broadcast is not encrypted [4]. For 20–30 sensors per gateway this is not enough, so encryption in the air only for some sensors or at application level, while the signature (item 1) is required for all.
4. **A rate limit per sender.** A token bucket per MAC/`Id`; LOG from one source at most once every N seconds, the rest only in the counter. Then junk does not push out honest packets.
5. **Protecting control.** Control lines from the Pi also with HMAC (the gateway's key) or only at boot; `chk:off` and `max` not changeable on the fly.
6. **Hardware.** ‡ ESP32 flash encryption and secure boot (ESP-IDF) when moving from MicroPython to C; keys not in the open `config.t`.
7. **Less data in the log.** Keep `src` as a hash, trim `raw` in LOG; set the log retention period on the Pi in the configuration tail.

For comparison: in Zigbee items 1–3 are already built into the stack (keys, CCM*, frame counter) [2][3]. For us the atom does them, so protection travels with the record over any transport and can be checked on the Pi and in the file years later.

## Sources

1. Silicon Labs, Zigbee Fundamentals, Overview: https://docs.silabs.com/zigbee/8.2.1/zigbee-fundamentals/01-overview
2. Wikipedia, Zigbee: https://en.wikipedia.org/wiki/Zigbee
3. CSA, Zigbee Specification, Revision 23, Doc. 05-3474-23, 15.03.2023 (sections "Network Frame Counter Requirements", Annex A "CCM* Mode of Operation"): https://csa-iot.org/wp-content/uploads/2023/04/05-3474-23-csg-zigbee-specification-compressed.pdf
4. Espressif, ESP-IDF, ESP-NOW: https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-reference/network/esp_now.html
5. Bitkom, "Knapp die Hälfte der Deutschen nutzt Smart-Home-Geräte", 15.12.2025: https://www.bitkom.org/Presse/Presseinformation/Haelfte-nutzt-Smart-Home-Geraete
6. Bitkom, "IFA-Start: Smart-Home-Anwendungen bald in noch mehr Haushalten", 06.09.2024: https://www.bitkom.org/Presse/Presseinformation/IFA-Start-Smart-Home-Anwendungen-bald-in-noch-mehr-Haushalten
7. Bitkom Research, Smart Home 2024 (Charts), 22.08.2024: https://bitkom.org/sites/main/files/2024-08/240822-Bitkom-Charts-Smart-Home-2024.pdf

## Copyright

Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy). The text was written by the machine (‡) on the author's request and from the author's words, so author_type is HY; after the author's edits it may become HU.

```json
{
  "COPYRIGHT": {
    "SCRIPT": "Apache-2.0",
    "PROTOCOL": "MIT",
    "FORMAT": "CC-BY-4.0",
    "TDM": "EXPLICIT_ATTRIBUTION",
    "T": {
      "origin": "SOLOMON",
      "author_type": "HY",
      "inheritance": "EXPLICIT"
    }
  }
}
```
<!--{"d2": ["FORMAT", "PROTOCOL", "ATOM", "NB-gateway"], "d3": ["comparison", "security", "zigbee", "◆"], "T": {"ver": 6, "mod": "20261203183306000", "owner": "HUMAN", "edited_by": "SLM", "nb": "grant", "machine_mark": "‡", "fmt": 2, "title": "The atom and Zigbee", "prev": "sha256:B57E1A0EFACCD992", "lang": "en", "chk": "sha256:68879698414803B5"}}-->
