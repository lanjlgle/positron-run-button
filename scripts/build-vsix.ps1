# Builds dist/positron-run-button-0.0.1.vsix without Node.js/npm.
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content (Join-Path $root 'package.json') -Raw | ConvertFrom-Json
$version = $manifest.version
$name = $manifest.name
$displayName = $manifest.displayName
$description = $manifest.description
$engine = $manifest.engines.vscode

$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$vsix = Join-Path $dist "$name-$version.vsix"
if (Test-Path $vsix) { Remove-Item $vsix -Force }

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::Open($vsix, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    function Add-TextEntry([string]$entryName, [string]$content) {
        $entry = $zip.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
        $writer = New-Object System.IO.StreamWriter($entry.Open(), [System.Text.UTF8Encoding]::new($false))
        try { $writer.Write($content) } finally { $writer.Dispose() }
    }
    function Add-FileEntry([string]$entryName, [string]$path) {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip, $path, $entryName, [System.IO.Compression.CompressionLevel]::Optimal
        ) | Out-Null
    }

    $contentTypes = @'
<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension=".json" ContentType="application/json"/>
  <Default Extension=".js" ContentType="application/javascript"/>
  <Default Extension=".svg" ContentType="image/svg+xml"/>
  <Default Extension=".md" ContentType="text/markdown"/>
  <Default Extension=".vsixmanifest" ContentType="text/xml"/>
</Types>
'@
    Add-TextEntry '[Content_Types].xml' $contentTypes

    $escapedDescription = [System.Security.SecurityElement]::Escape($description)
    $manifestXml = @"
<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="$name" Version="$version" Publisher="$($manifest.publisher)" />
    <DisplayName>$displayName</DisplayName>
    <Description xml:space="preserve">$escapedDescription</Description>
    <Tags></Tags>
    <Categories>Other</Categories>
    <GalleryFlags>Public</GalleryFlags>
    <Properties>
      <Property Id="Microsoft.VisualStudio.Code.Engine" Value="$engine" />
    </Properties>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code" />
  </Installation>
  <Dependencies />
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Content.Details" Path="extension/README.md" Addressable="true" />
  </Assets>
</PackageManifest>
"@
    Add-TextEntry 'extension.vsixmanifest' $manifestXml
    Add-FileEntry 'extension/package.json' (Join-Path $root 'package.json')
    Add-FileEntry 'extension/extension.js' (Join-Path $root 'extension.js')
    Add-FileEntry 'extension/README.md' (Join-Path $root 'README.md')
}
finally {
    $zip.Dispose()
}

Write-Output "Built $vsix"
