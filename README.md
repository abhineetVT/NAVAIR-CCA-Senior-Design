# NAVAIR CCA Senior Design – Team 11 (GobbleWorks)

Code for our NAVAIR Collaborative Combat Aircraft (CCA) design project. This repository is our MBSE package: requirements, the System Composer architecture of our Preferred System Concept (**X2**), the analysis code, trade studies, verification tests and exports, all opened from one MATLAB project file.

Course TAs with access: Krish Bhatt (`Krishbhatt01`) and Quinn McIver (`qmciver`).

## How to open it

1. Clone the repository.
2. Double-click **`team11_main.prj`** (or run `openProject("team11_main.prj")`).

Opening the project sets the MATLAB path, creates the output folders, loads the requirement set and opens the architecture model. Nothing depends on your current folder.

**Needs:** MATLAB R2025b with Simulink, System Composer and Requirements Toolbox. The analysis and trade-study scripts also run without those three toolboxes. `src/disciplines/survivability/rcs_calculation.m` also needs Antenna Toolbox. `studies/missionanalysis.py` needs Python 3 with `numpy` and `matplotlib`.

## Repository layout

| Folder | What is in it |
|---|---|
| `requirements/` | `requirements.slreqx`: RFP, system (SYS), subsystem (SUB) and flight-test (FT) requirements, each with source, owner, verification method and rationale |
| `platform/` | System Composer architecture (RFLP): `functional_arch.slx` (functions as a mission thread), `top_level_arch.slx` (X1/X2/X3 concept variant; X2 broken into Aerodynamics, Airframe, Propulsion, Avionics, Mission and autonomy, with variant components for the options we considered and typed interfaces between them), `F_to_P.mldatx` (function-to-part allocation). Rebuilt from the sizing results by `utilities/build_architecture.m` |
| `test/` | `test_<reqID>_<description>.m`: MATLAB unit tests, each linked to its requirement as *Verified By*. Run all with `runtests("test")` |
| `src/sizing/` | Constraint analysis (`constraints/`), mission analysis (`mission/`), sizing loop (`sizing_mainloop`, `sizing_pass`), spot factor. Entry point: `run_demo` (runs X2) |
| `src/disciplines/` | `aerodynamics/` (incl. airfoil tools), `geometry/` (incl. OpenVSP X2 models), `propulsion/`, `weights/`, `stability_control/`, `subsystems/` (avionics design baseline), `cost/`, `survivability/` (RCS), `structures/`, `performance/` |
| `src/core/` | Shared base classes and readers used by the sizing framework |
| `src/data/aircraft/` | JSON inputs: X1, X2, X3, engine options (F100-PW-100, F100-PW-220U, F110-GE-129, F414-GE-100) and comparators (X-47B, T-45, Fury); `x2_mass_table.csv`, the X2 point-mass weight and CG table |
| `studies/` | Trade studies; every generated figure and CSV is written to `studies/results/` |
| `exports/` | Requirement report, component hierarchy view and traceability diagrams, readable without MATLAB |
| `utilities/` | Project startup and the `proj_path` helper |

## Who did what

Each row maps a team member to their files and to the figures those files produce.

| Team member | GitHub | File | What it does | Figures it produces | Report fig. |
|---|---|---|---|---|---|
| Abhineet Srivastava | `abhineetVT` | `requirements/requirements.slreqx` | Requirements set | none | |
| Abhineet Srivastava | `abhineetVT` | `studies/missionanalysis.py` | Monte Carlo comparison of the air-to-air and strike missions | `1_pillar_results.png`, `2_weighted_decision.png`, `3_weight_sensitivity.png`, `4_strike_package_size.png` | |
| Lukas Sonnleitner | `lsonnlei` | `studies/trade_payload.m` | Strike payload trade: takeoff weight and unit cost vs. payload | `fig_payload_trade_lsonnleitner.png` | |
| Lukas Sonnleitner | `lsonnlei` | `src/disciplines/weights/sizeTOGW.m` | Function: sizes takeoff gross weight | none (used by other scripts) | |
| Lukas Sonnleitner | `lsonnlei` | `src/disciplines/cost/unitCostDAPCA.m` | Function: unit cost from the DAPCA IV model | none (used by other scripts) | |
| Lukas Sonnleitner | `lsonnlei` | `src/disciplines/cost/softwareCostCOCOMO.m` | Software development cost, COCOMO II.2000 (about 3M lines, nominal and safety-critical effort) | none (values only) | |
| Lukas Sonnleitner | `lsonnlei` | `src/disciplines/stability_control/stability/cca_sc_analysis.m` (+ `cca_sc_inputs`, `cca_mass_points`, `cca_aero_derivs`, `cca_approach_speed`, `cca_lat_ss`) | CG shift over the strike mission with static margin, and bare-airframe Dutch roll at carrier approach | `fig_cg_shift_x2.png` | |
| Lukas Sonnleitner | `lsonnlei` | `src/data/aircraft/x2_mass_table.csv` | X2 point-mass weight and CG table (CoDR group weights, OpenVSP layout) | none (used by the stability code and tests) | |
| Lukas Sonnleitner | `lsonnlei` | `src/disciplines/survivability/rcs_calculation.m`, `rcs_plots.m` | Monostatic RCS of X1, X2 and X3 (10 GHz, VV, physical optics) and mean RCS | 2 figures (azimuth, polar), `rcs/x1_rcs_results.csv` etc. | |
| Lukas Sonnleitner | `lsonnlei` | `src/disciplines/subsystems/x2_avionics_baseline.m` | Avionics and flight-control design baseline as presented at CoDR | none (read by the tests) | |
| Lukas Sonnleitner | `lsonnlei` | `test/test_SYS*.m`, `test/test_SUB*.m` for the 38 Avionics & Controls requirements | Unit tests verifying the Avionics & Controls requirements (owner in `requirements.slreqx`) | none | |
| Harisankar Murugavel | `Harisankar-M05` | `studies/EWtrade.m` | Internal vs. external carriage trade, and electronic warfare (EW) capability tiers | `fig_carriage_trade_hari.png`, `fig_ew_trade_hari.png`, `fig_ew_pareto_hari.png` | |
| Aditya Chatterjee | | `src/disciplines/weights/cca_sizing_model.m` | Empty weight buildup and takeoff weight closure | `oew_vs_wto.png` | |
| Kapil Kulkarni, Aditya Chatterjee | | `studies/stores_carriage_cost.m` | Added cost and radar signature of internal, hybrid and external stores carriage | `fig_incremental_cost_matlab.png` | |
| Adam Osterhout | `adamo05-web` | `src/disciplines/aerodynamics/aerodynamic_model.m` | Drag, maximum lift, and stall and takeoff speed vs. wing sweep | 3 figures (shown on screen) | |
| Harrison Tracy | `harrisontracy123-commits` | `src/disciplines/aerodynamics/drag_estimator.m` | Drag polar and lift-to-drag ratio | 1 figure (shown on screen) | |
| Harrison Tracy | `harrisontracy123-commits` | `studies/aero_range_sweep.m` | Combat radius vs. aerodynamics for random configurations and comparator aircraft | 1 figure (shown on screen), `aero_configs.csv` | |
| Charles Hughes | `Chughes36` | `src/disciplines/propulsion/propulsion_model.m` | Thrust required and fuel flow at cruise and loiter | none (values only) | |
| Anthony Viselli | `anthonyv07-afk` | `studies/Propulsion_Graphs.m` | Takeoff weight vs. combat radius and vs. fuel consumption | 2 figures (shown on screen) | |

Generated figures and CSVs are written to `studies/results/`.

## AI use

Where AI tools helped write code, a comment in that file says so (see `trade_payload.m` and `unitCostDAPCA.m`).

**Architecture model (`platform/`).** Kapil Kulkarni built the System Composer model with an AI assistant (Claude). It was an iterative, back-and-forth process rather than a one-shot generation:

- **Platform modeling.** We agreed on the structure first: a lean RFLP model limited to what we presented at CoDR, with the X2 broken into groups that mirror our subteams (Aerodynamics, Airframe, Propulsion, Avionics, Mission and autonomy) and the options from our trades as variant components. The AI wrote `utilities/build_architecture.m`, which builds `top_level_arch.slx` from the saved sizing results and engine data, so the model updates when the sizing is rerun. We rebuilt and reviewed it in MATLAB several times, fixing problems we found along the way (stereotype data lost on save, stray default variant choices, overlapping layout).
- **Requirements.** The script links each SYS and SUB requirement to the function or part that meets it, and skips requirements marked Not applicable. We checked the links in the Requirements perspective.
- **Functional architecture.** `functional_arch.slx` holds six functions (launch, fly the mission, carry and release weapons, recover, stow, survive) connected as a mission thread, and `F_to_P.mldatx` allocates them to the physical parts. We reviewed the allocation and decided the changes to it ourselves.

We checked the values in the model against the sizing output (weights, fuel, radius, engine data). Design decisions in the model are the team's, taken from our CoDR.
