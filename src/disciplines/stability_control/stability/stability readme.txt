X2 (Fulmar) stability analysis - Lukas Sonnleitner, Avionics & Controls

AI Disclaimer: AI was used to help write the code for this. Everything was checked by hand, sources read, and most of it was also based on prompts given based on knowledge acquired in lectures during AOE 4004, and AOE 3134, which in turn was also used to verify whether methods and sources were good.

Run cca_sc_analysis.m. It prints the neutral point, the static margin at each
strike-mission point, the approach speed and stabilator trim at landing, and the
bare-airframe lateral A matrix with its eigenvalues and mode shapes, and saves
studies/results/fig_cg_shift_x2.png.

Where the numbers come from
- Weights and CGs: src/data/aircraft/x2_mass_table.csv, the internal-component
  point-mass model (31 items, 17,218 lb), read by cca_mass_points.m.
- Aerodynamic derivatives: VSPAERO 3.57.1 vortex-lattice run on X2_V3.vsp3
  (outer mold line), M 0.15, alpha 14 deg, moment reference x = 20.2 ft.
  Typed into cca_sc_inputs.m; cca_aero_derivs.m moves them to the CG and rotates
  the lateral terms into stability axes.
- Inertias at landing: OpenVSP Mass Properties on x2_internal.vsp3 (sets MP_TOGW,
  MP_NoStores, MP_ZeroFuel), combined by the parallel-axis theorem in
  cca_sc_inputs.m and rotated into stability axes in cca_lat_ss.m.
- Not from VSPAERO: fuselage Cn_beta (Raymer Eq. 16.47), landing-flaperon
  increments (earlier strip-theory estimate),
  CYp and CYr (set to zero). Each is tagged in cca_sc_inputs.m.

Files
  cca_sc_inputs.m      reference geometry, VSPAERO derivatives, approach condition
  cca_mass_points.m    weight and CG at takeoff, before/after release, landing, bring-back
  cca_aero_derivs.m    derivatives moved to a CG, lateral terms in stability axes
  cca_approach_speed.m approach speed and stabilator trim at the AoA limit
  cca_lat_ss.m         lateral-directional A matrix
  cca_sc_analysis.m    main script
