# diagram

An agent skill that draws architecture pictures with D2. Users install only `skills/diagram/`, so everything the skill needs at run time stays in that folder.

- `scripts/check.sh` lints the scripts and draws every example; CI runs it. Run it after a change to `style.d2`, `render.sh`, `check.mjs` or an example. It needs `d2`, `shellcheck` and a browser (`CHROME=/path/to/browser`).
- D2 versions lay out pictures differently. CI pins one version with its checksum in `.github/workflows/check.yml`, and Dependabot does not update it.
- `images/private-bucket.png` was drawn with D2 0.10.1. D2 0.11 and 0.12 draw its source wider than 3:1, so do not redraw it with those.
- `check.sh` writes no picture into the repo. After a change to an example, redraw its copies by hand: the SVG files in `examples/outbox/` and the PNG files in `images/`.
- AWS icons never go into git: AWS owns them. `render.sh` downloads them into `skills/diagram/icons/`, which git ignores.
