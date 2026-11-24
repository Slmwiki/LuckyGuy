# The Data Representation Paradox: From Orthogonal Decomposition to Entity Integrity and Hexagonal Connectedness

## Short version: "square" thinking in a "hexagon" age

We still live in the paradigm of the 1950s–1970s, when information storage and processing were designed around the "square": a rigid grid of tables, rows, columns, and entities kept strictly apart from their attributes. This model grew out of the limits of early hardware, punch cards and linear memory, but over time it became intellectual blinkers. We have grown used to cutting a living, whole object into dry tables and isolated fields, and then spending enormous resources putting it back together.

In reality, no object exists apart from its properties and context. When we move an apple from the basket to a plate, we move it whole: with its taste, weight, colour and history. Most modern systems tear this wholeness apart. They separate the subject from its attributes, turn a single entity into a set of scattered records, and force every system to invent its own way of gluing them back. Hence the chronic illness of the industry: there is no truly unified way either to represent information or to work with it.

In this logic the hexagon is an image of deferred evolution. The square imposes rigid orthogonal boundaries and forced fragmentation. The hexagonal model stands for natural connectedness, equal faces of contact, and the integrity of a node that stays self-sufficient while fitting its neighbours without artificial breaks.

The idea of such a representation is in the air, but its full realisation is still deferred. We keep stretching the old table-and-line logic over a complex, multidimensional world instead of moving to a model in which an object, its properties and its links are not torn apart but form one natural, unified structure.

## Abstract

Modern data management systems and knowledge graphs systematically separate properties and relations from the object or subject, relying on formalisation paradigms that took shape in the 1950s–1970s. This approach conflicts with the phenomenological integrity of objects in the real world and fragments both representation formats and the operational models for working with information. This note analyses the origins of the gap and the limits of orthogonal ("square") decomposition, and outlines a more integral architecture: a "hexagonal" model, understood as a deferred evolution of ideas about the connectedness and self-sufficiency of entities.

## 1. Object integrity and the problem of decomposition

The starting intuition is simple. In the physical world an object exists as an indivisible unity of matter, features and current state. Moving an apple from a basket to a plate is, in everyday experience, a single act on a whole entity that has colour, mass, variety and history. Breaking this integrity in information models is experienced as an artificial cut between the bearer and its properties.

In scientific and engineering terms, two levels of description meet here:

- The ontological and phenomenological level, where the object is a whole entity ("all I own I carry with me") and a change of location does not destroy its internal characteristics.
- The modelling and computational level, where properties, context, timestamps, sources of statements and external links are moved into separate structures for manageable updates, access control and multidimensional search.

The gap appears when, for the sake of abstract normalisation or the convenience of particular queries, a model turns one object into a set of disconnected fragments and loses the point where the whole is assembled.

## 2. Historical blinkers and the lack of unification

Many of today's architectural contradictions go back to the middle and second half of the twentieth century. Linear and tabular storage models, including Edgar Codd's relational algebra and normalisation (1970), were built on the logic of rectangular matrices, strict typing and the orthogonal decomposition of data into tables and relations. These choices were historically justified by hardware limits and by the need to remove update anomalies, but over time they turned into methodological inertia: "square" blinkers.

Attempts to overcome the locality of individual models, from relational schemas through the Semantic Web standards (Tim Berners-Lee, W3C: RDF, OWL, SPARQL) to document and multi-model approaches, have not produced a single universal method either for representing information or for operating on it. The reason is fundamental:

- Irreducible trade-offs: a rigid schema conflicts with a changing domain, fast reads of a whole object conflict with flexible graph or analytical traversal, and a single store conflicts with the different meaning of a concept in different contexts (for example, "customer" or "edition" in different processes).
- A fragmented ecosystem: without a common language for modelling and processing, every system has to build its own rules for gluing and transformation, which harms compatibility between platforms.

## 3. "Square" versus "hexagon": a deferred evolution of the model

The metaphor of moving from the "square" to the "hexagon" captures a shift from a rigid orthogonal grid to a more natural topology of connectedness:

| Dimension | "Square" paradigm (1950s–1970s) | "Hexagonal" logic (deferred evolution) |
|---|---|---|
| Geometry and structure | Rectangular tables, rows, columns, rigid partition boundaries | A whole node with many equal faces of interaction and connection |
| Attitude to the object | Splitting into isolated attributes and external tables, then reassembly | Keeping the core of the entity while properties, context and links attach naturally |
| Nature of links | Mostly foreign keys and costly join operations (JOIN) | Organic network coupling without artificial breaks in integrity |
| Evolutionary status | A mature but historically limited standard | A shift that is conceptually due but not yet brought to a universal form, technically or methodologically |

In this sense the "hexagon" is not a decorative metaphor but a pointer to deferred evolution. The idea of a whole, richly connected and at the same time self-sufficient representation of entities already shows through in object, document, graph and hybrid architectures. Its full realisation in one consistent standard for representing and processing data remains unfinished.

## 4. The SlmWiki answer: the tail as an inseparable part of the object

The apple moves whole because three things are defined at once: the object itself, its properties, and the rule of transfer. Most systems lack a specification for at least one of the three, and links break in transfer. In SlmWiki all three are defined, and the properties live inside the record itself, in its tail.

| What transfer needs | Where it is in SlmWiki |
|---|---|
| The object | Key `a` and content `d1`. The key is unique in the store and never changes after writing (FORMAT). |
| Properties and links | The record's tail: links `d2`, tags `d3`, attributes `T` (version, time, author, checksum, layer, notebook). |
| The transfer protocol | PROTOCOL: a slice for a role with its build time and source versions, strict import, merge without overwriting. |

The tail is not an external table and not metadata held in someone else's system. It is copied together with the text, the way taste and colour travel with the apple. A reader must keep every key of `T` it does not know, so properties survive even a pass through a system that does not understand them. The checksum is computed from the canonical content, so the receiver can verify that the object arrived whole. A live example is the tail of this note, in its last line.

**A distinction.** The "hexagon" in this note is a metaphor of connectedness, not the A₂ lattice of the research journal (JNR-HEX, §5). A link between the record format and hexagonal geometry has not been shown yet: category "Hypothesis".

**What to test before claiming we are the best.** Compare the SlmWiki tail with existing self-describing formats (for example JSON-LD, RDF packages, files with embedded metadata). Criteria: does the object travel as one file; are unknown properties kept; can integrity be verified; are the rights of humans and machines separated. Until this comparison is done, superiority stays in the category "Hypothesis".

## 5. Conclusion

The paradox of modern data processing systems and knowledge graphs is that they try to describe a connected, dynamic and whole world with tools inherited from the age of rigid tabular decomposition, while having no single universal method either for fixing meaning or for working with it. The way out lies not in giving up the distinction between properties, context and links, but in architectural forms that keep the object whole as the point of assembly, sacrificing neither the richness of relations nor compatibility between systems.

## Foundational references for further work

- E. F. Codd (1970). A Relational Model of Data for Large Shared Data Banks. Foundations of relational decomposition and normalisation.
- T. Berners-Lee, J. Hendler, O. Lassila (2001). The Semantic Web. An attempt at global unification of entities and relations through graph models and URIs.
- Fundamental problems of ontology, phenomenology and systems theory: object integrity, the part–whole relation, contextual properties and the trade-offs of data modelling.
<!--{"d2": ["PARADOX", "JRN-GRANT", "FORMAT", "PROTOCOL", "JNR-HEX"], "d3": ["idea", "note", "grant", "◆"], "T": {"ver": 2, "mod": "20261125002107000", "owner": "HUMAN", "nb": "ideas", "kind": "idea", "lang": "en", "translation_of": "PARADOX", "translated_by": "SLM", "public": true, "chk": "sha256:4007E4978F565715", "fmt": 1, "title": "The Data Representation Paradox", "prev": "sha256:66AB7708C862264E"}}-->
