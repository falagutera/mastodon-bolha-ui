# Changelog

All notable changes to Bolha UI. Versions follow [SemVer](https://semver.org/); releases are Git tags (`vX.Y.Z`).

## 2.5.0 — 2026-12-16

- Followers-only posts get a blue "Followers only" band ("Só seguidores" in Portuguese), in the same
  style as the local-only and self-destructing marks. The label itself comes from the fork
  (`.status__mark--followers`); the theme paints it solid blue with dark text (7.6:1).

## 2.4.0 — 2026-12-16

- The fork's "Local-only" and "Self-destructing" marks speak the same language as messages: a solid
  green or red band, edge to edge at the top of a post in the timelines, split in half when a post
  has both. Where the post sits inside something else (notifications, threads, quotes) the marks are
  solid pills. The hues are the fork's own (it tints those posts with them), with dark text, the same
  in every colour and scheme.

## 2.3.0 — 2026-12-16

- Messages say they are private instead of leaving it to be inferred from "Message". In
  notifications the header is a solid band in the colour, with a lock in place of the @, and
  "Message" reads "Private message" (English) or "Mensagem privada" (Portuguese); "Private reply"
  keeps its own words. Messages in the timelines, the notifications and the conversations column get
  a stronger tint and a thin ring in the colour; local-only and expiring posts keep their tint and
  get the ring.

## 2.2.1 — 2026-12-10

- Notifications of messages are tinted whole, header included ("Message", "Private reply"), with
  the header in the colour; 2.2.0 only tinted the post under it.

## 2.2.0 — 2026-12-10

- Markdown headings: the line under H1 and H2 takes the colour again, as in 1.x (on Mastodon 5 it
  had turned into the neutral border).
- Messages (direct visibility) are a tinted card again, as in 1.x, in the timelines, the
  notifications and the conversations column, with the "private mention" label in the colour.
  Mastodon 5 only draws a faint envelope pattern there. Local-only and expiring posts keep their own tint.

## 2.1.1 — 2026-12-02

- Same theme as 2.1.0. The 2.1.0 pipeline could not start (a CI line YAML read as a map), so it has
  no release tarball: install 2.1.1.

## 2.1.0 — 2026-12-02

- New variant, **Bolha UI Expanded** (`bolha-ui-expanded`): the same theme and eight colours with
  10px between the columns of the advanced web interface, as in Mastodon 4.x (Mastodon 5 has 4px).
  Pick it in Preferences › Appearance; *Bolha UI* keeps Mastodon 5's spacing.
- `install.sh` adds and removes both entries in `config/themes.yml`; `dist/bolha-ui-expanded.css` is
  the plain-CSS build of the variant.

## 2.0.2 — 2026-12-02

- Same theme as 2.0.0. The pipelines of the 2.0.0 and 2.0.1 tags failed (a CI check, then a
  stale `dist/`), so neither has a release tarball: install 2.0.2.

## 2.0.1 — 2026-12-02

- Not released (its pipeline failed).

## 2.0.0 — 2026-12-02

For Mastodon 5 only (Mastodon 4.6 and 4.7 stay on 1.2). A new look on top of the new web interface.

- One theme, eight colours, picked in Preferences › Appearance: yellow (the default), orange, red,
  cherry, purple, lagoon, green and graphite. Each has light, dark and high contrast.
- **Breaking:** "Bolha UI GCN" is gone; it is now the red colour, with the same reds (see "Upgrading from 1.x" in the README).
- The colour tints the page around the columns and the neutrals; the current tab and the current page
  are solid bubbles; Ubuntu for text and headings, without the mono uppercase titles of 1.x.
- Far fewer rules: each colour sets Mastodon's own `--base-color-*` variables and the rest follows.
- The palette is generated (`scripts/palette.py`) and CI checks its contrast (WCAG AA).
- `install.sh` replaces a 1.x install and refuses to run on Mastodon 4.

## 1.2.0 — 2026-11-12

- Versions follow the bolha standard: `X.Y.Z-BUILD`, where `BUILD` is the GitLab pipeline number
  of the release. Each `vX.Y.Z` tag publishes a release tarball with that version built in; a copy
  from git or a tag archive shows `X.Y.Z-dev`.
- The theme carries its version: anything with the class `bolha-ui-version` shows
  "Bolha UI X.Y.Z-BUILD" (the bolha.us fork shows it in the sidebar footer). `install.sh` prints it.

## 1.1.0 — 2026-11-12

- Tinted surfaces: the accent (yellow, or red in GCN) is mixed into a few backgrounds so the
  controls stand out. Stronger tint on the search box and the notification filter bar (the selected
  filter is a plain card-coloured tab), softer tint on the compose footer and the
  "Filtered notifications" banner, now a rounded card. The compose toolbar icons and the
  visibility/language chips take the accent too. Light, dark and high contrast.

## 1.0.2 — 2026-11-09

- Markdown headings and quotes in posts: the line under headings and the bar beside quotes are a
  stronger yellow (red in GCN), easier to see in light and dark.

## 1.0.1 — 2026-11-09

- The compose drawer scrolls again when the text box grows (for example when editing a post with
  attachments): the drawer card no longer cuts off its own scrollbar.

## 1.0.0 — 2026-11-09

First release, running on bolha.us and jornalismo.social.

- Two themes: **Bolha UI** (yellow) and **Bolha UI GCN** (red), for Mastodon 4.7.
- Light, dark and high contrast, following each person's appearance settings.
- Ubuntu and Ubuntu Mono bundled (latin and latin-ext); the "use system font" preference still wins.
- Advanced web interface: columns as cards, mono column headers, pill buttons and tabs, the instance
  mascot centred at the bottom of the compose drawer without the zig-zag.
- `install.sh` to install, update or remove it in a Mastodon source tree (`--dry-run`, `--uninstall`).
- Plain-CSS builds in `dist/` for custom CSS or Stylus.
