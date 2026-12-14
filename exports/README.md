# Exports

Everything here can be read without MATLAB. Regenerate after the requirements, the architecture or the tests change: open `team11_main.prj` and run `utilities/make_exports.m`.

| File | What it shows |
|---|---|
| `requirements_report.html` | **Start here.** Every requirement (RFP, SYS, SUB, FT) in flow-down order, with its text, status, owner, priority, verification method and criteria, source and rationale |
| `requirements_report.pdf` | The same set as the Requirements Toolbox report, including revision history and the links on each requirement |
| `traceability.html` | Every SYS, SUB and FT requirement with the architecture element that implements it (Implemented By) and the unit test that verifies it (Verified By), with a coverage summary |
| `component_hierarchy.html` | The X2 physical breakdown at every level; each variant lists all the options considered, with the selected one marked, and mass and status from the stereotypes |
| `component_hierarchy.pdf` | The **Component Hierarchy view** of `platform/top_level_arch.slx`, exported from System Composer (zoom in on any branch) |
| `traceability_SYS023.png` | Traceability diagram for SYS-023 (strike combat radius): implemented by the *FlyTheMission* function, verified by `test_SYS023_combat_radius_strike` |
| `traceability_SUB001.png` | Traceability diagram for SUB-001 (F414-class engine): implemented by the *Engine* component, verified by `test_SUB001_F414_class_engine` |

`make_exports.m` regenerates the HTML and PDF reports. The hierarchy view and the traceability diagrams are exported by hand from System Composer and the Requirements Editor, so re-export them after major model changes.
