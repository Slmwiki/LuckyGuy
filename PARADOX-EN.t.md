# The Data Representation Paradox: Why Objects Lose Their Properties in the Square Paradigm

‡ Draft rewritten by the machine from the author's note PARADOX-EN (ver 2) in the key of the essay "The Deferred Evolution of the Third Vector" (Draft 5B-1). Facts about hardware, biology and HCI are taken only from that essay, whose fact-check was done by the author. Not reviewed by the author yet.

**Target Audience:** data and systems architects, knowledge-graph and RAG builders, interoperability and archive engineers, product technologist-philosophers

**Format:** Position Note (Data Modelling & Philosophy of Information — companion to Draft 5B-1, English Edition)

## Abstract

Modern data management systems and knowledge graphs systematically separate an object from its properties, context and relations, following formalisation paradigms that took shape between the 1950s and the 1970s. This note names the resulting conflict the Data Representation Paradox: the world consists of whole objects that carry their properties with them, while the dominant models of storage and exchange cut every object into orthogonal fragments and then spend effort reassembling it, differently in every system. We trace the paradox to the institutional inertia of the two-axis grid, place it as the data-model instance of the "Cartesian translation tax" described in the companion essay 5B-1, and outline an integral alternative: a self-describing record whose properties, links and rule of transfer travel inside it. We show how the SlmWiki record tail implements this, and we state explicitly which parts of the argument are demonstrated and which remain hypotheses.

**Keywords:** data representation paradox, object integrity, orthogonal decomposition, normalisation, Cartesian translation tax, self-describing records, atomic packet, record tail, interoperability, Third Vector Axiom.

## 1. Introduction: The Apple and the Table

When we move an apple from a basket to a plate, we move it whole: its colour, weight, variety and history travel with it. Nobody keeps a separate list of which apple is of which variety that could be forgotten in the basket.

Files and records today usually work the other way round. Who the author is, which version this is, when it was changed, whether it arrived intact: all of this is kept by an application's database, a sidecar file, a cloud service or the file system. The object moves; its properties stay behind. Every receiving system must then invent its own way of gluing the object back together. This is the chronic condition of the industry: there is still no single way either to represent information or to work with it.

## 2. The Epistemology of Decomposition

### 2.1. Two Levels of Description

Two levels of description meet in every information model:

- **The ontological and phenomenological level**, where an object is a whole entity ("all I own I carry with me") and a change of place does not destroy its internal characteristics.
- **The modelling and computational level**, where properties, context, timestamps, sources of statements and external links are moved into separate structures for manageable updates, access control and multidimensional search.

The paradox appears when, for the sake of abstract normalisation or the convenience of particular queries, a model turns one object into a set of disconnected fragments and loses the point where the whole is assembled.

### 2.2. Institutional Inertia: From Codd to the Semantic Web

Many of today's architectural contradictions go back to the middle of the twentieth century. Linear and tabular storage, including the relational model and normalisation (Codd, 1970), was built on rectangular matrices, strict typing and the orthogonal decomposition of data into tables and relations. These choices were justified by the hardware of the time and by the need to remove update anomalies. Over time they hardened into methodological inertia, the same two-axis default that the companion essay traces from Cartesian coordinates through punched cards to the spreadsheet (5B-1, §2.1).

Attempts to overcome the locality of individual models, from relational schemas through the Semantic Web standards (Berners-Lee, Hendler & Lassila, 2001: RDF, OWL, SPARQL) to document and multi-model databases, have not produced one universal method either for representing information or for operating on it.

### 2.3. Irreducible Trade-offs and a Fragmented Ecosystem

The reason is structural rather than accidental:

- **Irreducible trade-offs.** A rigid schema conflicts with a changing domain; fast reads of a whole object conflict with flexible graph or analytical traversal; a single store conflicts with the different meaning of one concept in different contexts (for example "customer" or "edition" in different processes).
- **A fragmented ecosystem.** Without a common language for modelling and processing, every system builds its own rules for gluing and transformation, and compatibility between platforms suffers.

## 3. The Paradox as a Cartesian Translation Tax

The companion essay 5B-1 describes a Double Emulation Paradox: hexagonal structure already operates at the physical floor of computing (honeycomb capacitor layouts in advanced DRAM and HBM, hexagonal channel arrays in 3D NAND) and at the biological ceiling (quasi-hexagonal cone packing in the fovea, six-fold grid codes in the entorhinal cortex for physical and conceptual space), while the middle layer of software abstractions imposes a Cartesian translation tax.

The Data Representation Paradox is how that tax looks at the level of data models. Its cost is paid three times:

1. **On decomposition:** the whole object is cut into tables, fields and external metadata.
2. **On transfer:** properties held outside the object are lost or must be exported by a separate mechanism.
3. **On reassembly:** each receiving system rebuilds the object by its own rules, through joins, mappings and custom glue code.

The tax does not come from the hardware, which, as 5B-1 shows, has already left the pure square behind. It comes from the habit of representation.

## 4. From Square to Hexagon: A Deferred Evolution of the Model

| Dimension | "Square" paradigm (1950s–1970s) | "Hexagonal" logic (deferred evolution) |
|---|---|---|
| Geometry and structure | Rectangular tables, rows, columns, rigid partition boundaries | A whole node with many equal faces of interaction and connection |
| Attitude to the object | Splitting into isolated attributes and external tables, then reassembly | Keeping the core of the entity while properties, context and links attach naturally |
| Nature of links | Mostly foreign keys and costly join operations (JOIN) | Organic network coupling without artificial breaks in integrity |
| Evolutionary status | A mature but historically limited standard | A shift that is conceptually due but not yet brought to a universal form |

In this sense the hexagon points to a deferred evolution. The idea of a whole, richly connected and at the same time self-sufficient representation of entities already shows through in object, document, graph and hybrid architectures; its realisation in one consistent standard for representing and processing data remains unfinished.

## 5. The Third Vector in a Record: Object, Properties, Rule of Transfer

The apple moves whole because three things are defined at once: the object itself, its properties, and the rule of transfer. Most systems lack a specification for at least one of the three, and links break in transfer. In SlmWiki all three are defined, and the properties live inside the record itself, in its tail.

| What transfer needs | Where it is in SlmWiki |
|---|---|
| The object | Key `a` and content `d1`. The key is unique in the store and never changes after writing (FORMAT). |
| Properties and links | The record's tail: links `d2`, tags `d3`, attributes `T` (version, time, author, checksum, layer, notebook). |
| The transfer protocol | PROTOCOL: a slice for a role with its build time and source versions, strict import, merge without overwriting. |

The tail is not an external table and not metadata held in someone else's system. It is copied together with the text, the way taste and colour travel with the apple. A reader must keep every key of `T` it does not know, so properties survive even a pass through a system that does not understand them. The checksum is computed from the canonical content, so the receiver can verify that the object arrived whole. A live example is the tail of this note, in its last line.

The tail also carries the third vector of the companion essay in its simplest form. Beside the object and its links stands time: every version records when it was made (`T.mod`) and which version it replaces (`T.prev`, the checksum of the previous one). A record is therefore not a snapshot but a point on its own time line, which is the same role that time plays as a third axis in Temporal GraphRAG (5B-1, §4.2). This is a correspondence of design, not a measured result.

The tail covers the data side. A record that carries its own version chain and checksum is the kind of versioned memory with recorded provenance and rollback that current agent architectures ask for. The logic side, why a model's account of itself is not proof and why its output must pass a deterministic gateway before it acts, is set out in the companion report "Machine Psychology and Formal Foundations of Machine Logic" (branch `slmwiki`, [papers/MACHINE-LOGIC-EN.t.md](https://codeberg.org/LuckyGuy/NotizBuch/src/branch/slmwiki/papers/MACHINE-LOGIC-EN.t.md), Contours 1 and 3). This too is a correspondence of design, not a claim of compliance with the standards that the report reviews.

## 6. Status of the Claims

- **Shown in this repository:** the record format with its tail, the checksum rule and its checker, and the rule that unknown keys are kept.
- **Metaphor, not geometry:** at the level of data models the hexagon is a structural metaphor of connectedness. The A₂ lattice and the hardware and neural evidence belong to the companion essay 5B-1. A link between the record format and hexagonal geometry has not been shown: category "Hypothesis".
- **Not yet compared:** the SlmWiki tail against existing self-describing formats (for example JSON-LD, RDF packages, files with embedded metadata). Criteria: does the object travel as one file; are unknown properties kept; can integrity be verified; are the rights of humans and machines separated. Until this comparison is done, any claim of superiority stays in the category "Hypothesis".

## 7. Conclusion

The paradox of modern data systems and knowledge graphs is that they describe a connected, dynamic and whole world with tools inherited from the age of rigid tabular decomposition, and they still lack one method either for fixing meaning or for working with it. The way out lies not in giving up the distinction between properties, context and links, but in forms that keep the object whole as the point of assembly. A record that carries its own properties, links and history removes the reassembly step from the translation tax, without sacrificing the richness of relations or compatibility between systems.

## References

- Berners-Lee, T., Hendler, J., & Lassila, O. (2001). The Semantic Web. Scientific American, 284(5), 34–43.
- Codd, E. F. (1970). A relational model of data for large shared data banks. Communications of the ACM, 13(6), 377–387.
- Companion essay: The Deferred Evolution of the Third Vector: Why Computing Is Exiting the Square Paradigm (Draft 5B-1, Revised English Edition), with its references for hardware, neuroscience, sampling theory and HCI.
- Companion report: Machine Psychology and Formal Foundations of Machine Logic: From Metacognitive Agent Evolution to Verifiable Behaviour (GEO edition, ‡ English machine translation), branch `slmwiki`, `papers/MACHINE-LOGIC-EN.t.md`.
- Further work: ontology, phenomenology and systems theory of object integrity, the part–whole relation, contextual properties and the trade-offs of data modelling.
<!--{"d2": ["PARADOX", "JRN-GRANT", "FORMAT", "PROTOCOL", "JNR-HEX", "5B-1", "MACHINE-LOGIC-EN"], "d3": ["idea", "note", "grant", "◆"], "T": {"ver": 3, "mod": "20261203134226000", "owner": "HUMAN", "nb": "ideas", "kind": "idea", "lang": "en", "translation_of": "PARADOX", "translated_by": "SLM", "public": true, "chk": "sha256:6052F9CAB5D8F5B7", "fmt": 1, "title": "The Data Representation Paradox", "prev": "sha256:4007E4978F565715", "rewritten_by": "SLM", "src": "HY", "machine_mark": "‡"}}-->
