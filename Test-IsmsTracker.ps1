<#
.SYNOPSIS
    Reads a control tracker CSV and reports progress and gaps. Read-only.
.DESCRIPTION
    Shows status counts per theme and lists applicable controls that have no owner, no evidence
    location, or an overdue review. Statuses: NotStarted, InProgress, Implemented, NotApplicable.
.EXAMPLE
    .\Test-IsmsTracker.ps1 -Path .\control-tracker-example.csv
#>
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Leaf })][string]$Path)

$rows = Import-Csv $Path
$valid = 'NotStarted', 'InProgress', 'Implemented', 'NotApplicable'
$today = Get-Date

Write-Output '== Progress by theme =='
$rows | Group-Object Theme | ForEach-Object {
    $g = $_.Group
    $applicable = @($g | Where-Object { $_.Applicable -eq 'Yes' })
    $done = @($applicable | Where-Object Status -eq 'Implemented').Count
    $pct = if ($applicable.Count) { [math]::Round(100 * $done / $applicable.Count) } else { 0 }
    [pscustomobject]@{ Theme = $_.Name; Controls = $g.Count; Applicable = $applicable.Count; Implemented = $done; 'Done %' = $pct }
} | Format-Table -AutoSize

$issues = foreach ($r in $rows) {
    if ($r.Status -notin $valid) { [pscustomobject]@{ ControlID = $r.ControlID; Issue = "Unknown status '$($r.Status)'" }; continue }
    if ($r.Applicable -eq 'No' -and -not $r.Justification) { [pscustomobject]@{ ControlID = $r.ControlID; Issue = 'Excluded without justification' } }
    if ($r.Applicable -ne 'Yes') { continue }
    if (-not $r.Owner) { [pscustomobject]@{ ControlID = $r.ControlID; Issue = 'No owner' } }
    if ($r.Status -eq 'Implemented' -and -not $r.EvidenceLocation) { [pscustomobject]@{ ControlID = $r.ControlID; Issue = 'Implemented but no evidence location' } }
    if ($r.NextReview) {
        $d = [datetime]::MinValue
        if ([datetime]::TryParse($r.NextReview, [ref]$d)) {
            if ($d -lt $today) { [pscustomobject]@{ ControlID = $r.ControlID; Issue = "Review overdue since $($d.ToString('yyyy-MM-dd'))" } }
        } else { [pscustomobject]@{ ControlID = $r.ControlID; Issue = "NextReview is not a date: '$($r.NextReview)'" } }
    }
}
Write-Output '== Gaps =='
if ($issues) { $issues | Format-Table -AutoSize } else { Write-Output 'No gaps found.' }
