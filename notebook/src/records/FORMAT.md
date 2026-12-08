{"id": "FORMAT", "title": "Format", "tags": ["format", "meta", "○"], "notebook": "core", "links": ["PROTOCOL"]}
---
# Format

A packet has four fields, always: [a(d1)(d2)(d3+<!--tail-->)]

a is the key. d1 is the content. d2 is the links (keys separated by commas). d3 is the tags separated by |. After the + comes the tail: JSON in a comment, the passport of the packet.
New information goes into the tail as one more key, never into a fifth field. A reader keeps every key it does not know.

## Banks and flow

Fixed: four fields in the order a, d1, d2, d3. Everything else may drift: delimiters, escaping, the keys of the tail, the form of the key.
A writer names its dialect in the tail as fmt. A reader tolerates variants, keeps unknown parts and notes what is off. A variant is wrong only when it breaks the banks.

## Wire form (common)

[20261110094141900-AB3F(Note with a \(bracket\))(CONSTITUTION)(stream|\u25C7+<!--{"ver":1,"mod":"20261110094141900","chk":"","fmt":1,"owner":"AL","nb":"stream","title":"Note"}-->)]

One packet is one line. In d1 write \\ as \\\\, ( as \\(, ) as \\), + as \\+ and a line break as \\n. In d3 escape the same and | between tags. Inside the tail < and > are written \\u003c and \\u003e. Read from the end: the last <!-- starts the tail, then the content.
The older form (tags=...+key=value|key=value after the plus) is still read and never written; a missing closing ) after the tail is tolerated.
The same four fields can also be written as JSON: {"a":"...","d1":"...","d2":["..."],"d3":{"tags":["..."],"T":{...}}}.

## Validity and signs

Banks broken (not four fields, no valid key, two empty fields): rejected, nothing is stored, an error event.
Anything else that is off (no title, a missing or odd attribute, a tag that cannot be written, a wrong signature): accepted with the sign ° (attention) and a warning event; nothing is repaired and the reading goes on. The person clears ° after looking.
All in order: • (shown in the report; nothing is stored for it). A packet with no signature is signed when it is registered. The gate may repair only the wrapper of a packet (a remark after the tail is moved out of the brackets): ▪︎; the body is never repaired, the original form stays in the event.
A whole packet has 4 fields, 6 pairs of links and 4 faces.

## Faces: depths of reading

index = a d2 d3 (no text, read first). graph = a d1 d2. card = a d1 d3. body = d1 d2 d3. Read the index face first and d1 only for what matched.

## The key a

Non-empty; unique in one store (the same key is the same packet); none of ( ) \\ + , or a line break; never changes after writing. Id characters: letters and digits of any script, _ and -.
Name key: one current state, its time in the tail (CONSTITUTION, P-SLM). Time key: <time>-<id> or <time>.<id>, time is 8 to 17 UTC digits (20261110094141900-AB3F); keys sort by time.
A new version of a time-keyed thing is a new packet whose d2 names the previous one; two packets naming the same previous one are a fork.
Rename: a new packet naming the old key. Delete: a packet tagged deleted. Nothing is erased.