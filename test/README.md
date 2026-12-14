One MATLAB unit test per requirement. Each test file is named `test_<reqID>_<description>.m` and is linked to its requirement in `requirements/requirements.slreqx` as *Verified By* (the link is stored in the matching `test_<reqID>_<description>~m.slmx` file). Every active SYS, SUB and FT requirement has at least one linked test.

## How to run

With `team11_main.prj` open:

```matlab
results = runtests(proj_path("test"));
table(results)
```

Use `proj_path("test")` rather than a bare `"test"`, which can resolve to another `test` on the MATLAB path. To add a test, name it `test_<reqID>_<description>.m` and run `utilities/link_tests.m`, which creates the *Verified By* link.

## Reading the results

- **Passed:** the current design meets the requirement.
- **Failed:** the current design misses the requirement. These are open design findings, not broken tests. Current examples: stabilator and LERX edge alignment (SUB-082), nose-gear load share and turnover angle (SYS-061, SUB-042), air-to-air combat not modeled at maximum thrust (SUB-015), two AIM-120Ds in the sizing bay (SUB-013), recovery reserve basis (SYS-015) and MESM coverage (SYS-051).
- **Incomplete:** the design decision the test needs has not been made yet (for example a V-n diagram, a fatigue analysis or a digitized catapult chart). The message names the field to fill in and the file it goes in.

Most tests read the team's design records: `src/disciplines/subsystems/x2_*_baseline.m`, `x2_te_plan.m` and `src/disciplines/propulsion/x2_propulsion_baseline.m`. These hold only values the team decided at CoDR, with the slide cited on each line. Values not yet decided are commented out, so they cannot make a test pass. Other tests run the sizing code (`utilities/x2_sized_design.m`), the stability code or read the OpenVSP model (`utilities/x2_vsp.m`).



Section 1 Contribution: Lukas Sonnleitner

AI disclosure

Because most of the conditions were tested in the main sizing code as an output in the command window, and then manually checked, no dedicated test functions had been written prior to this assignment. As a result, to conform to the rubric requirements, the following was generated with AI to match some individual requirements:

* test\_SUB003\_LRU\_TRL.m
* test\_SUB004\_actuation\_redundancy.m
* test\_SUB008\_avionics\_data\_buses.m
* test\_SUB009\_JPALS\_receiver\_datalink.m
* test\_SUB012\_mission\_bay\_allocation.m
* test\_SUB055\_FCC\_redundancy.m
* test\_SUB056\_control\_loop\_margins.m
* test\_SUB057\_approach\_control\_power.m
* test\_SUB058\_glide\_path\_control.m
* test\_SUB059\_air\_data\_inertial\_redundancy.m
* test\_SUB060\_open\_mission\_architecture.m
* test\_SUB061\_mission\_sensors.m
* test\_SUB062\_avionics\_growth\_margin.m
* test\_SUB063\_built\_in\_test.m
* test\_SUB064\_LOS\_command\_link.m
* test\_SUB065\_BLOS\_link.m
* test\_SUB066\_Link16.m
* test\_SUB067\_emission\_control.m
* test\_SUB068\_GPS\_denied\_navigation.m
* test\_SUB071\_software\_assurance.m
* test\_SUB072\_weapons\_release\_interlock.m
* test\_SUB073\_electrical\_generation.m
* test\_SUB074\_emergency\_power.m
* test\_SUB076\_actuation\_power.m
* test\_SUB078\_store\_interface\_1760.m
* test\_SUB093\_EW\_provisions.m
* test\_SYS009\_reserved\_SWAPC\_MD5.m
* test\_SYS010\_JPALS\_auto\_landing.m
* test\_SYS016\_avionics\_weight\_A2A.m
* test\_SYS018\_avionics\_weight\_strike.m
* test\_SYS044\_EW\_self\_protection.m
* test\_SYS045\_cyber\_survivability.m
* test\_SYS046\_weapons\_release\_authority.m
* test\_SYS048\_control\_modes\_handover.m
* test\_SYS052\_E3\_HERO.m
* test\_SYS058\_crosswind\_airwake\_recovery.m
* test\_SYS060\_stability\_all\_loadings.m
* test\_SYS063\_mission\_modularity.m

Section contribution: Harisankar Murugavel

AI disclosure
The code below was written with AI assistance and checked by the author

* test_SUB013_weapons_bay_capacity.m
* test_SUB039_structural_weight_allocation.m
* test_SYS041_internal_carriage.m

Section Contribution: Adam Osterhout
The flight test requirements (FT001 through FT010) and x2_TE_plan.m codes were written with AI assistance.

Section Contribution: Kapil Kulkarni

AI disclosure
The tests below and the systems and safety design record `x2_systems_baseline.m` were written with AI assistance (Claude) and checked by the author. The design record holds only CoDR values with the slide cited; suggested values not yet decided are commented out.

* test\_SYS004\_subsystem\_TRL.m
* test\_SYS005\_ship\_residual\_risk.m
* test\_SYS006\_no\_single\_point\_failure.m
* test\_SYS038\_airworthiness.m
* test\_SYS040\_unit\_flyaway\_cost.m
* test\_SYS051\_MESM.m
* test\_SYS054\_system\_safety\_program.m
* test\_SYS064\_maintenance\_burden.m
* test\_SUB020\_process\_compliance.m
* test\_SUB087\_LRU\_replacement\_time.m
* test\_SUB090\_health\_monitoring.m
* test\_SUB091\_hazard\_analyses.m
* test\_SUB095\_unit\_cost\_allocation.m

Also written with AI assistance (Claude): `utilities/link_tests.m` (creates the Verified By links), `utilities/make_exports.m` (writes `exports/`), `utilities/x2_sized_design.m` (cached sizing run used by the tests) and `utilities/x2_vsp.m` (reads dimensions from `X2_V3.vsp3`). Claude also fixed small bugs in existing tests: a helper whose name started with "test" in `test_SUB092_verification_tracking.m`, and chained calls in `test_SUB016_dash_drag_divergence.m`, `test_SUB052_drag_buildup_basis.m`, `test_SYS012_catapult_min_end_airspeed.m` and `test_SYS025_sea_level_dash_speed.m`.



Airframe & Survivability (Harisankar Murugavel), with the design record `src/disciplines/subsystems/x2_airframe_baseline.m`:

* test\_SYS002\_maritime\_material\_life.m
* test\_SYS003\_material\_availability.m
* test\_SYS026\_five\_g\_mid\_mission.m
* test\_SYS027\_external\_carriage.m
* test\_SYS053\_shipboard\_environment.m
* test\_SYS061\_cg\_travel.m
* test\_SYS066\_service\_life.m
* test\_SUB002\_structural\_materials.m
* test\_SUB017\_primary\_structure.m
* test\_SUB032\_fuel\_tank\_fire\_protection.m
* test\_SUB034\_factor\_of\_safety.m
* test\_SUB035\_carrier\_loads.m
* test\_SUB036\_weapons\_bay\_structure.m
* test\_SUB038\_fatigue\_damage\_tolerance.m
* test\_SUB077\_bay\_launchers\_release.m
* test\_SUB079\_external\_stations.m
* test\_SUB080\_safe\_separation.m
* test\_SUB082\_edge\_alignment.m
* test\_SUB083\_apertures\_antennas.m
* test\_SUB084\_LO\_maintainability.m
* test\_SUB085\_vulnerability\_reduction.m
* test\_SUB086\_signature\_method.m
* test\_SUB089\_corrosion\_control\_access.m

Propulsion (Anthony Viselli), with the design record `src/disciplines/propulsion/x2_propulsion_baseline.m`:

* test\_SYS043\_infrared\_signature.m
* test\_SUB015\_sustained\_thrust.m
* test\_SUB021\_inlet\_capture\_area.m
* test\_SUB022\_inlet\_distortion.m
* test\_SUB023\_fod\_steam\_ingestion.m
* test\_SUB024\_engine\_face\_line\_of\_sight.m
* test\_SUB025\_waveoff\_thrust\_response.m
* test\_SUB026\_power\_extraction.m
* test\_SUB027\_engine\_start.m
* test\_SUB028\_installed\_performance.m
* test\_SUB075\_avionics\_cooling.m
* test\_SUB088\_engine\_removal.m

Carrier Suitability (Aditya Chatterjee), with the design record `src/disciplines/subsystems/x2_carrier_baseline.m`:

* test\_SYS007\_carrier\_classes.m
* test\_SYS011\_tropical\_day\_launch.m
* test\_SYS028\_zero\_wod\_launch.m
* test\_SYS029\_recovery\_15kt\_wod.m
* test\_SYS035\_folded\_height.m
* test\_SYS036\_hook\_strength.m
* test\_SYS055\_emals\_aag.m
* test\_SYS056\_deck\_handling.m
* test\_SYS059\_catapult\_sink\_trade.m
* test\_SYS062\_ordnance\_bring\_back.m
* test\_SYS065\_combat\_turnaround.m
* test\_SUB011\_gear\_hook\_design\_condition.m
* test\_SUB041\_design\_sink\_speed.m
* test\_SUB042\_ground\_stability.m
* test\_SUB043\_launch\_bar.m
* test\_SUB044\_hook\_geometry.m
* test\_SUB045\_tail\_down\_clearance.m
* test\_SUB046\_tiedown\_towing.m

Flight Test (Adam Osterhout), with the entry-into-service timeline (CoDR slide 41) added to `src/disciplines/subsystems/x2_te_plan.m`:

* test\_SYS039\_IOC\_capability.m
