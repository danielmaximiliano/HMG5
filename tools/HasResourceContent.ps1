param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { exit 1 }

$text = Get-Content -LiteralPath $Path -Raw
$text = [regex]::Replace($text, '(?s)/\*.*?\*/', '')
$text = [regex]::Replace($text, '(?m)//.*$', '')

if ([string]::IsNullOrWhiteSpace($text)) { exit 1 }
exit 0
