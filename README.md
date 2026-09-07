# squz.com

The Squz studio site: a hub at `/` linking every shipped app, plus each app's
privacy policy and support pages. Served by GitHub Pages from `main`.

| Path | Serves |
|------|--------|
| `/` | studio hub — links Your World, Esfera Chess, MultiMaze |
| `/yourworld/`, `/privacy.html`, `/support.html` | Your World |
| `/esfera/` | Esfera Chess |
| `/multimaze/` | MultiMaze |

`docs/app-store-urls.md` records which of these URLs each app's App Store
Connect entry must point at. Run `make check` before committing: it fails if a
page references a path the site cannot serve, or offers a contact address the
domain cannot receive.
