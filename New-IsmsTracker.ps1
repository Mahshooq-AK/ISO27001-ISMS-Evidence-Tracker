<#
.SYNOPSIS
    Creates a blank control tracker CSV with one row per Annex A (2022) control ID.
.DESCRIPTION
    Only the control IDs and their theme are generated. Control titles and wording come from the
    standard itself, which you must obtain from ISO or your national standards body, so the
    ControlTitle column is left empty for you to fill in.
#>
[CmdletBinding()]
param([string]$OutputFile = (Join-Path $PSScriptRoot 'tracker-live\control-tracker.csv'))

$themes = [ordered]@{ '5' = @('Organizational', 37); '6' = @('People', 8); '7' = @('Physical', 14); '8' = @('Technological', 34) }
$rows = foreach ($k in $themes.Keys) {
    1..$themes[$k][1] | ForEach-Object {
        [pscustomobject]@{
            ControlID = "A.$k.$_"; Theme = $themes[$k][0]; ControlTitle = ''; Applicable = 'Yes'; Justification = ''
            Owner = ''; Status = 'NotStarted'; EvidenceLocation = ''; LastReviewed = ''; NextReview = ''
        }
    }
}
$dir = Split-Path $OutputFile -Parent
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$rows | Export-Csv -Path $OutputFile -NoTypeInformation -Encoding UTF8
Write-Output "Created $($rows.Count) rows in $OutputFile"
