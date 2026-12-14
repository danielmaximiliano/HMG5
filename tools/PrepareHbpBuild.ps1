param(
    [Parameter(Mandatory=$true)][string]$ProjectHbp,
    [Parameter(Mandatory=$true)][string]$OutputHbp,
    [Parameter(Mandatory=$true)][string]$Marker
)
$projectHbp = [IO.Path]::GetFullPath($ProjectHbp)
$projectDir = [IO.Path]::GetDirectoryName($projectHbp)
$lines = [IO.File]::ReadAllLines($projectHbp)
$out = New-Object System.Collections.Generic.List[string]
$aliases = New-Object System.Collections.Generic.List[string]
$n = 0
foreach ($line in $lines) {
    $trim = $line.Trim()
    if ([string]::IsNullOrWhiteSpace($trim) -or $trim.StartsWith('#') -or $trim.StartsWith('-') -or $trim.Contains('=')) {
        $out.Add($line)
        continue
    }
    $source = $trim
    if ($source.Length -ge 2 -and $source[0] -eq '"' -and $source[$source.Length-1] -eq '"') { $source = $source.Substring(1, $source.Length - 2) }
    try {
        $ext = [IO.Path]::GetExtension($source).ToLowerInvariant()
        $isRooted = [IO.Path]::IsPathRooted($source)
    } catch [ArgumentException] {
        $out.Add($line)
        continue
    }
    $candidate = if ($isRooted) { $source } else { Join-Path $projectDir $source }
    if ($source.Contains(' ') -and $ext -in @('.prg','.c','.cpp') -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        $n++
        $alias = '.hmg_alias_' + $n.ToString() + $ext
        $aliasPath = Join-Path $projectDir $alias
        Copy-Item -LiteralPath $candidate -Destination $aliasPath -Force
        $aliases.Add($aliasPath)
        $out.Add('"' + $alias + '"')
    } else { $out.Add($line) }
}
if ($aliases.Count -gt 0) {
    [IO.File]::WriteAllLines($OutputHbp, $out)
    [IO.File]::WriteAllLines($Marker, $aliases)
}
