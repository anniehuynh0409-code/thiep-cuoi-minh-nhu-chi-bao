$ErrorActionPreference = 'Stop'
$projectRoot = [System.IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$dataPath = Join-Path $projectRoot 'data\guests.json'
$templatePath = Join-Path $projectRoot 'src\invitation.template.html'
$sourceCss = Join-Path $projectRoot 'src\assets\css\invitation.css'
$sourceJs = Join-Path $projectRoot 'src\assets\js\invitation.js'
$outputRoot = [System.IO.Path]::GetFullPath((Join-Path $projectRoot 'docs'))
foreach ($required in @($dataPath, $templatePath, $sourceCss, $sourceJs)) {
    if (-not (Test-Path -LiteralPath $required -PathType Leaf)) { throw "Required file not found: $required" }
}
$rootPrefix = $projectRoot.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
if (-not $outputRoot.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) { throw "Refusing to write outside project directory: $outputRoot" }
$data = [System.IO.File]::ReadAllText($dataPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
if ($data.schemaVersion -ne 1 -or $null -eq $data.guests) { throw 'guests.json must contain schemaVersion 1 and a guests array.' }
$activeGuests = @($data.guests | Where-Object { $_.active -ne $false })
$seenIds = @{}
foreach ($guest in $activeGuests) {
    $id = [string]$guest.id; $name = [string]$guest.name
    if ($id -notmatch '^[a-z0-9][a-z0-9-]{5,31}$') { throw "Invalid guest id: $id" }
    if ([string]::IsNullOrWhiteSpace($name)) { throw "Guest $id is missing a name." }
    if ($seenIds.ContainsKey($id)) { throw "Duplicate guest id: $id" }; $seenIds[$id] = $true
}
if (Test-Path -LiteralPath $outputRoot) { Remove-Item -LiteralPath $outputRoot -Recurse -Force }
New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null
$assets = Join-Path $outputRoot 'assets'
New-Item -ItemType Directory -Force -Path (Join-Path $assets 'css') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $assets 'js') | Out-Null
Copy-Item -LiteralPath $sourceCss -Destination (Join-Path $assets 'css\invitation.css')
Copy-Item -LiteralPath $sourceJs -Destination (Join-Path $assets 'js\invitation.js')
$template = [System.IO.File]::ReadAllText($templatePath, [System.Text.Encoding]::UTF8)
$utf8 = [System.Text.UTF8Encoding]::new($false)
$genericName = -join @([char]81, [char]117, [char]253, [char]32, [char]107, [char]104, [char]225, [char]99, [char]104)
$page = $template.Replace('{{ASSET_PREFIX}}','./').Replace('{{GUEST_NAME}}',$genericName)
[System.IO.File]::WriteAllText((Join-Path $outputRoot 'index.html'),$page,$utf8)
foreach ($guest in $activeGuests) {
    $id = [string]$guest.id; $name = [System.Net.WebUtility]::HtmlEncode([string]$guest.name)
    $dir = Join-Path $outputRoot "invite\$id"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $page = $template.Replace('{{ASSET_PREFIX}}','../../').Replace('{{GUEST_NAME}}',$name)
    [System.IO.File]::WriteAllText((Join-Path $dir 'index.html'),$page,$utf8)
}
[System.IO.File]::WriteAllText((Join-Path $outputRoot '.nojekyll'),'', $utf8)
[System.IO.File]::WriteAllText((Join-Path $outputRoot 'robots.txt'),"User-agent: *`nDisallow: /`n",$utf8)
Write-Output "Built generic page and $($activeGuests.Count) personalized invitation(s) in docs/."