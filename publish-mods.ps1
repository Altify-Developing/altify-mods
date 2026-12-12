# Publishes the maintainer's current Altify mod DLLs as one release of Altify-Developing/altify-mods.
# Run on the maintainer's PC only. It reads the plugins the game loads, adds the trainer core given
# by -CorePath (a build WITHOUT the embedded data lists, never the installed embed build), writes
# manifest.json with SHA-256 hashes, commits it and creates a GitHub release with the DLLs attached.
param(
    [Parameter(Mandatory)] [string] $CorePath,
    [string] $PluginDir = "$env:LOCALAPPDATA\CNF-Larp-AMD\mods\worldsmith\plugins",
    [string] $Tag = ("mods-" + (Get-Date -Format 'yyyy.MM.dd-HHmm')),
    [hashtable] $Versions = @{},
    [hashtable] $Sources = @{}
)
$ErrorActionPreference = 'Stop'
$repo = 'Altify-Developing/altify-mods'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$stage = Join-Path $here 'stage'
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $stage | Out-Null

$files = @(Get-ChildItem $PluginDir -Filter *.dll) + @(Get-Item $CorePath)
$mods = foreach ($f in $files) {
    $name = if ($f.FullName -eq (Get-Item $CorePath).FullName) { 'worldsmith_core.dll' } else { $f.Name }
    Copy-Item $f.FullName (Join-Path $stage $name)
    $id = [IO.Path]::GetFileNameWithoutExtension($name)
    [ordered]@{
        id      = $id
        file    = $name
        kind    = if ($name -eq 'worldsmith_core.dll') { 'core' } else { 'plugin' }
        version = $Versions[$id]
        source  = $Sources[$id]
        size    = $f.Length
        sha256  = (Get-FileHash (Join-Path $stage $name) -Algorithm SHA256).Hash.ToLower()
        url     = "https://github.com/$repo/releases/download/$Tag/$name"
    }
}
$manifest = [ordered]@{ schema = 1; release = $Tag; published = (Get-Date).ToUniversalTime().ToString('o'); mods = @($mods) }
$json = $manifest | ConvertTo-Json -Depth 5
[IO.File]::WriteAllText((Join-Path $here 'manifest.json'), $json, (New-Object Text.UTF8Encoding $false))
$repos = @{ altify_mp = 'altify-mp'; altify_map = 'altify-map'; altify_lua = 'altify-lua'; worldsmith_core = 'wstrainer-expanded' }
# mods.txt is what Altify MP reads on /join: file, kind, version, sha256, url, repo, split by tabs
$lines = @("# file`tkind`tversion`tsha256`turl`trepo") + ($mods | ForEach-Object {
    $r = $repos[$_.id]; if (-not $r) { $r = 'altify-mods' }
    "$($_.file)`t$($_.kind)`t$($_.version)`t$($_.sha256)`t$($_.url)`thttps://github.com/Altify-Developing/$r"
})
[IO.File]::WriteAllText((Join-Path $here 'mods.txt'), (($lines -join "`n") + "`n"), (New-Object Text.UTF8Encoding $false))
$sums = ($mods | ForEach-Object { "$($_.sha256)  $($_.file)" }) -join "`n"
[IO.File]::WriteAllText((Join-Path $stage 'SHA-256SUMS.txt'), "$sums`n", (New-Object Text.UTF8Encoding $false))

Push-Location $here
git add manifest.json mods.txt publish-mods.ps1
git -c user.name=altify -c user.email=zekelarkin7@gmail.com commit -q -m "Mods release $Tag"
git push -q origin main
$notes = "The Altify mod DLLs as of $Tag. Hashes are in SHA-256SUMS.txt and manifest.json.`n`n" + (($mods | ForEach-Object { "- $($_.file) $($_.version) $($_.source)" }) -join "`n")
gh release create $Tag -R $repo --title $Tag --notes $notes (Get-ChildItem $stage | ForEach-Object FullName)
Pop-Location
