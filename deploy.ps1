# Manual deploy, from the local network. Pushing to main deploys automatically (.github/workflows/deploy.yml).
# Uploads HEAD to the NAS, where nas/receive-release.sh publishes it as releases/<commit> and points current at it.
# Usage: .\deploy.ps1    (the working tree must be committed)

$ErrorActionPreference = 'Stop'

$NasHost = 'BasicRem@192.168.1.162'
$NasKey  = Join-Path $HOME '.ssh\pa_nas'
$Receive = '/share/Web/gamefeel-studio/bin/receive-release.sh'

Set-Location $PSScriptRoot

if (git status --porcelain) { throw 'Commit your changes first: the NAS must only serve committed versions.' }
$Commit = (git rev-parse --short HEAD).Trim()

# cmd pipes the tar as bytes; Windows PowerShell would re-encode it as text.
$Tar = Join-Path $env:TEMP "gamefeel-site-$Commit.tar"
node (Join-Path $PSScriptRoot 'nas\package-release.mjs') $Tar HEAD
if ($LASTEXITCODE -ne 0) { throw 'Release packaging failed.' }
cmd /c "ssh -o IdentitiesOnly=yes -i `"$NasKey`" $NasHost `"$Receive $Commit`" < `"$Tar`""
$Published = $LASTEXITCODE
Remove-Item $Tar
if ($Published -ne 0) { throw 'Deploy failed.' }
