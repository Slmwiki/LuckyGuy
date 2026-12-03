# Knopf 3.0 (TiddlyWiki 5.4.x edition)

Knopf is a control panel on top of a wiki: two round buttons, **AI** (opens a fan of actions) and the button ⁘ (quick note). It is built from wikitext and CSS only: no plugins, no JavaScript. This is the final TiddlyWiki edition, version 3.0. Knopf itself goes on, outside TiddlyWiki, in the Notizbuch line (branch `main`); the TiddlyWiki 5.x edition is not developed or supported any more.

The package is `knopf30-en.json`: interface texts, comments and the built-in inventory are in English. The English version was made from the Russian original by machine translation (‡) and has not been reviewed by the author yet. The Russian original is not published here.

## What you get

- A fan of actions (button **AI**): Hub, Note, Files.
- The Hub: a left panel with tabs **Audit**, **Settings**, **Design**.
- **Settings**: integration layers, each one off until you switch it on; a disabled layer is neither read nor changed by Knopf.
- **Design**: day / system / night mode, palettes (Terracotta, Nature, Green, Black, Neo-brutalism), filters (Glass, Moss, Paper), button shape and size, which side the fan sits on (mirrored for left-handed use).
- The principles live in the settings panels: everything is a table of tagged tiddlers, nothing is hard-coded in the interface.

Versions: logic `3.0`, design `3.0` (they grow separately, in steps of 0.1).

## Quick access: the idea behind the button

- **Always at hand.** The two buttons sit in the bottom corners, over the page, so the notebook never has to be left to reach a function. One tap opens the fan or the Note panel; Esc or a tap on the dimmed background closes it.
- **Left or right thumb.** The side of the fan is a setting (Design → AI fan); the button ⁘ goes to the opposite side. Size (S/M/L) and shape (circle, rectangle, pill) are settings too, so the buttons can be fitted to the hand and the screen.
- **Works on top of the application.** Knopf is a layer over the page: it does not replace the wiki's own interface and can be switched off by removing its tiddlers.
- **Talks straight to the core.** There is no plugin and no JavaScript of its own: panels and buttons are TiddlyWiki wikitext that reads and writes tiddlers directly (for example the Note panel appends to today's journal tiddler). What is open, the draft and every setting are ordinary tiddlers (`$:/state/knopf/…`, `$:/config/knopf/…`).
- **Continuity.** The settings panels already work as a table of tagged records (`ai-action`, `ai-panel`, `ai-tab`, `ai-layer`, `ai-theme`): the interface is drawn from the table, the same principle as in the Notizbuch primitives. The button goes on developing outside TiddlyWiki in that line.

## Install

Needs TiddlyWiki 5.4.x (written and tested on 5.4.1).

1. Open your wiki in the browser.
2. Drag `knopf30-en.json` into the wiki window (or use Tools → Import).
3. In the import list keep all 43 `$:/knopf/…` tiddlers ticked and press **Import**.
4. Save the wiki and reload the page. The buttons appear at the bottom corners.

Every record is an ordinary tiddler, so nothing else is needed. The package has 43 tiddlers; the 44th record in the author's export, `$:/config/knopf/theme/sizeidx`, is a personal setting and is not part of the package.

## Remove

Delete every tiddler whose title starts with `$:/knopf/`, then the settings `$:/config/knopf/…` and the state `$:/state/knopf/…` if they exist.

## How it works

1. `$:/knopf/include` is a page template. It reads the settings (`data-mode`, `data-palette`, `data-filter`, `data-glass`, `data-shape`, `data-size`, `data-fabside`) and includes `fab` and `quick`.
2. `fab` is the AI button and its fan; the fan is built from tiddlers tagged `ai-action`.
3. `quick` is the button ⁘; it opens and closes the Note panel.
4. `panels` builds the panels from tiddlers tagged `ai-panel`; the tiddler text is the panel content.
5. What is open is stored in `$:/state/knopf/active` (`menu`, a panel name, or empty). Esc and a click on the dimmed background close it. Only one panel is open at a time.
6. The Hub is the left panel with tabs; tabs are tiddlers tagged `ai-tab`.

Tags: `ai-action` (fan button), `ai-panel` (panel), `ai-tab` (Hub tab), `ai-audit` (section of the Audit tab), `ai-layer` (layer in Settings, with a switch), `ai-theme` (palette), `ai-filter` (filter material).

Fields: `caption`, `icon`, `side` (`left`, `right`, `modal`), `order`, `panel`, `open`, `enabled`, `palette`, `filter`.

To add your own panel, create a tiddler with the tag `ai-panel`; to add a layer, tag it `ai-layer`.

## Screenshots

Screenshots with different design themes are in the folder `screens/`: the Note panel in the night and paper themes, Design tab, Audit tab with the built-in inventory. They show the Russian original interface running in a stock TiddlyWiki page (the address bar is kept on purpose: it is the TiddlyWiki site itself); the English package has the same layout.

## Verify

`sha256sum -c SHA256SUMS` checks the package as stored in the repository.

## Licence and provenance

Knopf 3.0 is wikitext and CSS that runs inside TiddlyWiki (BSD-3-Clause, Jeremy Ruston and contributors). TiddlyWiki is not copied here. The licence of the Knopf package is not decided yet; names and marks (SlmWiki, Notizbuch, Knopf, NB-) are not licensed. Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).
<!--{"d2": ["README", "GLOSSARY"], "d3": ["knopf", "readme", "en"], "T": {"owner": "AL", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "Knopf 3.0 (TiddlyWiki 5.4.x edition)", "src": "HY", "ver": 5, "mod": "20261203215038000", "chk": "sha256:A61AFB874141F184", "prev": "sha256:A61AFB874141F184", "edited_by": "SLM"}}-->
