# Changelog

## [3.2.0] — 2026-12-07

- Works with Nano's ambulance job and nn_dispatch
- Shows if a patient is down, unconscious or dead
- Gunshots and crimes get reported with XS-Dispatch
- BOLO and warrant alerts only go to police
- Shooters are no longer named on shots fired calls

Replace everything except your config.lua. No SQL to run.

## [3.1.2] — 2026-12-01

- Dispatch calls only go to responders, not everyone
- Each department only sees its own calls
- Call status changes stay in sync with XS-Dispatch
- No more double pop-ups for XS-Dispatch calls

Replace everything except your config.lua. No SQL to run.

## [3.1.1] — 2026-11-20

- Fixed tag and button colours that did not show in game

Replace everything except your config.lua. No SQL to run.

## [3.1.0] — 2026-11-09

Works with XS-PoliceSystem.

- BOLOs on a plate and cars flagged stolen are flagged for the radars, the helicopter camera and speed cameras
- Plates flagged in the field show up as BOLOs, and clearing either side clears both
- Booking mugshots become the profile photo
- New Custody tab on the profile: ankle monitor, community service and forensic lab matches
- Field ID checks and plate checks show active warrants
- Watching a body cam opens the XS-PoliceSystem camera, with the dash cam and back seat camera a key away
- Fixed the status menu on the dashboard being cut off, so you could not change from 10-8
- Fixed an error when picking View MDT Profile, Issue Citation or Run Name Check on a player
- Fixed the mouse staying stuck on screen after closing a profile opened from View MDT Profile
- Esc closes an open window, like Issue Citation, before it closes the MDT. Closing the MDT no longer leaves a window on screen

Replace everything except your config.lua. No SQL to run.

## [3.0.2] — 2026-10-30

- Logging out clocks you out, takes you off the unit list, stops body cam viewing and clears the map
- Anyone watching a body cam is told when that unit logs out

Replace everything except your config.lua. No SQL to run.

## [3.0.1] — 2026-09-29

The MDT now works with your dispatch script both ways.

- Alerts from ps-dispatch, qs-dispatch, cd_dispatch, core_dispatch, rcore_dispatch and linden_outlawalert now show on the CAD
- The CAD shows which dispatch a call came from
- Calls from your dispatch clear after 30 minutes if nobody responds
- While your dispatch sends calls in, the MDT stops making its own shots fired and fight calls, so they don't show twice
- MDT calls now go out to rcore_dispatch too
- cd_dispatch alerts are now sent the way Codesign's docs say to
- New settings for all of this under YOUR DISPATCH SCRIPT in config.lua

### Fixes

- Fixed vehicles showing as Out when they were parked, with jg-advancedgarages and other garages
- Fixed the vehicle model showing a number or Unknown instead of the car's name
- Fixed MDT calls not showing in qs-dispatch and core_dispatch
- Fixed MDT calls vanishing straight away in linden_outlawalert
- Fixed turning off the MDT's own detection also turning off panic, backup and CAD calls
- Fixed the new call popup saying "undefined"

## [3.0.0] — 2026-09-28

Big update. New look, a smaller window, and a lot more MDT. Runs on QBCore as well as QBox.

- New look for the whole MDT, and it opens as a window instead of covering your screen
- Start-up screen the first time you open it each session
- New charge book with 178 charges. Your old default charges get swapped out on their own
- Arrests open as a full report with templates, autosave and editing
- Link incident reports to arrests and citations, from either side
- Cases. Attach reports, arrests, citations, warrants, BOLOs, evidence, people, vehicles and guns, then click any of them to open it
- Evidence locker with evidence numbers, shelves and a custody log
- Evidence can be attached to a report, an arrest or a case
- Weapons registry
- Cameras at banks, stores and streets, plus your own in the config
- Live body cams. Watch what an on-duty officer's camera sees
- Grant licences from a civilian profile
- Roster shows the whole department, with officer files for rank, callsign, certs, reviews and IA
- Internal Affairs, Field Training and SOP panels
- Management panel and a full audit log
- Calls also go out to ps-dispatch, qs-dispatch, cd_dispatch, core_dispatch or linden_outlawalert if you run one
- Panic, backup and manual CAD calls go out to your dispatch too
- The database updates itself when the script starts

### Fixes

- Fixed ps-dispatch showing as not running when it was
- Fixed viewing a camera or body cam making you vanish
- Fixed the shift timer resetting when you left the tab
- Fixed jail time and fines not applying when an arrest was logged
- Fixed Log Arrest, Citation and Issue Warrant from a profile not filling in the person
- Fixed suspended licences showing as not held
- Fixed the "take the fine now" box on citations doing nothing
- Fixed civilian search and officer search not finding anyone
- Fixed selected charges not showing when logging an arrest
- Fixed View Profile from a vehicle opening the search page instead
- Fixed profile photos not saving
- Fixed old and new charges both showing in the charge list
- Fixed database errors on start when updating from an older version
- Fixed calls from other scripts failing
- Actions you're not allowed to do now tell you why instead of doing nothing
- Deleting a report no longer deletes its evidence

## Updating

Replace the whole folder and start it. The database updates on its own. If you changed config.lua, copy your changes into the new one.

## Added for developers

- `RegisterCameras(list)`, `RegisterFootage(data)`, `SendDispatchAlert(call)` and `GetDispatchAlertTargets()` exports

## [2.1.0] — 2026-08-28

Adds a bridge for Cipher-Evidence. If you run both, cases and evidence line up
across the two.

> **Upgrading:** just update the resource. No SQL changes, nothing to configure.

### Added

- Two server exports, `CreateIncidentExternal` and `AttachEvidence`, so
  Cipher-Evidence (or anything else) can open an incident and add evidence to it
  without a player behind the request. Nothing changes if you don't use them.

## [1.5.0] — 2026-08-13

XS-MDT becomes multi-department: Police, EMS and Fire in one resource.

> **Upgrading:** re-run `sql/mdt.sql` (adds eight tables, touches nothing existing),
> then review `Config.Departments` in `config.lua` and map your server's job names.

### Added

- **Departments** — `Config.Departments` maps jobs → department → the panels that
  department may open. The sidebar is built from that list and every server
  callback re-checks it, so UI and permissions can't drift apart.
- **EMS panels** — Patient Care Reports (injuries, treatments, vitals, disposition,
  transport, priority), Medical Records (blood type, allergies, conditions,
  medications, DNR/organ donor, dated history), Controlled Substance Log with
  witness field and reconciliation that flags discrepancies.
- **Fire panels** — Fire Incident Reports (type, alarm level, cause, structure,
  units, personnel, casualties, damage, acres, water), Hazmat (UN number, hazard
  class, containment, evacuation radius), Apparatus roster with inspection log —
  a failed check takes the unit out of service automatically.
- **Live unit blips** — Police, EMS and Fire see each other on the game map,
  coloured per department. `Config.Blips` controls everything, including a master
  `Enabled` toggle for servers running their own blip script.
- **Live Map panel** — Leaflet over a tile pyramid of the San Andreas satellite
  render: inertial pan, anchored scroll zoom, crisp at every level. Department-
  coloured unit markers with heading arrows and callsign tags, active CAD call
  markers, click-to-follow a unit, and click anywhere to drop a GPS waypoint.
  Leaflet 1.9.4 is vendored locally (BSD-2) — NUI has no reliable internet.
- **Call routing** — `Config.CallRouting` decides which departments are alerted per
  call type. Panic and backup always reach everyone.
- **Per-department supervisor grade** — `Config.Departments[dept].supervisorGrade`.

### Changed

- `Config.AuthorizedJobs` is now derived from `Config.Departments` — it maps a job
  to its department key rather than a boolean. Existing truthiness checks still work.
- Civilian lookup is department-scoped: criminal data requires the `warrants` panel,
  medical data requires `medhistory`. Police and EMS see their own side only.
- Roster, live units and CAD stay shared across departments by design.
- Supervisors only see their own department's body cam logs.
- Dashboard stat cards and quick actions are assembled from the player's panels.

### Fixed

- **Permission audit** — the pre-existing police callbacks only checked
  `IsAuthorized`, which is true for any MDT-enabled job. Once EMS and Fire existed,
  that let a medic issue warrants, log arrests and issue citations. All enforcement
  and records callbacks are now panel-gated server-side.
- In-world target options (View Profile / Issue Citation / Run Name Check) had no
  runtime permission check, so every player saw them. They are now gated per panel.
- The quick Name Check returns a warrant count and is gated on `warrants` rather
  than `civilians`, so EMS cannot use it to see criminal data.
- `copyBtn()` threw on a missing field, taking down the whole list render.
- The blip badge lookup ran a query per tracked player every tick; it is now cached
  and invalidated on profile edit.
- The old canvas Live Map was never loaded (missing script tag), its refresh
  interval was never cleared when leaving the tab, and it set `display` inline —
  which outranks `.tab-panel` and left the map painted over every other tab once
  opened. It has been replaced by the Leaflet map above.
