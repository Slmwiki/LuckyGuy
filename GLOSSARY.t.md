# Glossary of project words

Words we use in Notizbuch, SlmWiki and NB-esp32 that need a short explanation. Each entry gives the term and its meaning. Definitions are the author's own (A. Lunev aka SOLOMON ✶); the English rendering was made with AI help (provenance HY). Source documents are named per section.

## Core structure

Source: `ATOM.t.md` (section "Vocabulary").

| Term | Meaning |
| --- | --- |
| Packet (atomic packet) | `Id(a;b;c+t)`: a key and three values, the last one with a tail. The smallest structure: it is not split or compressed further. |
| Trunk, anchor (key) | The head of a document, the top vertex of the hexagon: what the packet is bound to. **Anchor** is the preferred word when working with models. Not only an ID: it can also be a date, an author, a marker, or a name (of a project or a package). |
| Body | The rectangle in the middle of the hexagon. It has four supports: a packet with four values. Seen in volume, the packet is a tetrahedron whose four vertices are its four values: the trunk is value 1, the body holds values 2, 3 and 4, written `1h(2;3;4+t)`. |
| Values of the packet | Counted as values, the packet is `1h(2;3;4+t)`. **1** is the trunk `h`, the anchor: what the packet is bound to (an ID, a date, an author, a marker, a name); in a core entry, the key. **2** is the content (`d1`). **3** is the links (`d2`). **4** is the tags (`d3`), and the tail **t** rides on value 4. **t** is the tail `T`: the passport (version, time, owner, checksum) and the configuration. ESP32 example: 1 ESP32, 2 SCRIPT, 3 PROTOKOL, 4 FORMAT, t TAIL. Same packet as `Id(a;b;c+t)`: Id = 1, a = 2, b = 3, c = 4. |
| Document anatomy | Every document has a trunk, a body and a tail. |
| Tail | The bottom vertex and bottom triangle, where the tail usually goes. It describes the content of the document it is attached to and carries the configuration. In a copyright block the tail is the authorship. In a `.t.md` file the tail is the last line: `<!--{"d2":[…],"d3":[…],"T":{…}}-->`. |
| Hexagon | The unfolding of a document. A hexagon on screen standing on a vertex is a rigid frame of four triangles: top triangle, a rectangle split by a diagonal into two, and bottom triangle. |
| Diagonal | 1) The screen diagonal. 2) The working diagonal under the finger of the working hand. 3) In the hexagon, the line that splits the middle rectangle into two triangles. |
| Tetrahedron | The level where we worked with tetrahedra in volume, stretching them onto a projection, a flat screen. A square split into 4 parts is the same tetrahedron on a plane. |
| SCRIPT | The minimal handler that lets you work with the format under the protocol. |
| PROTOCOL | Agreed fields, format check, and the advice to the script to read from the end, where what matters most to the machine is kept. |
| FORMAT | Three fields with a key. |
| TAIL | The script configuration or a format extension. |
| `chk` | The checksum in the tail (`T.chk`): it proves the object arrived whole. |
| `.t.md` | A Markdown note with a tail: one atomic packet in a file. |
| `.t.json` | The atom written as JSON: `{id, head, body, foot, T}`. An **index** lists files by reference (`INDEX.t.json`); a **package** carries many notes (a few, or a hundred) with their content. The foot and the tail say who built it, from which sources and what it carries; one checksum seals the whole. See `PACK.t.md`. |

## Principles

Source: the author's words, 25.11.2026.

| Term | Meaning |
| --- | --- |
| Banks and stream | The format and the protocol set hard, rocky banks; the stream between them can be wide. Many variations are possible, depending on the task, as long as the banks hold. |
| Undermining the banks | Said of a model that starts breaking the rules: the stream washes away the banks. |
| Hologram | Every level holds the same structure: a packet nests inside a document, a document inside a package, from an ESP32 sensor to a data centre, and can be folded back down. |
| Fractal | What the hologram gives when the structure is not broken: the same form repeated at every scale. |
| Nature and mathematics | We do not invent the format; we follow nature and mathematics and take the most efficient solution that the evolution of living and non-living systems has already found: dense packing of spheres, the honeycomb, and the shells of viruses. Roughly half of all virus species build a near-spherical shell with icosahedral symmetry from 12 pentamers and many hexamers (Caspar and Klug, 1962): the same twelve as the twelve vertices of the most symmetric arrangement of 12 spheres around one. [1][5] |

## Working with data: the flow

Source: the author's words, 25.11.2026; `5.md` (Crystal, Glass, Funnel). Data passes through these stages in this order; the words name geometric operations, not only images.

| Term | Meaning |
| --- | --- |
| Pea | One packet of information, `1h(2;3;4+t)`. |
| Pea field | Unsorted incoming data: where we arrive. |
| Bunker | A store, large or small, into which the pea field is gathered. In the bunker every pea gets the `.t.txt` form: scripts simply mark each pea with a tail as it arrives. |
| Bucket | What we scoop data out of the bunker with. The size of the bucket is set by the hardware. An adaptive module that tunes the bucket to the hardware exists only in the experimental, most advanced builds. |
| Glass | A cylinder with a funnel below it. The peas poured in lie in dense hexagonal packing. At the bottom they have already settled well; at the top they still move about, so a selection there can go different ways. The densest packing of spheres fills about 74 % of space (Kepler's conjecture, π/√18 ≈ 0.7405, proved by T. Hales in 1998) [4]; about 26 % is left between the packets. Inside a finite cylinder the density is lower. |
| Pour the glass | Apply a filter to the contents of the glass: the packets are rearranged by the filter's rule, nothing in them changes. |
| Grades of match | Three filters run at once: packets that match 3 of 3, 2 of 3, 1 of 3, 0 of 3. Packets that do not match are kept for other filters. |
| Peas on a saucer | A slice of the glass: one flat layer of the same dense hexagonal packing. Used for flat selection: choose any of the three axes of the hexagonal grid and slide along it, selecting by a set rule. |
| Funnel | The output under the cylinder. The width of its neck adapts to the hardware: its load and the memory available. What leaves the funnel is always a single package; its size depends on the hardware. Even on a weak ESP32 the work is done in hexagons. |
| Drop | The smallest output: on a very weak or overloaded ESP32 the package drips out one pea at a time. |
| Atomic mode | How the system survives hard limits. If the available RAM or bus capacity suddenly drops, the system does not fall over: it keeps working in atomic mode, passing packets by four (a tetrahedron: three values around the central point) or even drop by drop, one pea at a time. Because it stays operational in any case, commands can still be executed, and by command the funnel can be changed or the load reduced. This is what makes the system resilient. |
| Spoon | The package as it leaves the funnel when the hardware allows: a heap of 12–13 peas, a volume figure of 13 spheres, one in the centre and the 12 that touch it. Sliced, it has three layers: 3 spheres, then a hexagon of 7 (six around the centre), then 3. The centre sphere is hidden by the others; in our packet it stands for the tail: the frame that sets the structure and the content. The three layers can be stacked in two ways: the outer triangles aligned (as in hexagonal close packing, HCP) or turned (as in face-centred cubic packing, FCC, where the 12 outer centres form a cuboctahedron); in both, each sphere has 12 neighbours. Twelve is the most that can touch one sphere: this was the subject of the dispute between Newton (12) and Gregory (13) in 1694 and was first proved by Schütte and van der Waerden in 1953. [1][2][3] |
| Log string: sausage, beads | A log package strung on a thread. The thread is the anchor (the identifier): when packets reach the event handler, they are strung on it layer by layer. In cross-section a layer is either **3** peas or **7** peas. With 3, the anchor runs through the gap where the three peas touch; this thinnest form twists on as a spiral, each pea lying in the hollow between its neighbours, the shape known in geometry as the Boerdijk–Coxeter helix (three intertwined helices, left- and right-handed) [6]. In practice it is rarely used: today's computing power allows at least a hexagon of 6 peas around the central point (7 in cross-section). Both words, **sausage** and **beads**, are used. When the cache overflows with logs, they pass along the string already sorted by event, by significance or by other parameters, so one package is a long run of uniform logs: no empty cells, dense and orderly. |
| Package shape | Dense packing laid out as rows of 1, 3, 6, then 6 repeated as many times as the package is long, closed outside by the same cap (6, 3, 1). This is the shape of a `.t.json` package. |
| Crystal | The volume structure of the data on a hexagonal close-packed lattice; it sets the space in which slices are made. |
| Tail | See "Core structure". |

## References

1. O. R. Musin, The kissing problem in three dimensions, Discrete & Computational Geometry 35 (2006), arXiv:math/0410324. https://arxiv.org/abs/math/0410324
2. Close-packing of equal spheres (FCC and HCP, 12 neighbours, two stacking orders). https://en.wikipedia.org/wiki/Close-packing_of_equal_spheres
3. Wolfram MathWorld, Cubic Close Packing (13-sphere cluster, cuboctahedron, density π/(3√2)). https://mathworld.wolfram.com/CubicClosePacking.html
4. T. C. Hales, The Kepler conjecture, arXiv:math/9811078. https://arxiv.org/abs/math/9811078
5. Twarock and Luque, Structural puzzles in virology solved with an overarching icosahedral design principle, Nature Communications 10 (2019), on Caspar–Klug theory. https://pmc.ncbi.nlm.nih.gov/articles/PMC6765026
6. Boerdijk–Coxeter helix (tetrahelix). https://en.wikipedia.org/wiki/Boerdijk%E2%80%93Coxeter_helix

## Markers and conventions

Sources: `JRN-GRANT.t.md`, `ATOM.t.md` (atomic copyright).

| Term | Meaning |
| --- | --- |
| ‡ | U+2021. The entry, or its time, was written by the machine (Claude). Highlighted in colour in documents. |
| HU / HY / AI | Provenance of a piece of content: human, hybrid (human and AI), AI. |
| NB- | NotizBuch × nota bene. Prefix for shared concepts of the project: NB-gateway, NB-server, NB-taker, NB-logs; key NB-esp32. |
| 金符人·✶ (jīn fú rén) | The author, A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy), nickname "Lucky Guy": "the one who brings the gold standard". Source: svod.html (SlmWiki, 12.04.2024). |
| 金标准·✶ (jīn biāozhǔn) | "Gold standard", the reference of the highest grade: the author's historical name, given by language models (Chinese LLMs). The historical base: it never changes, and checks for backward compatibility are made against it. The count of authorship now starts from SOLOMON ✶; the name is not part of the COPYRIGHT block. |

## Names

| Term | Meaning |
| --- | --- |
| Notizbuch | One local file the person carries between computer, phone and tablet, without a network. Stays German in English texts. |
| SlmWiki | Notizbuch plus models and network use, including the home network. |
| Knopf | The button: first a TiddlyWiki plugin, from late October 2026 a separate web application. |

## Interface

Source: `primitives/PRIMITIVES.t.md` (draft). Entries marked ‡ are machine wording, pending the author's check. See that page for the full guide for designers.

| Term | Meaning |
| --- | --- |
| ‡ Primitive | One row in the interface table: one button with id, glyph, label, kind, act, hint. |
| ‡ Table of primitives | The table the screen is drawn from (`nb-nav`), instead of designing button by button. |
| ‡ Zombie button | A button that looks alive but leads nowhere, duplicates another button, or has no explanation. |
| ‡ Owner | The person whose notebook it is. Only the owner's "decision" entry changes what is accepted. In tails, `T.owner` is the author (`AL` = A. Lunev, or `HUMAN` in older tails); `SLM` (machine) only for files built by a script, such as the index. A machine edit goes into `edited_by`; the machine never becomes the owner. |

## License

Text: CC-BY-4.0, Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy). Names and marks (SlmWiki, Notizbuch, Knopf, NB-) are not licensed.
<!--{"d2": ["ATOM", "PARADOX-EN", "JRN-GRANT", "PACK", "5"], "d3": ["glossary", "en"], "T": {"owner": "AL", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "Glossary of project words", "src": "HY", "ver": 13, "mod": "20261203214954000", "prev": "sha256:CA0095A43991D5B3", "chk": "sha256:66E8C2AD6CB3CE08", "edited_by": "SLM"}}-->
