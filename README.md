# ISO 27001 ISMS Evidence Tracker

> **New to this?** Read the [step-by-step PDF guide](ISO27001-ISMS-Evidence-Tracker-Guide.pdf). It is written for beginners.

A small, plain-CSV toolkit for tracking Annex A (2022) controls, owners and evidence locations, with a script that reports progress and gaps before an audit.

## What it does
- `New-IsmsTracker.ps1` creates a blank tracker with one row per control ID (A.5.1 to A.8.34, 93 rows).
- `Test-IsmsTracker.ps1` reads the CSV and shows progress per theme, plus gaps: no owner, implemented without evidence, excluded without justification, overdue reviews.

## About the standard
The text of ISO/IEC 27001 is copyrighted, so this repository contains only control IDs and themes. Add your own titles from a licensed copy of the standard.

## Safe by design
- Read-only reporting, no network access, no credentials.
- The tracker stores where evidence lives, not the evidence. Your live tracker goes in the git-ignored `tracker-live/` folder.

## Usage
```powershell
.\New-IsmsTracker.ps1
.\Test-IsmsTracker.ps1 -Path .\tracker-live\control-tracker.csv
```
Try it first on `control-tracker-example.csv`.

## License
MIT

## Tracker columns
ControlID, Theme, ControlTitle, Applicable (Yes/No), Justification, Owner, Status (NotStarted, InProgress, Implemented, NotApplicable), EvidenceLocation, LastReviewed, NextReview. `EvidenceLocation` should point to where the evidence lives (a SharePoint path or ticket ID), never contain the evidence itself.
