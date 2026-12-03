# NotizBuch packet: what `.t.json` means

Status: draft. Written 25.11.2026 from the author's words. Related: `ATOM.t.md` (the atomic packet), `GLOSSARY.t.md`, `README.t.md` (format and tail), `INDEX.t.json`, `tools/tmd.py` (note checker), `tools/pack.py` (packet builder and checker), both in branch `tools`.

## 1. Not a new format

NotizBuch does not invent a file format. It extends Markdown.

- A **note** stays a plain `.md` (or `.txt`) file. It gains a **tail**: one HTML comment at the very end with a JSON passport (version, time, owner, checksum, links, tags). A note with a tail is a `.t.md` (or `.t.txt`).
- A **`.t.json` packet** is the same atom written as JSON. It is used when more than one or two notes are moved: a few, or a hundred.
- Any tool that ignores the tail still reads every note as ordinary text.

## 2. One form: the atom in JSON

A `.t.json` file is one JSON object with five members, in this order:

```
{"id": …, "head": {…}, "body": {…}, "foot": {…}, "T": {…}}
```

This is the atom `1h(2;3;4+t)` = `Id(a;b;c+t)`: **1** `id` is the anchor; **2** `head` says what the packet is; **3** `body` holds the files; **4** `foot` says how it was built; **t** `T` is the passport. Readers read from the end: `foot` and `T` are the tail in the broad sense.

There are two kinds, told apart by `head.kind`:

| Kind | `body.files` | Example |
| --- | --- | --- |
| `index` | files **by reference**: path, size, sha256, and the tail data of each note | `INDEX.t.json` of this repository |
| `pack` | files **with their content**: every note in full, its own tail included | a package for moving notes |

## 3. A package (`head.kind = "pack"`)

```json
{"id": "Notizbuch-PF-application",
 "head": {"kind": "pack", "title": "…", "machine_mark": "‡", "tz": "Europe/Berlin"},
 "body": {"files": [
   {"key": "README", "kind": "t.md", "bytes": 1234, "sha256": "<64 hex>", "content": "<the whole note>"}
 ]},
 "foot": {"build": "tools/pack.py", "by": "who built it and with what", "from": [{"src": "where from", "n": 7}],
          "count": 1, "keys": ["README"], "hash": "…", "chk": "…"},
 "T": {"ver": 1, "mod": "20261125190000000", "owner": "SLM", "public": true, "fmt": 1, "chk": "sha256:…", "prev": "sha256:…"}}
```

| Member | Meaning |
| --- | --- |
| `id` | the package key = the file name without `.t.json` |
| `head.title` | what the package is |
| `body.files[].key` | the note key: file name without extension and without `.t`; dots become `_`; code and data keep their extension in the key |
| `body.files[].kind` | `t.md`, `t.txt`, `md`, `txt`, or the extension of another text file |
| `body.files[].path` | optional: the place in a folder tree (for a repository set) |
| `body.files[].sha256` | SHA-256 of the file as it was put in (full hex) |
| `body.files[].content` | the file exactly as it was put in, its own tail included |
| `foot.by`, `foot.from` | **who built the package and from which sources** (where from, how many files) |
| `foot.count`, `foot.keys` | how many files, and which ones, in package order (for a reading copy: the reading order) |
| `T` | the passport: `ver`, `mod` (Berlin time, `YYYYMMDDHHMMSSmmm`), `owner`, `chk`, `prev` |

## 4. What may be inside

`.t.md`, `.t.txt`, plain `.md` or `.txt`, and other text files (code, data) as foreign text. The script tells ours from foreign by the name and the tail: `.t` and a tail mean ours; a file without a tail is foreign text and gets a tail (tag `imported`) only when it is accepted.

## 5. Seal: one checksum for the whole packet

When notes travel inside a package, **no note is recomputed; only the packet is sealed**. The rule is the same for an index and a package:

`T.chk` = `"sha256:"` + the first 16 hex digits (upper case) of SHA-256 over the compact JSON of `{"id", "head", "body", "foot"}` in this order, keys not sorted, UTF-8, non-ASCII kept.

The seal covers every file's full content, so any change after packing is seen at once, and it shows who put what in. It does not repair a note that was already broken before packing; each note can still be checked by its own tail (`pack.py check --members`, recipe as in `tools/tmd.py`).

## 6. Receiving a package

1. The script checks: the form `{id, head, body, foot, T}`; the seal; `foot.keys` and `foot.count` against the files; each file's `sha256`.
2. It shows each file with a mark: `▪︎` ours, in order; `°` foreign, or a note whose own sum matches only the older recipe (keys sorted), accepted as a dialect for backward compatibility; `•` its own tail does not match.
3. **The human decides**: accept the whole package, some files, or nothing. Nothing is accepted without the human, nothing is erased; what was not accepted stays in the package.
4. Unpacking writes each file (at `path`, or as `key.kind`) and never overwrites an existing file.

## 7. Privacy and size

- `foot.from` names a notebook, a folder or a key, never a device path or an address.
- One package stays under **4 MB**, the size boundary of the project. A larger set is cut into parts, each a package with its own name and passport.

## 8. Tools

The scripts are in branch `tools` of the repository.

- `python3 tools/pack.py build OUT.t.json --title … --by … [--from "src|n"] [--paths] FILE…`
- `python3 tools/pack.py check PACKET.t.json [--members]`: works for an index too
- `python3 tools/pack.py unpack PACK.t.json DIR`
- `python3 tools/pack.py index DIR`: writes `INDEX.t.json`, `INDEX.t.md` is written by hand from it, and `SHA256SUMS`

No dependencies, Python 3.

## 9. Licence

Layers as in `ATOM.t.md`: this text is PROTOCOL (MIT) and FORMAT (MIT); `tools/pack.py` is SCRIPT (Apache-2.0). Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).
<!--{"d2": ["ATOM", "GLOSSARY", "README", "INDEX"], "d3": ["spec", "pack", "t-json"], "T": {"owner": "AL", "nb": "spec", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "src": "HY", "title": "NotizBuch packet: what .t.json means", "ver": 9, "mod": "20261203215001000", "prev": "sha256:C13EEE65270A9CC9", "chk": "sha256:C13EEE65270A9CC9", "edited_by": "SLM"}}-->
