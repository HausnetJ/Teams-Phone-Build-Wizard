# Teams Phone Build Wizard

A single-page planner for Microsoft Teams Phone. Plan a new deployment or a move from another phone system (3CX fully automatic; GoTo Connect, Mango Voice, Avaya, Allworx, ISP lines and others from a spreadsheet), then download a PowerShell kit that builds it.

**Open `wizard.html` in a browser.** Your customer projects are kept in that browser only (local storage). Nothing is sent anywhere; the downloaded scripts do the work when you run them.

## What the kit does

| Script | Purpose | Changes the tenant? |
| --- | --- | --- |
| `Discover-TeamsPhone.ps1` | Reads licences, users, numbers, voicemail groups, 911 terms, domains | No |
| `Export-3CX.ps1` | Reads users, ring groups, queues, menu, hours from 3CX | No (GET only) |
| `Get-PilotNumbers.ps1` | Gets temporary Microsoft numbers so you can test before porting | Yes |
| `Build-TeamsPhone.ps1` | Builds everything; re-runs only add what's missing | Yes |
| `Switch-ToPortedNumbers.ps1` | Moves people from pilot numbers to ported ones | Yes |
| `Update-TeamsPhone.ps1` | After go-live: holidays, greetings, hours, menu keys, queues, names, editors and supervisors, shared call history, call-back numbers, 911 alerts | Yes |
| `Get-LiveSetup.ps1` | Reads what's live so the wizard can compare | No |
| `Rollback-TeamsPhone.ps1` | Undoes a build run from its manifest | Yes |

Every script that changes something:

- runs as a **dry run** unless you add `-Execute`, and asks you to type `I CONFIRM CHANGE`;
- takes a **snapshot** first, writes a **manifest** of what it changed, and logs with a run ID;
- can be **undone** (`Rollback-TeamsPhone.ps1 -RunId …` or `Update-TeamsPhone.ps1 -Undo UPD-…`);
- stops on a script from an **older download** than one already used in the same folder (`-AllowOlderKit` to override).

The scripts never release phone numbers, never accept Microsoft's 911 terms for you, and never store secrets. They print the commands for you to run instead.

## Repository layout

```
wizard.html               built page (open this)
build.py                  rebuilds wizard.html from src/
src/page.html             the wizard (HTML, CSS, JS)
src/templates/*.ps1.txt   PowerShell script templates embedded into the page
tests/run-tests.sh        regression suite against simulated Teams/Graph cmdlets
tests/powershell/         mocks and PowerShell tests
tests/ui/                 Playwright scripts that drive the wizard and export the scripts under test
```

Edit `src/`, then run `python3 build.py`. Don't edit `wizard.html` by hand.

## Tests

```
npm i playwright && npx playwright install chromium   # once
PWSH=pwsh bash tests/run-tests.sh
```

Nothing touches a real tenant: every Teams and Graph cmdlet is replaced by a mock. The suite covers build, idempotent re-run, rollback, pilot and swap, every Manage area with undo, the old-download guard, discovery readiness, and the UI at phone width. It prints results for review; it doesn't assert pass/fail on its own yet.

## Requirements to run the kit

- Windows PowerShell 5.1 or PowerShell 7
- Modules `MicrosoftTeams` (current) and `Microsoft.Graph` (Users, Groups, Identity.DirectoryManagement)
- A Teams Administrator, plus a licence admin for licence assignment
