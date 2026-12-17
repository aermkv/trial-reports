# Changelog

Every change to Trial Reports, newest first. Open questions and work not built
yet are tracked in the project doc ("Gardian Trial Reports — Project Overview &
Tracker") and summarised at the end of this file.

## 2026-12-17 — Test library, condition buttons, pinned Unit column (live)

Built Dec 9 and previewed; rebuilt from that preview and pushed Dec 17.
Needs migration `0008_test_library.sql` in Supabase (table `tr_tests`, private
bucket `tr-protocols`). Without it the app still works, but the test list is empty.

| Change | Where |
|---|---|
| **Test library.** Each test box has a drop-down of the 33 GTP tests (plus "Other (not in the library)"); picking one fills in method, units, equipment, location and purpose. Variables for the test are typed in, with no limits. Sample-prep and QC checks are labelled. | `src/app.js` (`testBox`), `src/api-supabase.js` (`listTests`), migration 0008 |
| **Protocols.** "Open protocol" shows the document in a modal (PDFs and images inside it, other files download). Admins upload or replace it from the modal; files are private, up to 50 MB. | `src/app.js` (`openProtocol`), `src/api-supabase.js` (`protocolUrl`, `uploadProtocol`) |
| **Test Library page** (menu → Test Library): every test with method, units, variables and protocol. | `index.html` (`#tests-view`), `src/app.js` (`showTests`) |
| **Notes / details** box at the end of each test box: two lines, grows as you type. The requester fills it in at Draft and Testing. | `src/app.js`, `src/route.js` (`testnotes`) |
| Suggested copy removed: the Testing Required hint and "Earlier entry: …"; notes and "Other" variables say "Type here". | `src/app.js` |
| Drop-downs in fields show a chevron (hidden when locked and in print). | `styles.css` |
| **Conditions:** each column has Duplicate and Remove (Remove asks to confirm; the last condition can't be removed). The header shows the condition's name next to its letter as it's typed. | `src/app.js` (`matrix`) |
| **Unit column stays pinned** next to Parameter when the conditions scroll sideways. | `styles.css` |
| Planned quantity unit depends on the line: ft on Ty-Gard® and PSA lines, panels on the Shock-Gard® Line (was "ft, rolls or panels"). | `src/lines.js` |
| Demo build fix: the bundle is inserted with a function so `$'` in the code isn't treated as a replace pattern. | `scripts/build-demo.mjs` |

## 2026-12-07 — Separate from the Load Diagram Tool

An engineer invited to Trial Reports got a Load Diagram Tool diagram-request
email. Cause: both apps share one Supabase sign-in, and the Load Diagram Tool's
new-account setup gives every new account a Tool profile with its default role,
which is emailed about diagram requests. Trial Reports' own emails were not involved.

| Change | Where | Status |
|---|---|---|
| Load Diagram Tool link removed from the menu (and from the app's settings) | `src/app.js`, `src/config.js` | Live |
| "Invite them in the Load Diagram Tool first" advice removed from the Add User error | `src/api-supabase.js` | Live |
| New people invited from Trial Reports get their Load Diagram Tool role set to `removed` (no Tool access, no Tool emails) | `supabase/functions/trial-invite` | Needs redeploy |
| Trial Reports access depends only on Trial Reports roles; `tr_detach_from_ldt(email)` takes someone out of the Load Diagram Tool without touching Trial Reports | migration 0007 | Needs running |

## 2026-12-02 — First pass of the Dec 1 list (live)

Built Dec 1 on the `first-pass` branch, previewed, pushed to `main` Dec 2.
Migration `0006_first_pass.sql` was run in Supabase on Dec 1.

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

## Not built yet (second pass)

| Item | Waiting on |
|---|---|
| Test drop-down of test names with their standard | The list of tests and standards (Q1) |
| Test conditions per test: Substrate, Dwell time, Dwell temperature, Dwell humidity, method-change text box | Which are mandatory, and units (Q2) |
| Performance Data Summary at Execution: Engineering Trial Summary + file uploads | File types and size limit (Q8) |
| Distribute step after everything is approved | Where it sits, who receives it, button or automatic (Q3) |
| Turnaround targets per step | Targets per step |

## Open questions

1. Test list: test names and their standards; keep an "Other" option?
2. Test conditions: which of Substrate / Dwell time / temperature / humidity are mandatory; same for every test? Units?
3. Distribute step: position, recipients, button or automatic.
4. Engineering Lead: should only the lead (not every engineer) own Settings Entry and Execution? *Built: any engineer can act.*
5. Disposition: right fields per choice? *Built: Scrap, Rework, Return to Inventory show Responsible + notes only.*
6. Real date = date the trial actually ran? *Built: yes, entered by Engineering at Execution.*
7. May R&D leads (not only admins) file a report for someone else? *Built: admins only.*
8. Uploads: file types and size limit (proposed: any type, 50 MB).
9. From the original form: 4 hot cans, 2 plasma treaters, US units, g/m² and mJ/cm² — confirm. Separate top/bottom coater settings for Shock-Gard? Trial-number ending per date across everyone (current) or per requester?
