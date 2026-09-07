# App Store Connect URLs

App Store Connect holds each app's **Privacy Policy URL** and **Marketing /
Developer Website URL**, and nothing in this repo can change them — they are
metadata entered in Connect. That makes them a second source of truth for
URLs this repo serves, and they have already drifted: Your World's published
privacy-policy URL is `http://blog.squz.com/privacy-policy/`, and
`dig blog.squz.com +short` is empty — the subdomain does not resolve, so every
privacy-policy tap on Your World's listing hits nothing, while the real,
correct policy has been live at `https://squz.com/privacy.html` all along.

This file is the intended state. `make check` verifies that every path listed
below exists in the repo; a human must verify that Connect matches it.

| App | Store ID | Privacy Policy URL | Developer Website URL |
|-----|----------|--------------------|-----------------------|
| Your World | `id412566625` | `https://squz.com/privacy.html` | `https://squz.com/yourworld/` |
| Esfera Chess | `id411270782` | `https://squz.com/esfera/privacy.html` | `https://squz.com/esfera/` |
| MultiMaze | `id355300331` | `https://squz.com/multimaze/privacy.html` | `https://squz.com/multimaze/` |

## Outstanding

- [ ] Your World: change the Connect privacy-policy URL from
      `http://blog.squz.com/privacy-policy/` to `https://squz.com/privacy.html`,
      and the developer website to `https://squz.com/yourworld/`.
      Verified how: open the listing and confirm the privacy link resolves.
- [ ] MultiMaze: confirm the Connect developer website is
      `https://squz.com/multimaze/` (it previously pointed at `/`, which was a
      Your World page).

Do not retire an entry above by editing this table alone — change it in
Connect first, then record it here.
