# gamefeelstudio.com

Source of the GameFeel Studio website: the home page and one documentation page per plugin.

The site is served by nginx in the `gamefeel-studio` container on the NAS, from
`/share/Web/gamefeel-studio/current`, a link to one folder of `releases/`. `nas/docker-compose.yml` is the GameFeel
stack (this site, the courses and their own Cloudflare tunnel `gamefeel-nas`), installed in
`/share/CACHEDEV1_DATA/gamefeel` and started with `sudo sh setup.sh` there. `nginx/default.conf` is a copy of the
site's nginx configuration, for reference.

## Deploy

Push to `main`: the Deploy workflow publishes the commit through the Cloudflare tunnel. Its deploy key can only run
`nas/receive-release.sh` (installed on the NAS in `/share/Web/gamefeel-studio/bin/`), which unpacks the commit as
`releases/<commit>` and points `current` at it. nginx picks it up at once.

From the local network, `.\deploy.ps1` does the same with your own key.

To roll back, run the workflow again on an earlier commit, or point `current` at an earlier release.
