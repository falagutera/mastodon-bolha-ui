# Bolha UI for Mastodon

A warm, friendly theme for Mastodon 5's web interface, made for [bolha.us](https://bolha.us) and the
other [bolha.io](https://bolha.io) communities. One theme, eight colours: each one tints the page
around the columns, the current page is a solid bubble, and text and titles are set in Ubuntu.

It works in the **single column** layout, in the **advanced web interface** (many columns) and on
phones, in **light, dark and high contrast**, following each person's own appearance settings.

[Português](README.pt-BR.md) · Website: [ui.bolha.us](https://ui.bolha.us/en/)

![Bolha UI, yellow, dark, single column](screenshots/home-dark.png)

| Light | On the phone |
|---|---|
| ![Bolha UI, yellow, light](screenshots/home-light.png) | ![Bolha UI on the phone: yellow light and lagoon dark](screenshots/phone.png) |

![The eight colours, light and dark](screenshots/colours.png)

| Advanced interface, light | Advanced interface, dark |
|---|---|
| ![Advanced interface, light](screenshots/advanced-light.png) | ![Advanced interface, dark](screenshots/advanced-dark.png) |

<sub>Screenshots of a test server running the bolha.us fork of Mastodon, with made-up people and
posts. The exact times, the coloured visibility icons and the card in the sidebar come from the fork,
not from the theme.</sub>

## Contents

- [What you get](#what-you-get)
- [Install](#install)
- [Upgrading from 1.x](#upgrading-from-1x)
- [Versions](#versions)
- [Architecture](#architecture)
- [Testing and security](#testing-and-security)
- [Credits and licence](#credits-and-licence)

## What you get

- **Eight colours** in one theme: yellow (the default), orange, red, cherry, purple, lagoon, green and
  graphite, picked in *Preferences › Appearance*.
- **Two variants**: *Bolha UI*, with Mastodon 5's spacing, and *Bolha UI Expanded*, the same theme with
  10px between the columns of the advanced web interface (Mastodon 5 has 4px; 4.x had 10px).
- **Light, dark and high contrast** in each colour: the theme follows the colour scheme and contrast
  each person picks (or their system's). CI checks the contrast of the palette (WCAG AA, 4.5:1).
- **Ubuntu and Ubuntu Mono**, bundled with the theme, so everyone sees the same type. People who
  turn on *Use system's default font* get their system font, as usual.
- **Small and upgrade-friendly**: one block of variables per colour and a handful of rules on top of
  Mastodon's default theme, so a Mastodon upgrade rarely breaks it.
- For **Mastodon 5** (developed on 5.0.0-rc.3). Mastodon 4.6 and 4.7 stay on
  [Bolha UI 1.2](https://gitlab.gutocarvalho.net/open/bolha/mastodon-bolha-ui/-/tree/v1.2.0).

## Install

There are three ways, from the most complete to the quickest.

### 1. As a theme on your server (recommended)

You need shell access to the server's Mastodon source tree (a standard
[from-source install](https://docs.joinmastodon.org/admin/install/), usually `/home/mastodon/live`).

```sh
# as the mastodon user
cd ~
curl -fsSL "https://gitlab.gutocarvalho.net/open/bolha/mastodon-bolha-ui/-/jobs/artifacts/v2.1.1/raw/mastodon-bolha-ui.tar.gz?job=release" | tar -xz
./mastodon-bolha-ui-2.1.1-*/install.sh ~/live

cd ~/live
RAILS_ENV=production bundle exec rails assets:precompile
exit

# as root
systemctl restart mastodon-web mastodon-sidekiq mastodon-streaming
```

`install.sh` copies the theme into `app/javascript/styles`, the fonts into `app/javascript/fonts`,
the theme names into `config/locales` and adds two entries (`bolha-ui` and `bolha-ui-expanded`) to `config/themes.yml`. It touches nothing
else. It stops, changing nothing, if the tree is not Mastodon 5. Run it with `--dry-run` first to see what it
would do, and with `--uninstall` to remove it.

Then:

- **Each person** picks *Bolha UI*, and then a colour, in *Preferences › Appearance*.
- **To make it the default** for visitors and new accounts: *Administration › Server settings ›
  Appearance › Default theme*.

**Updating Mastodon:** the theme lives in files Mastodon doesn't ship, so `git pull`/`git checkout`
of a new version keeps them, except for `config/themes.yml`. If Git complains about it, stash, check
out the new version and run `install.sh` again. Then precompile and restart as usual.

### 2. With Docker

The official images have their assets built in, so the theme needs its own image, built from the
Mastodon source with the theme added:

```sh
git clone https://github.com/mastodon/mastodon.git && cd mastodon
git checkout v5.0.0                      # the version you run
curl -fsSL "https://gitlab.gutocarvalho.net/open/bolha/mastodon-bolha-ui/-/jobs/artifacts/v2.1.1/raw/mastodon-bolha-ui.tar.gz?job=release" | tar -xz -C ..
../mastodon-bolha-ui-2.1.1-*/install.sh .
docker build -t my-registry/mastodon:v5.0.0-bolha-ui .
```

Use that image for the `web` and `sidekiq` services (the `streaming` image doesn't change), then pick
the theme as in option 1.

### 3. As custom CSS (no server access needed)

Admins can paste the plain-CSS build into *Administration › Server settings › Appearance › Custom
CSS*: [`dist/bolha-ui.css`](dist/bolha-ui.css), or [`dist/bolha-ui-expanded.css`](dist/bolha-ui-expanded.css)
for the wider columns gap. It has the eight colours; what shows is yellow, unless
the page is already on a colour with the same name. It applies to everyone, on top of whatever theme each person uses.

The same file works as a personal style with a browser extension such as
[Stylus](https://github.com/openstyles/stylus), for any Mastodon 5 server.

This way has no bundled fonts (Mastodon doesn't allow fonts from other sites): Ubuntu shows where it
is installed, the system font elsewhere.

## Upgrading from 1.x

Run the 2.x `install.sh` on the Mastodon 5 tree: it removes the files and the two `themes.yml` entries
of 1.x. *Bolha UI GCN* no longer exists; it is now the red colour, with the same reds. Accounts that
picked one of the old themes are moved by a script in the repository:

```sh
# from the Mastodon tree, after the upgrade
RAILS_ENV=production bundle exec rails runner /path/to/scripts/migrate-1.x.rb            # only counts
APPLY=1 RAILS_ENV=production bundle exec rails runner /path/to/scripts/migrate-1.x.rb    # changes the accounts
```

It also moves accounts from Tangerine UI to the closest colour, for servers that are replacing it, and
leaves accounts on any other theme alone. It is not in the release tarball: take it from the repository.

## Versions

Versions look like `X.Y.Z-BUILD`. `X.Y.Z` is in the `VERSION` file and follows SemVer, and `BUILD` is
the GitLab pipeline number of the release. Each `vX.Y.Z` tag publishes a release tarball (the
`release` job's artifact, kept forever) with that version built in; the install commands above use
it. A copy from `main` or from a plain tag archive shows `X.Y.Z-dev`.

The theme carries its version in `--bolha-ui-version`: anything with the class `bolha-ui-version`
shows "Bolha UI X.Y.Z-BUILD" (bolha.us shows it in the sidebar footer), and `install.sh` prints it.

What changed in each version is in [CHANGELOG.md](CHANGELOG.md). Add an entry when you bump
`VERSION`: CI fails without it.

## Architecture

Why it exists: bolha.us used [Tangerine UI](https://github.com/mattbirchler/TangerineUI-for-Mastodon),
a full stylesheet of around 9,000 lines laid over Mastodon. It looks great, but every Mastodon release
can rename a class and break it, and features of our own had to fight it. Mastodon 4.6 and later
describe their look with design tokens (`--color-bg-primary`, `--color-text-brand`…), and Mastodon 5 derives most of them from a few base colours
(`--base-color-bg`, `--base-color-bg-accent`…). Bolha UI sets those and adds only what they can't reach.

How it works, step by step:

1. `scripts/palette.py` holds the eight colours. It works out every shade in OKLCH, checks the contrast
   and writes `_palette.scss`: one block of `--base-color-*` per colour, scheme and contrast. Red uses the
   exact tones of the gcn family instead of generated ones.
2. `config/themes.yml` lists the colours. Mastodon 5 shows them in *Preferences › Appearance* and sets
   `data-theme-color`, `data-color-scheme` and `data-contrast` on the page from each person's preferences.
3. `bolha-ui.scss` loads Mastodon's own `application.scss` (the default theme), then the fonts, the palette
   and `_theme.scss`.
4. `_theme.scss` has the few rules that variables don't reach: the solid bubbles of the current tab and
   page, the fonts, focus rings, text selection and the mascot's background.

| Path | What |
|---|---|
| `src/app/javascript/styles/bolha-ui.scss` | the theme, as listed in `config/themes.yml` |
| `src/app/javascript/styles/bolha-ui-expanded.scss` | the Expanded variant: the theme plus `_expanded.scss` |
| `src/app/javascript/styles/bolha-ui/_expanded.scss` | the wider gap between the columns of the advanced interface |
| `src/app/javascript/styles/bolha-ui/_palette.scss` | the eight colours, generated by `scripts/palette.py` |
| `src/app/javascript/styles/bolha-ui/_theme.scss` | the component rules |
| `src/app/javascript/styles/bolha-ui/_fonts.scss` | `@font-face` for Ubuntu and Ubuntu Mono |
| `src/app/javascript/fonts/bolha-ui/` | the woff2 files (latin, latin-ext) and their licence |
| `src/config/locales/bolha-ui.yml` | theme and colour names in the preferences |
| `dist/` | plain-CSS build for custom CSS / Stylus (`scripts/build-dist.sh`) |
| `install.sh` | installs or removes the theme in a Mastodon tree |
| `site/` | [ui.bolha.us](https://ui.bolha.us), the theme's page (`python3 site/build.py`, GitLab Pages) |

## Testing and security

Every push runs, in GitLab CI:

- **sass**: the theme compiles with Dart Sass (Mastodon's `application.scss` replaced by a stub).
- **palette**: `scripts/palette.py --check`, the contrast of every colour in light, dark and high contrast,
  and that `_palette.scss` is up to date.
- **dist**: `dist/` matches the sources (`scripts/build-dist.sh --check`).
- **install**: `scripts/test-install.sh` installs into a throwaway fake Mastodon tree, installs again
  (nothing duplicated), checks that `--dry-run` changes nothing and that `--uninstall` brings the tree
  back to how it was.
- The shared security stage: gitleaks (secrets) and trivy block the pipeline; shellcheck, yamllint,
  semgrep and poutine report.

The theme is only CSS and fonts: no JavaScript, nothing that talks to other servers, and the custom
CSS build works inside Mastodon's default content security policy. `install.sh` only writes the theme's
own files and its entry in `config/themes.yml` in the directory you give it.

To report a security problem, write to contato@gutocarvalho.net.

## Credits and licence

- Theme: © Guto Carvalho and the bolha.io community, [AGPL-3.0](LICENSE), like Mastodon.
- [Ubuntu and Ubuntu Mono](https://design.ubuntu.com/font) by Dalton Maag for Canonical, under the
  [Ubuntu Font Licence 1.0](src/app/javascript/fonts/bolha-ui/LICENCE.txt), woff2 files from
  [Fontsource](https://fontsource.org).
- Inspired by [Tangerine UI](https://github.com/mattbirchler/TangerineUI-for-Mastodon) by
  Nileane and Matt Birchler, which showed how much a theme can do for Mastodon.

Part of the [bolha.io](https://bolha.io) open source projects: [opensource.bolha.io](https://opensource.bolha.io).
