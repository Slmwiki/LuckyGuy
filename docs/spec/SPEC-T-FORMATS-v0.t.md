# Package with a tail: the .t family (draft v0)

‡ Machine translation of the Russian original (kept in the CORE project); the Russian text wins where they differ.
Status: ○ draft, taken into work, 3 Dec 2026 (ed. 3: versions and dialects, `.t.html`, provenance and rights for every format, the `COPYRIGHT` block, the © tag, the authorship scale). This text describes format `fmt: 2`. Built from `MD-TAIL-RULEv0`, `PR-T-TXT-v0`, `SIG-PKG-v0`, `tzip/README.txt`, `core/protocol88/md-tail.js` (CORE project) and the package `scout/PKG-scout_v0-1.t.json`.
Marks: **[fact]** checked by a run (in this project, with the test named); **[not a fact]** checked and not confirmed; **[maybe]** not checked, a reading or an expectation.

## 1. The apple

An apple carries its properties in itself. Move it from the basket to a plate and its colour, weight and variety move with it. Nobody keeps a separate list of which apple is of which variety that could be left behind in the basket.

Files today usually work the other way round: the properties live apart from the thing. Who the author is, which version, when it was changed, whether it is intact: a program's database, a file next to it, a cloud or the file system keeps that. The file is moved and the list stays where it was. [maybe: a general observation, not measured by us; examples: file properties of one OS do not survive a copy to a stick formatted for another; messengers often strip the photo data from a picture.]

Our package works like the apple. The properties live **in the file itself**, in its last line: the **tail** (the passport). The file moves, the tail moves with it. No other file is needed to know everything about it.

## 1a. Versions and dialects

The owner's decision, 3 Dec 2026: the specification is written **without regard for backward compatibility**.
- The format version is in the tail: `T.fmt`. This text: `fmt: 2`. Everything written before (`fmt: 1`) is the **previous dialect**: such files are read, but never silently rewritten to the new rules.
- A reader that meets a `fmt` **above its own** reads what it can, keeps unknown keys as they are (the reader is tolerant), marks "newer dialect" and **recommends moving to the newer logic**. It repairs and removes nothing.
- A reader that meets a `fmt` **below its own** reads the file as the older dialect; when it writes a new version it writes it by the new rules (`ver` + 1); the old file stays in history.
- A writer always writes the highest `fmt` it knows.
- The sum `chk` does not depend on `fmt` (its canon is `id, title, tags, content, links`), so a change of the format version does not break the sum.

## 2. What the letter t means

`t` means "with a tail". It stands **before** the usual extension: `.t.md`, `.t.json`, `.t.zip`, `.t.txt`, `.t.js`, `.t.html`.

So it breaks nothing:

| File | What an ordinary program sees | What our script sees |
|---|---|---|
| `X.t.md` | an ordinary Markdown note: extension `.md`, the tail is an HTML comment at the end | the note and its passport |
| `X.t.json` | ordinary JSON | a package of records, each with its own tail |
| `X.t.zip` | an ordinary zip | an archive with its own index `INDEX.t.md` and a check |
| `X.t.txt` | ordinary text (base64) | a binary file with a passport |
| `X.t.js` | an ordinary script: the tail is a comment at the end | a component with a passport: author, licence, where it came from |
| `X.t.html` | an ordinary page: the tail is an HTML comment after `</html>` | a page with a passport |

- The system looks at the last extension, so the file opens in the same program as without `t`.
- The tail of `.t.md` is an HTML comment `<!-- ... -->`. Markdown viewers usually do not show it and the note reads as an ordinary one [maybe: not checked on different programs in this project].
- Our script strips `.t` when it takes the key: `X.t.md` gives the key `X` [fact: the bug "key X.t" was in `nb_tools.py`, fixed, test 8 in `tools/test-bin.py`].
- The reverse also holds: an ordinary `.md` without a tail is **accepted** by our script (command `adopt`): the body is not touched, the tail is added at the end [fact: `test-bin.py`, "adopt still works"].

## 3. `.t.md`: the atom

One note. The body as it is, then one line break, then **one** comment with JSON, then a line break.

```
# Note

Text of the note.
<!--{"d2":[],"d3":["result","○"],"T":{"ver":1,"mod":"20261202233302000","chk":"sha256:F1CE7E0F66807CC5","fmt":2,"owner":"CS","src":"HU","title":"Note"}}-->
```

### 3.1 The tail, key by key

| Key | What it is | Example |
|---|---|---|
| `d2` | links to other records (keys) | `[]` |
| `d3` | tags | `["result","○"]` |
| `T.ver` | version number of the record | `1` |
| `T.mod` | time of change, `YYYYMMDDhhmmss` and milliseconds | `20261202233302000` = 2 Dec 2026 23:33:02 |
| `T.chk` | sum of the content: `sha256:` and the first 16 hex digits, upper case | `sha256:F1CE7E0F66807CC5` |
| `T.fmt` | format version (section 1a) | `2` |
| `T.owner` | author of the record | `CS` |
| `T.title` | title | |
| `T.src` | who wrote it: `HU` human, `HY` human with a machine, `AI` machine (section 3.3) | `HU` |
| `T.cred` | how true it is: `fact`, `notfact`, `maybe` | `maybe` |
| `T.ev` | what a `fact` rests on: a test, a run, a source | `tools/test-sig.py` |
| `T.lic`, `T.copy`, `T.orig`, `T.up` | rights and provenance (section 3.3) | `CC-BY-4.0` |
| `COPYRIGHT` | the rights block in the onion, between `d3` and `T` (section 3.3) | records with © |
| `sig` | signature (section 7) | signed records only |

### 3.2 Rules

- **Read from the end.** The last comment that parses as JSON with a `T` is the tail. A foreign comment at the end stays part of the body (`nbMdSplit` in `md-tail.js`).
- **The onion.** New keys grow between `d3` and `T`; `T` always closes the tail.
- **The sum** `chk` is computed over the canon `id, title, tags, content, links`, with **the links sorted**, as in the core (`core/packet/codec.js` (CORE project): `links: [...].sort()`; the same in `nb_tools.py`, `make_tzip.py`, `node_complete.py`). JS sorts by UTF-16 code units, Python by code points; for keys without characters outside the BMP the order is the same. Files summed without sorting (`tools/tmd.py` before 3 Dec) are the previous dialect: their tails are rewritten, `ver` + 1. The tail itself is not covered by the sum. JS and Python give the same sum [fact: 4273 cases, `tools/test-nb-parity.py`].
- **Only a script writes the tail.** The body is never repaired; if the body was changed outside, on intake `ver` grows by 1 and the tag `edited` is set.
- A package without a tail is not valid: it is read, but it does not go into the approved set or into training.

### 3.3 Provenance and rights (common to every format of the family)

**The authorship scale** (`T.src`), accepted by the owner 3 Dec 2026:

| Value | Who | Visible mark in the text |
|---|---|---|
| `HU` | a human | none |
| `HY` | a human with a machine (the machine translated, edited, added) | machine-made parts marked ‡ |
| `AI` | a machine | ‡ |

Credibility is apart from authorship: `T.cred` = `fact` / `notfact` / `maybe` (three values, never two). "Checked by a run" is not an author but the ground of a fact: `cred: fact` and `ev` pointing to the test or the source.
The old values of `src` (`human`, `run`, `model`, branch L6, `fmt: 1`) are read as the previous dialect: `human` → `HU`, `model` → `AI`, `run` → `cred: fact` with `ev`.

**Rights keys of one record** (in `T`):

| Key | What | Example |
|---|---|---|
| `lic` | licence, SPDX identifier | `MIT`, `Apache-2.0`, `CC-BY-4.0`, `proprietary` |
| `copy` | copyright line | `(c) 2026 A. Lunev` |
| `orig` | where it came from: path or address and the sum of the source | `Appendix-E_as-received.html@sha256:7c24…` |
| `up` | for foreign code inside: project, version, licence | `{"name":"leaflet","ver":"1.9.4","lic":"BSD-2-Clause"}` |

Without `lic` the default holds: the record belongs to its `owner` (clause 9 of the constitution).

**The `COPYRIGHT` block** (the owner's form), in the onion between `d3` and `T`:

```
"COPYRIGHT":{"PROJECT":"Notizbuch","KIND":"FOSS","SCRIPT":"Apache-2.0","PROTOCOL":"MIT","FORMAT":"MIT","CONTENT":"CC-BY-4.0",
  "T":{"origin":"SOLOMON, 金符人, Grobleen; ✶; #A57C12","author_type":"HUMAN","inheritance":"EXPLICIT"}}
```

- One form for everyone, only the values change: in a firm's layer `origin` is the firm, for a user it is the user. `origin` means "the author of this atom".
- The author of the format is recorded once, in `ORIGIN`; every record refers to the format through `fmt` and does not repeat its author.
- The nested `T` inside `COPYRIGHT` does not disturb the reader: only the top-level `T` is the tail [fact: checked by parsing 3 Dec, `verify: ok`].

**The © tag** in `d3`: the record leaves only together with its attribution. The pair of §: the gateway never lets § out, and lets © out only whole. For records with © a signature `sig` is recommended: `chk` does not guard the tail, so `lic` and `copy` are guarded only by a signature.

## 4. `.t.txt`: a binary file as text

A picture, an archive or firmware travels inside a package as a **text** record: the body is the bytes in base64, the tail is the same as for `.t.md`, plus five keys: `enc` (only `base64`), `mime`, `size`, `sha256`, `name`; tag `bin`. Two independent checks: `chk` guards the text, `sha256` and `size` guard the bytes. Limit 8 MiB, a warning above 4 MiB.
[fact: `test-bin.py` 63 of 63, `test-bin-js.js` 17 of 17; the owner's run 26 Nov: a picture, a zip and 300 KB went package → notebook → export → package byte for byte.]
Status: ○ accepted into work (`PR-T-TXT-v0`).

## 4a. `.t.js`: a script with a passport of origin

Status: ☆ proposal, 3 Dec 2026.
Why: a component (a script, a layer, a foreign library) moves from project to project and carries with it **whose it is, under which licence and where it came from**. The same apple: the copyright is not lost in a separate LICENSE file that nobody copied.

### Form

The script as it is, then a line break, then **one** block comment of the form `/*! … */` holding the same tail as `.t.md` (the owner's decision 3 Dec 2026: the `/*!` form at once):

```
…the code…
/*!<!--{"d2":[],"d3":["js"],"T":{"ver":1,"mod":"…","chk":"sha256:…","fmt":2,"owner":"CS","src":"HY","title":"hello.js","lic":"MIT","copy":"(c) 2026 SlmWiki authors","orig":"CORE\/core\/packet\/codec.js@sha256:…"}}-->*/
```

- `/*! … */` hides the tail from JavaScript, and bundlers and minifiers by convention keep such "legal" comments; `<!--` and `-->` inside keep our sign of a tail, so the reader is the same, it only adds the frame `/*!` and `*/`.
- Inside the JSON the slash is written `\/` (valid JSON). So `*/` in the data cannot close the comment early.
- Read from the end: the last `/*!<!--` … `-->*/`. The sum `chk` by the same canon as `.t.md`: the body is the code.

### Rights and provenance

The keys `lic`, `copy`, `orig`, `up`, the `COPYRIGHT` block and the © tag are common to the whole family: section 3.3. Do not confuse: `src` says **who** wrote it (`HU`, `HY`, `AI`), `orig` says **where** the component came from. The marks § (closed) and ¥ (commercial) go into `d3`, and the gateway does not let such a component into an open export.

### Checked

[fact: run 3 Dec, `hello.t.js` with a tail holding `*/` in the data] Node 22 runs the file as a script and as a module (`require`, `import`), Chrome as `<script src>` and `<script type="module">`, no errors. The tail is read from the end, `verify: ok`, `*/` in the data does not break the comment.
[fact: 3 Dec, the form `/*!<!--…-->*/`: Node runs it as a script and through `require`, the tail is read, `verify: ok`.]
[maybe] That minifiers keep `/*!`: a common convention, not checked here (no esbuild or terser).
[not done] Reading `.t.js` in `nb_tools`: `split` looks for the end `-->`, a script needs the frame `/*!<!--` … `-->*/`.

## 4b. `.t.html`: a page with a passport

Status: ☆ proposal, 3 Dec 2026. First live example: `APPENDIX-E.t.html` (commit `82832191`, tag `appendix-e-v3`).

Form: the page as it is, up to and including `</html>`, then a line break, then **one** HTML comment with the tail, then a line break. The tail is the same as for `.t.md`; the body is the whole page. It is read by the same reader as `.t.md`: the last `<!--` … `-->`.

```
<!doctype html>
…
</html>
<!--{"d2":["APPENDIX-E-AUTHORSHIP","ORIGIN"],"d3":["©","appendix","forecast"],"T":{"ver":3,…,"fmt":2,"owner":"AL","src":"HU","lic":"CC-BY-4.0","copy":"(c) 2026 A. Lunev","orig":"Appendix-E_as-received.html@sha256:7c24…"}}-->
```

- A browser does not show the comment after `</html>`: the page looks ordinary.
- For people the authorship is also visible inside the page (header, footer, `<meta name="author">`); for machines it is in the tail.
- `<` and `>` inside the JSON are written `<` and `>`, so the tail cannot close the comment early.

[fact: 3 Dec, `APPENDIX-E.t.html`: `verify: ok`; Chrome opens it without errors; 19 citations in the text lead to their sources.]
[maybe] A program that re-saves the page (an editor, "save as") may drop the comment after `</html>`; not checked.

## 5. `.t.json`: the package

One JSON object that carries many records of any kind (`.t.md`, `.t.txt`). Every record inside carries **its own** tail, so it can be taken out of the package and its passport goes with it.

```
{
  "nb_package": 1,          sign of a package
  "kind": "plugin",         kind: plugin, theme, fat, all, mixed, transfer…
  "from": { "title": "SlmWiki", "subtitle": "v0.1", "at": "20261202162829253" },
  "settings": null,
  "tiddlers": {
    "PLG-scout": {
      "id", "title", "tags", "created", "modified", "history",
      "parsed": {
        "content": "…the body…",
        "links": [],
        "data": { "tags": "plugin", "tx": { …keys of a binary record… } },
        "tail": { "ver", "mod", "chk", "fmt", "owner", "public", "notebook" }
      }
    }
  },
  "sig": { … }              signature of the whole package, written last (if any)
}
```

Full example: `scout/PKG-scout_v0-1.t.json`. A package enters the notebook only through the gateway and its preview: nothing is stored before Apply; a package of layers applies only in Root.
Size: above about 90 KB or above ten components a transfer goes as `.t.zip`, not as one `.t.json` (the owner's rule, 3 Dec; a reading channel cut a 108 KB package at 100 KB).

## 6. `.t.zip`: the archive

An ordinary zip. Inside is the index `INDEX.t.md`: its body lists every file of the archive with its size and sha256, and its tail holds the sum of the index. Two checkers go with it:
- `verify.py` checks the tail of the index, every file and the sums of the records inside packages and notebooks;
- `verify.sh` (sh and sha256sum, runs in the Linux of the tab) checks the files only; `verify2.sh` also checks the tail of the index (`raw`, section 9).

`tzip/make_tzip.py` builds it: it cuts the layers out of a notebook into packages `packages/PKG-<name>.t.json` with the install order in `packages/index.txt`; without `--notebook` it builds the layers only.
[fact: `SlmWiki_layers_20261203.t.zip`, 12 files, 71 777 bytes; four forgeries caught by `verify.py`.]
[not a fact: `verify.sh` does not catch an index rewritten with a correct tail: it checks the files only.]

## 7. The signature: one for the whole family

`SIG-PKG-v0`. The key `sig`: in a record it lies in the tail between `d3` and `T`; in a package it is the last top-level key. Algorithms: `seal` (only "not changed"), `hmac` (a shared secret, ESP32 and Raspberry Pi), `ecdsa` (a private key on the device). Everything is signed, the tail included; the layout of the file (CRLF, spaces in the JSON) does not break the signature. The gateway checks on entry and writes the result into its journal; its own marks go into its journal, never into someone else's tail.
[fact: `tools/test-sig.py` 349 of 349; JS signs and Python checks, and the other way round.]
[maybe: the check inside the gateway itself is not written yet.]

## 8. Where the apple can lose its properties

Honestly, the limits:
- A program that **re-saves** a file and throws away HTML comments or re-lays out the JSON cuts off the tail [maybe: which programs do so, not checked]. Defence: the script sees a record without a tail and takes it in as a new version, not silently.
- An edit of the body outside does not break the file but changes the sum: the script notices and raises the version.
- The sum `chk` guards the content, not the tail. Only a signature gives authenticity of the tail.
- Records whose keys are digits only may be re-ordered by JSON parsing inside a package [not a fact: not seen in files our scripts write].

## 9. Decisions and what is open

The owner's decisions, 3 Dec 2026:
1. The authorship scale is accepted: `src = HU | HY | AI`; "checked by a run" is `cred: fact` + `ev`.
2. `.t.txt` is accepted with mark ○; the five keys stay in `T` (the assistant's recommendation, below).
3. The gateway and the signature `lvl: "test"` are postponed: they will be run on ESP32 under the next grant application.
4. The archive check: **one rule at every level**. What `verify.py` checks, `verify.sh` checks too.
5. `.t.js`: the `/*!<!--…-->*/` form at once.
6. The three levels for © are taken into work (○). Everything that rests on a signature (level ok for ©, refusing an unsigned foreign component, defence against a full forgery of an archive) waits for the decision on cryptography: `SIG-PKG v0` is still a draft.
7. The document is accepted with mark ○ (needs refinement); its name does not matter.

Why the five keys of `.t.txt` stay in `T`: `T` is the passport of the record's content (`chk`, `ver`, `mod`), and `size`, `sha256`, `mime`, `enc`, `name` are facts about the body too. Separate blocks of another nature (`sig`, `COPYRIGHT`) go into the onion. And it is already checked: keys in `T` survived import and export of the notebook (the owner's run 26 Nov).

Recommendation for point 6 (signature for ©), three levels, by our three-level check:
- a record with © **without a signature** is read and accepted, but the gateway sets ° (attention): "rights not confirmed"; it is not refused;
- for **foreign components** (`orig` or `up` from outside) a signature is required in official builds: otherwise anyone can rewrite `lic` and `copy`;
- for **own records** a signature is recommended, not required.

### Checked before acceptance (3 Dec 2026)

‡ [fact] marks rest on tests in the CORE project; those in `t2/` (branch `tools`) are in this repository and can be rerun.

`t2/test-t2.py` (branch `tools`): **48 of 48** [fact]. Reference reader `t2/nb_t2.py` (fmt 2) and `t2/verify2.sh`. The tests themselves were checked: three deliberately broken copies of the code fail 3, 2 and 2 tests.
- Dialects: `fmt: 1` is read as the older dialect (`human` → `HU`, `model` → `AI`, `run` → `cred: fact`); `fmt: 3` gives "newer dialect", unknown keys are kept, the file is not rewritten; `chk` does not depend on `fmt`.
- Formats: `.t.md`, `.t.html` (comments and `-->` inside the page and in the data), `.t.js` with `/*!` (`*/` and `-->` in the data); Node runs the script, `require` and `import`; a broken body is caught; the old frame `/*<!--` without `!` is not a tail.
- © on three levels: own without signature → ° attention; own with signature → ok; signed but `lic` rewritten → refuse (the sum `chk` stays intact: it does not guard the tail, confirmed); foreign without signature → ° in the ordinary profile, refuse in an official build; § never leaves, even signed; the signature also guards the `COPYRIGHT` block.
- The archive, one rule. A new key in the tail of the index, `raw`: sha256 of all bytes of the index before the tail line; both `sh` and Python compute it.

| Forgery | verify.py | verify2.sh |
|---|---|---|
| a file changed | caught | caught |
| a file and its index line changed, tail untouched | caught | caught (the old verify.sh let it pass) |
| index rebuilt, the sum of a record inside a file not fixed | caught | **passes**: `sh` cannot compute a record's `chk` without parsing JSON |
| everything rebuilt: record, index, `raw`, `chk` | passes | passes |
| the same, but the index was signed | signature `mismatch` or gone | |

Conclusion [fact by the tests]: without a key a forger can recompute any sum; only a signature catches a full forgery. One rule at every level means: the files against the index and the tail of the index (`raw`) are checked the same way everywhere; the sums of records inside files are an extra check where JSON can be parsed (the auditor); the defence against a full forgery is a signature, and a receiver that expects one refuses an archive without it.

## 10. What to do in the code (after the decisions)

- The specification is taken into work (○): `main`, `docs/spec/SPEC-T-FORMATS-v0.t.md` (this English translation ‡; the Russian original in the CORE project). The reference tools are in branch `tools`, folder `t2/` (`nb_t2.py`, `test-t2.py`, `verify2.sh`); each has an SPDX header (Apache-2.0) and an authorship mark (HY). Check: `python3 -I t2/test-t2.py t2`.
- `tools/tmd.py`: sort the links in the canon (`sorted(links)`), as the core does; rewrite the tails of the published files in one commit, `ver` + 1.
- `nb_tools.py` and `nb_tools.js`: read and check `.t.js` (frame `/*!<!--…-->*/`) and `.t.html`; write `fmt: 2`; mark a `fmt` above their own as "newer dialect".
- `core/packet/tail.js` (CORE project): the new values of `src` and the key `ev`; read the old values as dialect `fmt: 1`.
- The gateway: tag © (let out only whole), tag § (never let out).
- Tests for every point: the same sum in Python and JS, a broken tail is caught, the old dialect is read and never silently rewritten.
<!--{"d2": ["ORIGIN"], "d3": ["spec", "○"], "T": {"ver": 10, "mod": "20261203215927000", "chk": "sha256:23A522A30BC4567B", "fmt": 2, "owner": "AL", "src": "HY", "cred": "fact", "ev": "t2/test-t2.py 48/48", "title": "Package with a tail: the .t family (draft v0)", "lang": "en", "orig": "Russian original, CORE project claude/SPEC-T-FORMATS-v0.t.md ver 8", "prev": "sha256:23A522A30BC4567B", "edited_by": "CS"}}-->
