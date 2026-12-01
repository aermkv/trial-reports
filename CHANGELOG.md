# Changelog

Every change to Trial Reports, newest first. "Local" means it is committed on the
`first-pass` branch only: not pushed to GitHub, not on the live site, and its
database migration has not been run in Supabase.

## First pass of the Dec 1 list — local, not live (branch `first-pass`)

**Preview (demo data, private):** https://claude.ai/artifact/22r15vJAwPJPgBy9QVSdwy

**Before it can go live:** push the branch to `main`. Migration
`0006_first_pass.sql` was run in Supabase on Dec 1 (it only adds columns, so the
current live app is unaffected).

| # | Change | Where | Notes |
|---|---|---|---|
| 1 | **Requester is the owner.** A new report's Requested By is the signed-in person's name and is locked; their initials go into the trial numbers. Only an admin can change it (filing for someone else). | `src/app.js` (`newReport`, `renderEditor`, `SIDE`) | Open question 7: whether R&D leads may also file for others. |
| 2 | **Engineering Lead** in the left panel, picked from people with the Engineering role. Set at Draft or Settings Entry. | `src/app.js` (`engLeadField`), migration 0006 (`eng_lead_id`, `eng_lead_name`) | Any engineer can still act on Engineering steps (open question 4). |
| 3 | **Waiting on shows a person.** Requester at Draft and Testing; Engineering Lead at Settings Entry and Execution (all engineers if none picked); the person in the director or Plant Manager role (all names if several). Shown in the list, the sidebar status and the Route list. | `src/app.js` (`waitingOn`, `loadPeople`, `renderRoute`) | |
| 4 | **Desired and actual dates per trial.** Desired trial date from the requester at Draft; Planned date from the Plant Manager; Actual trial date from Engineering at Execution. All three in the copied text. | `src/app.js` (`trialPanel`, `reportText`), `src/route.js`, migration 0006 (`desired_date`, `actual_date`) | Open question 6 assumed: "real date" = date the trial actually ran. |
| 5 | **Trial-condition checkboxes** (A, B, C … and All) in Testing Required and Samples Needed, matching the conditions entered, labelled with the condition names; one row per trial when there are several. Stored as a list; earlier free-text entries still show. | `src/app.js` (`condsPick`, `condsText`, `refreshCondPickers`), `src/lines.js` | Sample Delivery keeps its free-text field. |
| 6 | **Test replicates per condition** replaces Samples per condition: − / + buttons from 1 to 10, and any number can be typed. | `src/app.js` (`stepper`), `src/lines.js`, `styles.css` | |
| 7 | **Material disposition:** Ship to Customer removed (overall and per condition). Hold / storage location, Hold until and Labeling show only for Hold for R&D evaluation and Other; Scrap, Rework and Return to Inventory show Responsible and the notes only. | `src/lines.js` (`DISP`, `DISP_HOLD`), `src/app.js` (`dispFields`) | Open question 5 assumed; easy to change. |
| 8 | Locked fields no longer show their placeholder hint text. The current step in the Route list names the person it's waiting on. | `styles.css`, `src/app.js` | |
| 9 | Demo: a second engineer and sample data in the new formats. | `src/api-demo.js` | |
| 10 | Demo people are named by role only (R&D Requester, Engineer 1, Engineer 2, Director of Operations, Director of Technology, Plant Manager, Admin, Spectator); no made-up names. | `src/api-demo.js`, `src/app.js` | Demo storage key bumped to v4, so old sample data is replaced. |

Tests: `supabase/tests/run.sh` (0001–0006 and the 8-step route, plus Engineering
Lead and trial dates) and browser runs of a new report and a full 8-step route in
the demo all pass.

## Live

| Date | Change |
|---|---|
| 2026-12-01 | Reports and Users pages use the Load Diagram Tool's off-white background; Adelle Sans throughout. |
| 2026-11-24 | Emails use the Load Diagram Tool's Resend key and FROM_EMAIL sender. |
| 2026-11-24 | 8-step route from the Routing Roadmap (migration 0005). |
| 2026-11-24 | Print / PDF on US Letter. |
| 2026-11-24 | Add User for existing accounts (migration 0004). |
| 2026-11-24 | Fix: saving a new report (migration 0003). |
| 2026-11-24 | First release (migrations 0001–0002). |
