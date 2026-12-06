# gamefeelstudio.com

Source of the GameFeel Studio website: the home page and one documentation page per plugin.

The site is served by nginx in the `gamefeel-studio` Docker container on the NAS, from
`/share/Web/gamefeel-studio/current`, a link to one folder of `releases/`. `nginx/default.conf` is a copy of
the container's configuration, for reference.

## Deploy

Commit, then run:

```powershell
.\deploy.ps1
```

It uploads the committed site as `releases/<commit>`, points `current` at it and restarts the container
(sudo asks for the NAS password). To roll back, point `current` at an earlier release and restart the container.
