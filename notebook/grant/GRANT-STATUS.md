{"id": "GRANT-STATUS", "title": "Application: current state", "tags": ["grant"], "links": ["PROJECT"]}
---
# Application: current state

_Submitted text of the Prototype Fund application «NotizBuch – a personal data architecture built on EU law» (Jahrgang 03: Innovation), published as submitted. Repository: https://codeberg.org/LuckyGuy/NotizBuch_

Yes. Notizbuch evolved through several experimental versions. After developing vL3.7, I deliberately returned to the vL1.2 logic to test backward compatibility, data integrity and merging across versions. The merge succeeded without conflicts, and the core passed 65/65 jsdom checks, confirming the viability of the  architecture.


The ESP32 gateway was evaluated using synthetic test data to verify packet exchange, protocol handling and communication reliability. Test scenarios covered data transmission, response handling and error conditions. 

Further work will focus on freedom from vendor lock-in, interoperability, portable deployment and consistent AI integration, with human approval and clearly defined access boundaries.