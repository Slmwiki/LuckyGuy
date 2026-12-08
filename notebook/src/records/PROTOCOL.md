{"id": "PROTOCOL", "title": "Protocol", "tags": ["protocol", "meta", "○"], "notebook": "core", "links": ["FORMAT", "VOCABULARY"]}
---
# Protocol

What may be done with a packet. Banks are fixed. The flow may drift: transport, sizes, timing, the way freshness and integrity are checked.

## Banks

1. Packets are only appended. Nothing is rewritten or erased; a deletion is a packet that says so.
2. The state of a thing is its latest packet, read from the log.
3. Rights follow the layers: a machine writes to NBW only (and to configuration records when it holds Sudo); the core changes only in Root; a machine does not read the human layer ♡.
4. The owner decides what becomes canon and settles every fork.

## Six moves

Read: the index face first, the content only for what matched. From a file: the tail, from the end to the marker. A reader never writes.
Write: keep the banks of the format; check author and layer against the rights; a new version names the previous one. A person can hand a note to a model as a packet and take a model's packet back by pasting it.
Merge: same key, skip. Same thing, later time: the later one is current. Two packets naming the same previous one: a fork, the owner decides. A file that arrives late adds its packets in their place in time and overwrites nothing. Journal days merge by paragraph, log days by line. What a machine aims at the core becomes a proposal (key PR-<key>, notebook proposals); configuration records of a machine with Sudo are excepted, and a machine's ☆ or ♧ becomes ‡.
Hand over: a slice for a role with its build time and the versions of its source; the receiver compares and says so if they differ. A slice never contains ♡, and none of § unless the owner ticked the option.
Ask and answer: session packets (request, response, state, decision). Facts carry a source; a guess is unknown. Only the owner's decision makes canon.
Report: every move leaves an event in the log. A packet accepted with attention gets ° and a warning event, a rejected one an error event, a failed save a critical one, a change of the core a core-change event.

## Improvement proposals

A model that is hindered, or sees a better way, writes a quiet note tagged improvement: what hindered, what to change, for whom (model, human or both), status open. It does not announce each one. When three are open the model may, and at five it must, compile one consolidated request to the owner (tag improvement-request): the items in order of priority, conflicts between them settled by the model, each saying for whom it is. A request that mostly serves the model says so. The items then become proposed; the owner marks each accepted, changed, rejected or open. The owner decides; a change of the core still goes through a proposal and Root.

## Rights

Human in Sudo: read and write NBW and ♡, read SYS, import and export.
Human in Root: also write SYS (○), never ●.
Machine: read SYS and NBW, write NBW, set ‡ (never ☆ or ♧), never read ♡; aims at the core only through a proposal; its new version never lowers a privacy mark (♡ or §) and never takes away an owner mark. With Mode: sudo in its core profile it also writes configuration records (panels, ledger, themes) directly; the owner still sees the preview and the log.
System: writes LOG, panels and the starter records it owns; unedited ones follow the shell.

## Import by levels

A package or pasted packets are read, and the preview says what will be added, updated, accepted with attention (°) or rejected. Banks broken: rejected with the reason, nothing stored, an error event. Anything else off: accepted with ° and a warning event; nothing is repaired. A packet with no signature is signed when registered. Dialects other than the common wire form are adapted outside the notebook or read by the reader of the older form.

## Save to a server

Verify; keep the previous state in the archive, never overwritten; write under a temporary name and rename; add a line to the index; report. A failed step leaves the previous work file untouched.