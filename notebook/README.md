# NotizBuch · clone4 beta

A notebook in one HTML file. A human and machines work in it together: the human decides, the machine proposes.
Core: `Core α4 pure` · logic `vL1.9.5` · design `vD2.9.3` · TakER `v1.2` · core sum `ED1AA1A84166CABF`.

## Two files, one source

| File | Where | What it is |
|---|---|---|
| `dist/NotizBuch-empty.html` | branch `main` | the empty clone: Constitution, base agreements, black-and-white base, English |
| `pages/index.html` | branch `pages` | the showcase: the same clone with the theme and the grant records |
| `pages/empty-<lang>.html` | branch `pages` | the empty clone per language; the showcase's Download button hands out the one in the current language |

Both are built by `build.py` from the same sources. The core sum must be the same in every output, or the build stops. Grant records and themes are not in the core sum, so an equal sum proves the core was not touched.

## Layout (branch `main`)

```
src/nbcore.js        the pure core: no DOM, no storage, no network; SHA-256 in plain JS
src/shell.html       the notebook around the core (interface, Knopf, TakER, network, exchange)
src/records/*.md     base records: CONSTITUTION, FORMAT, PROTOCOL, CORE_RULES, MARKERS-AGREEMENT, VOCABULARY, COPYRIGHT, LINEAGE (+ -RU layers)
lang/LANG-XX.md      language layers (one empty-<lang>.html is built per file)
themes/THEME-*.md    theme layers (the showcase uses THEME-NEON)
grant/*.md           grant records for the showcase only (notebook: grant); see grant/README.txt
build.py             builds dist/ and pages/
tests/test_clone.py  smoke test in Chrome
```

A record file is a JSON head line, a line `---`, then the body.

## Build, test, publish

```
python3 -I build.py
python3 -I tests/test_clone.py
git add -A && git commit -m "clone4 beta build" && git push
# showcase: copy pages/* to the branch `pages`
git switch pages && cp ../main/pages/* . && git add -A && git commit -m "showcase" && git push
```

Codeberg Pages is served from the branch `pages` at `https://<user>.codeberg.page/<repo>/`. With the git-pages server a webhook in the repository settings is needed for manual pushes.

## The core sum

The core sum covers CONSTITUTION, FORMAT, PROTOCOL and MARKERS-AGREEMENT. The owner pins it; every check compares against the pinned value, so a forgery with a recomputed checksum is caught. After an owner's change of the core in Root, the owner presses "Pin the current core sum" and downloads the HTML.

## Licences

SCRIPT Apache-2.0 · PROTOCOL MIT · FORMAT MIT · TAIL MIT · CONTENT CC-BY-4.0. Original author: A. Lunev (SOLOMON), see ORIGIN.
