# gamefeelstudio.com

Source of the GameFeel Studio website: the home page and product pages for the plugins. FirePlay’s product page links to its full reference at `fireplay/docs/`.

The home page showcases only the plugins. Public courses live separately at
`https://cours.gamefeelstudio.com/`; instructor editions remain protected by Cloudflare Access at
`https://admin-cours.gamefeelstudio.com/`. Both services are part of the GameFeel NAS stack.

`assets/plugins/` contains the original `Resources/Icon128.png` assets from the FirePlay,
KeyboardAutoLayout and EasyInputRebind plugin repositories. `assets/home.css` provides the shared theme and navigation.
`assets/plugins.css` styles the product introductions and adapts each reference to that theme.
The site follows the system color scheme and offers a theme switch; an explicit choice is
saved in local storage. Its theme is applied before the stylesheet to avoid a bright initial frame.
Contact links use `contact@gamefeelstudio.com`.
Both deployment paths run `nas/package-release.mjs`, which gives the CSS, theme script and logo
content-hashed filenames in the published archive. This prevents a cached stylesheet from an
earlier release from overriding a newer theme. Source filenames stay stable in the repository.

The selected logo is the standalone Outfit/Allura wordmark with an orange square at the end.
`assets/brand/gamefeel-logo.svg` contains outlined letters and inherits the page's text color;
no font download is needed for the logo. It appears in the header and footer. Exported versions
for light/dark backgrounds, PNGs, source geometry and reproduction instructions live in `design/brand/`.

MoneyBot remains deployed separately from its own repository and data directory. Its public address is
`https://moneybot.gamefeelstudio.com/`, routed by the `gamefeel-nas` tunnel to `http://moneybot:4175`
on the shared Docker network. Its Cloudflare Access application and restricted policy are active;
the NAS is configured with `MONEYBOT_PUBLIC_ORIGIN=https://moneybot.gamefeelstudio.com`.
MoneyBot must not be copied into this public static site or started as a second instance.

The site is served by nginx in the `gamefeel-studio` container on the NAS, from
`/share/Web/gamefeel-studio/current`, a link to one folder of `releases/`. `nas/docker-compose.yml` is the GameFeel
stack (this site, the courses and their own Cloudflare tunnel `gamefeel-nas`), installed in
`/share/CACHEDEV1_DATA/gamefeel` and started with `sudo sh setup.sh` there. `nginx/default.conf` is a copy of the
site's nginx configuration, for reference.

## Deploy

Push to `main`: the Deploy workflow publishes the commit through the Cloudflare tunnel. Its deploy key can only run
`nas/receive-release.sh` (installed on the NAS in `/share/Web/gamefeel-studio/bin/`), which unpacks the commit as
`releases/<commit>` and points `current` at it. nginx picks it up at once.

From the local network, `.\deploy.ps1` does the same with your own key (Git, Node.js, tar and SSH required).

To roll back, run the workflow again on an earlier commit, or point `current` at an earlier release.
