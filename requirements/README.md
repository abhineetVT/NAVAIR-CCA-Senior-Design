# Requirements

`requirements.slreqx` is the Team 11 requirement set for the X2 (XMQ-28 Fulmar). Open it through `team11_main.prj`; the project startup loads it in the Requirements Editor.

## What is in the set

| Level | Count | What it holds |
|---|---|---|
| RFP | 48 | Stakeholder needs from the NAVAIR RFP, kept as written |
| SYS | 67 | System requirements derived from the RFP (performance, carrier suitability, payload, survivability, safety, cost) |
| SUB | 89 | Subsystem requirements derived from SYS, grouped by subteam |
| FT | 10 | Flight-test and ground-test events that verify the SYS and SUB requirements |

Each requirement carries these attributes:

| Attribute | Meaning |
|---|---|
| `Status` | Baseline, TBR (value to be reviewed), TBD (value to be decided), Not applicable, Superseded |
| `Owner` | Subteam and person responsible |
| `VerificationMethod` | Analysis, Inspection, Demonstration, Test (or a combination) |
| `VerificationCriteria` | What evidence closes the requirement; numeric ones point to a unit test in `test/` |
| `Source`, `SourceDetail` | RFP paragraph, parent requirement or derivation |
| `Priority`, `Objective` | Threshold or objective, and the objective value where the RFP gives one |
| `Change` | New, Revised or Unchanged since the SCR baseline (119 new, 35 revised, 60 unchanged) |

Requirements are linked to the architecture in `platform/` (SYS to functions, SUB to physical parts) and are verified by the tests in `test/`.

## Updates since the SCR

### CoDR cross-check (11 Dec 2026)

We went through the CoDR slides and compared every number we presented with the requirement it supports. Nine requirements were corrected so the text matches what we presented, including making the single-engine requirements consistent with the one-engine X2.

### Full requirements review (13 Dec 2026)

Every requirement in the set was reviewed one by one, and the team decided each finding. In total: 72 wording changes, 30 status changes and 42 rationale notes recording why each decision was made. The main decisions:

**Consistency fixes**
- SUB-011: gear and hook design condition reworded to use the SYS-013 engaging speed (1.05 x approach speed), which it contradicted before.
- Wing-fold wording in five requirements changed to "if a wing fold is fitted", since X2 has no fold (32 ft span is under the 35 ft limit).
- Verification criteria that referred to a `cca_req_check` script that does not exist now point to the unit tests in `test/`.

**Values set or confirmed**
- SYS-042: radar signature is an absolute frontal-sector limit, median RCS of at most 1.5 m2.
- SUB-034: limit load factors +5.0 g / -1.0 g with a 1.5 ultimate factor.
- SYS-060: relaxed static stability allowed (static margin down to -5% MAC with fly-by-wire augmentation).
- SUB-016: drag-divergence Mach of at least 0.85 at 30,000 ft.
- SUB-012: mission bay volume of at least 29 ft3.
- SUB-029: JP-5 at 6.7 lb/gal (deductions for unusable fuel and expansion still TBR).
- SUB-021: no more than 10% inlet spillage.
- SYS-040: unit cost threshold excludes the engine, which is government-furnished.
- SYS-044: EW self-protection carried inside the 1,000 lb mission avionics allowance; SUB-061: onboard EO/IR.
- SUB-062: the 15% avionics growth margin lives here only.
- SUB-086: X-47B is the RCS comparator; T-45C is the sizing comparator.
- SYS-055: EMALS launch checked against its published capability; AAG limits are not published, so they are a team judgment to confirm at PDR.
- SYS-008: spot factor cites RFP 3.3.b for the F/A-18E/F reference.
- Kept and baselined after review: SYS-005, SYS-006, SYS-049 (30 s), SYS-050, SYS-058 (15 kt), SYS-065 (60 min), SUB-023 (3 ft), SUB-030 (15 min), SUB-041 (22 ft/s), SUB-045 (2 deg), SUB-050 (3 deg), SUB-055 (1e-6 per flight hour), SUB-057 (20%), SUB-063 (95/90), FT-010.

**Timing**
- SUB-028 (installed thrust) and SYS-059 (catapult sink trade) are PDR requirements; CoDR sizing used uninstalled engine data.

**Status changes**
- Not applicable to single-engine X2 or to a design with no wing fold: SYS-030, SYS-031, SUB-019, SUB-037, SUB-051.
- Superseded: SUB-081 (bay growth volume), since mission modularity is covered by SYS-063. SUB-007 was already superseded before the review as a duplicate of SYS-008, and is kept for traceability.

## Status today

| Status | Count |
|---|---|
| Baseline | 200 |
| Not applicable | 5 |
| TBR | 4 |
| TBD | 3 |
| Superseded | 2 |

Open items:

| ID | Status | What is open |
|---|---|---|
| SYS-009 | TBD | Reserved weight, power, volume and cooling for the MD-5 interfaces |
| SYS-064 | TBR | Maintenance man-hours per flight hour; needs the published F/A-18E/F value |
| SYS-066 | TBD | Annual sortie rate for the fatigue spectrum |
| SUB-025 | TBD | Wave-off engine spool-up time |
| SUB-029 | TBR | Unusable-fuel and expansion deductions |
| SUB-058 | TBR | Glide-path control limit |
| SUB-087 | TBR | 30 min LRU replacement time |

Also open: SYS-015 needs a fuel check (the sizing reserve is 25% of fuel loaded, the requirement asks for 25% of maximum fuel), and SYS-054 / SUB-091 need the preliminary hazard list.

## AI use

The 13 December review was done with an AI assistant (Claude). It read each requirement against the CoDR deck and the code and proposed findings; the team decided every change in a series of multiple-choice rounds, and the decisions were applied with a MATLAB script that changed only the reviewed text. The rationale field of each changed requirement records the decision.
