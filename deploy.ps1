# Deploys the committed site to the NAS: uploads HEAD as releases/<commit>, points current at it, restarts the container.
# Usage: .\deploy.ps1    (from any folder; the working tree must be committed)

$ErrorActionPreference = 'Stop'

$NasHost   = 'BasicRem@192.168.1.162'
$NasKey    = Join-Path $HOME '.ssh\pa_nas'
$SiteRoot  = '/share/Web/gamefeel-studio'
$Docker    = '/share/CACHEDEV1_DATA/.qpkg/container-station/bin/docker'
$Container = 'gamefeel-studio'
$SiteUrl   = 'https://gamefeelstudio.com/'

$Ssh = @('-o', 'IdentitiesOnly=yes', '-i', $NasKey, $NasHost)

Set-Location $PSScriptRoot

if (git status --porcelain) { throw 'Commit your changes first: the NAS must only serve committed versions.' }
$Commit  = (git rev-parse --short HEAD).Trim()
$Release = "$SiteRoot/releases/$Commit"

& ssh @Ssh "test ! -e $Release"
if ($LASTEXITCODE -ne 0) { throw "$Release already exists on the NAS." }

# git archive leaves out the files marked export-ignore in .gitattributes (this script, nginx/, README.md).
# cmd pipes the tar as bytes; Windows PowerShell would re-encode it as text.
$Tar = Join-Path $env:TEMP "gamefeel-site-$Commit.tar"
git archive --format=tar -o $Tar HEAD
cmd /c "ssh -o IdentitiesOnly=yes -i `"$NasKey`" $NasHost `"mkdir -p $Release && tar -xf - -C $Release`" < `"$Tar`""
$Uploaded = $LASTEXITCODE
Remove-Item $Tar
if ($Uploaded -ne 0) { throw 'Upload failed.' }

& ssh @Ssh "cd $SiteRoot && ln -sfn releases/$Commit current && readlink current"
if ($LASTEXITCODE -ne 0) { throw 'Could not switch current.' }

# The container only sees the new release after a restart. sudo asks for the NAS password.
& ssh -t @Ssh "sudo $Docker restart $Container"
if ($LASTEXITCODE -ne 0) { throw "Restart failed: restart $Container in Container Station." }

Write-Host "Deployed $Commit. Previous releases stay in $SiteRoot/releases: point current back at one to roll back."
Write-Host "Live: $SiteUrl"
