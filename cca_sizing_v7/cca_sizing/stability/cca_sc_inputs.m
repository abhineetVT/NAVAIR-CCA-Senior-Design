function ac = cca_sc_inputs()
%CCA_SC_INPUTS  Geometry, mass and control-surface inputs for the stability
%   and control analysis of CCA Concept B (OpenVSP rev 4f).
%
%   Units: ft, lbf, slug, s. Angles are stored in rad unless the name ends
%   in _deg.
%
%   Source tags used in the comments:
%     [r4f]   CCA_ConceptB_r4f.vspscript (project file), part and line named
%     [JSON]  cca_requirements_conceptB_r4f.json (project file), key named
%     [README] CCA Sizing/openvsp/README.md (project file), section named
%     [RFP]   2026-2027 UG Team Navy RFP, paragraph number
%     [V]     checked against the source text in this work session
%     [C]     standard textbook relation; check the equation number in your copy
%     [A]     ASSUMPTION / placeholder. Replace when the real number exists.

%% ---------------- constants ----------------
ac.g = 32.174; % ft/s^2
ac.rho_sl = 0.0023769; % slug/ft^3, ISA sea level
ac.T_trop_R = 459.67 + 89.8; % R, tropical-day launch temperature [RFP 3.3.1 a]
ac.rho_trop = 2116.2/(1716.5*ac.T_trop_R); % slug/ft^3, ideal gas at SL pressure and 89.8 F
ac.a_sl = 1116.4; % ft/s, ISA sea-level speed of sound
ac.kt = 1.68781; % ft/s per knot

%% ---------------- wing (reference) ----------------
ac.S = 320; % ft^2, reference area [JSON geometry.wing_area_fixed_ft2]
ac.b = 32.0; % ft, span [r4f header comment]
ac.AR = 3.2; % [JSON geometry.AR]
ac.lam = 0.28; % taper ratio [JSON geometry.taper_ratio]
ac.cr = 15.625; % ft, centreline root chord [r4f Panel("Wing") call]
ac.ct = 4.375; % ft, tip chord [r4f Panel("Wing") call]
ac.cbar = 11.05; % ft, MAC [r4f WING comment]
ac.sweep_LE = 36.28*pi/180; % rad [r4f Panel("Wing") call]
ac.sweep_c4 = 29.17*pi/180; % rad [JSON geometry.sweep_c4_deg]
ac.x_LE_root = 13.2; % ft, wing apex station [r4f Place(wing,...)]
ac.x_ac_w = 20.73; % ft, MAC quarter-chord station [r4f WING comment]
ac.x_mac_LE = ac.x_ac_w - 0.25*ac.cbar; % ft, MAC leading-edge station
ac.z_w = 0.35; % ft, wing root height above body axis [r4f Place(wing,...)]
ac.dihedral = -2*pi/180; % rad [JSON geometry.dihedral_deg]
ac.i_w = 1*pi/180; % rad, wing incidence [JSON geometry.incidence_deg]
ac.alpha0L_w = -0.5*pi/180; % rad, zero-lift angle, 1% camber minus -2 deg washout [A]
ac.Cm_ac_w = -0.02; % wing-body Cm about its a.c., 1% camber [A]
ac.CD0_clean = 0.0135; % clean CD0 at low Mach [README Rev 2 closure table gives 0.013 at cruise] [A]
ac.dCD0_gear = 0.015; % gear-down increment [A] replace with VSPAERO ParasiteDrag + Raymer gear drag
ac.dCD0_flap = 0.010; % flaperon/LE-flap increment at landing setting [A]
ac.e = 0.92; % Oswald e; CcaAero.oswald_efficiency gives 0.92 (clamped) for this planform
ac.CLmax_land = 1.80; % CcaAero CLmax_clean 1.35 + CLmax_flaps_le 0.45 (project code value)
ac.alpha_lim_deg = 15; % usable AoA limit for launch/approach (tail-scrape, departure) [A]

%% ---------------- fuselage (for Cm_alpha and Cn_beta of the body) ----------------
fus_x = [0.0 2.4 5.4 9.0 13.0 17.5 22.0 26.5 30.0 32.8]; % ft [r4f fus_x]
fus_w = [0.55 1.85 3.30 4.90 6.10 6.70 6.80 6.30 5.40 3.30]; % ft [r4f fus_w]
fus_h = [0.42 1.30 2.30 3.55 4.35 4.65 4.45 3.85 3.45 2.95]; % ft [r4f fus_h]
vol = 0; % ft^3
for i = 1:length(fus_x)-1
    A1 = pi/4*fus_w(i)*fus_h(i); % ellipse area; super-ellipse sections are fuller, so this is low
    A2 = pi/4*fus_w(i+1)*fus_h(i+1);
    vol = vol + 0.5*(A1 + A2)*(fus_x(i+1) - fus_x(i));
end
ac.vol_fus = vol; % ft^3
ac.L_fus = 32.8; % ft, body length [r4f fus_x end]
ac.W_fus = 6.80; % ft, max body width [r4f fus_w]
ac.D_fus = 4.65; % ft, max body depth [r4f fus_h]
ac.K_fus = 0.015; % Raymer fuselage pitching-moment factor, per deg basis [C][A]
ac.L_total = 36.0; % ft, overall length [README Rev 4 packaging]

%% ---------------- all-moving stabilators (both sides) ----------------
ac.bh_panel = 7.5; % ft, exposed span per side [r4f Panel("Stabilator")]
ac.crh = 7.0; % ft [r4f Panel("Stabilator")]
ac.cth = 1.789; % ft [r4f Panel("Stabilator")]
ac.sweep_LE_h = 32*pi/180; % rad [r4f Panel("Stabilator")]
ac.y_root_h = 2.0; % ft, root station [r4f Place(ht,...)]
ac.x_LE_root_h = 28.6; % ft [r4f Place(ht,...)]
ac.z_h = 0.374; % ft [r4f Place(ht,...)]
ac.sweep_c4_h = 24.28*pi/180; % rad [JSON geometry.horizontal_tail.sweep_c4_deg]
ac.eta_h = 0.90; % tail dynamic-pressure ratio [C][A]
ac.ds_max = 25*pi/180; % rad, stabilator travel each way [A] (F-16-class value)
ac.ds_diff_max = 10*pi/180; % rad, differential travel reserved for roll [A]

%% ---------------- twin canted fins (both) ----------------
ac.bv_panel = 6.0; % ft, span along the fin [r4f Panel("Fin")]
ac.crv = 6.2; % ft [r4f Panel("Fin")]
ac.ctv = 3.5896; % ft [r4f Panel("Fin")]
ac.sweep_LE_v = 40*pi/180; % rad [r4f Panel("Fin")]
ac.sweep_c4_v = 36.14*pi/180; % rad [JSON geometry.vertical_tail.sweep_c4_deg]
ac.x_LE_root_v = 23.6; % ft [r4f Place(vt,...)]
ac.y_root_v = 2.45; % ft [r4f Place(vt,...)]
ac.z_root_v = 0.7748; % ft [r4f Place(vt,...)]
ac.Gam_v = 60*pi/180; % rad, fin dihedral from horizontal = 90 - 30 deg cant [r4f X_Rel_Rotation 60; JSON twin_vertical.cant_deg 30]
ac.eta_v = 0.95; % fin dynamic-pressure ratio [C][A]
ac.AR_v_endplate = 1.0; % body end-plate factor on fin AR; 1.0 = none (conservative) [A]

%% ---------------- control surfaces (THESE ARE THE SIZING VARIABLES) ----------------
% Flaperons on the wing trailing edge, inboard and outboard edges as fractions of the semispan
ac.fl_eta_in = 0.25; % inboard edge, 2y/b (y = 4.0 ft, just outboard of the body) [A]
ac.fl_eta_out = 0.90; % outboard edge, 2y/b (tip 10% left clean) [C: Raymer aileron guideline, outboard limit ~90% span]
ac.fl_cf = 0.25; % flaperon chord / local chord [C: Raymer aileron chord guideline ~0.15-0.25]
ac.da_max = 25*pi/180; % rad, differential (aileron) travel each way [A]
ac.df_land = 20*pi/180; % rad, symmetric landing/launch flaperon setting [A]
ac.flap_k = 0.85; % viscous/gap correction on thin-airfoil flap effectiveness [A]
ac.K_adverse = -0.15; % Cn_da = 2*K*CL*Cl_da, adverse-yaw factor [C: Nelson aileron yaw chart][A]
% Rudders on both fins
ac.ru_eta_in = 0.10; % inboard (root) edge as fraction of fin span [A]
ac.ru_eta_out = 0.90; % outboard (tip) edge as fraction of fin span [C: Raymer, rudders to ~90% of tail span]
ac.ru_cf = 0.30; % rudder chord / fin chord [C: Raymer rudder guideline 0.25-0.50]
ac.dr_max = 30*pi/180; % rad [A]

%% ---------------- mass ----------------
ac.W_TO = 16722; % lbf [README rev 4f expected result]
ac.W_fuel_loaded = 5226; % lbf [README rev 4f]
ac.W_fuel_cap = 5397; % lbf [README rev 4f]
ac.W_store_each = 204; % lbf [JSON weights.store_weight_each_lbf]
ac.n_store = 4; % [JSON geometry.stores.n_stores]
ac.W_avionics = 1000; % lbf [RFP 3.4.2 a; JSON weights.fixed_payload_lbf]
ac.OEW = ac.W_TO - ac.W_fuel_loaded - ac.n_store*ac.W_store_each - ac.W_avionics; % lbf (closes to 9,680)
ac.W_fuel_loiter = 200; % lbf, 10 min at 10 kft: 0.78/hr TSFC [JSON] x ~1,500 lbf drag x 1/6 hr [A]
ac.W_fuel_2attempts = 200; % lbf, two landing attempts [A]
% Arrestment landing weight [RFP 3.3.2 c]: loiter + 2 attempts + 25% max fuel + 50% stores
ac.W_land = ac.OEW + ac.W_avionics + ac.W_fuel_loiter + ac.W_fuel_2attempts + 0.25*ac.W_fuel_cap + 0.5*ac.n_store*ac.W_store_each;

% Radii of gyration, jet fighter: Rx 0.23, Ry 0.38, Rz 0.52 (Roskam method;
% Ixx = b^2 W Rx^2/(4g) etc.) [V: tabulated as Table 3.2 / Eq. 3.39 in the METU thesis
% "An Aircraft Design and Analysis Tool for a Fifth-Generation Fighter Jet", open.metu.edu.tr]
ac.Rx = 0.23;
ac.Ry = 0.38;
ac.Rz = 0.52;
ac.Ixz = 0; % slug ft^2, product of inertia [A]

% CG range. NO WEIGHT STATEMENT EXISTS YET, so these are placeholders.
% They are given as fraction of MAC; replace with the CG envelope from the weight & balance.
ac.xcg_fwd_mac = 0.10; % [A]
ac.xcg_aft_mac = 0.22; % [A]
ac.z_cg = 0.0; % ft, CG height on the body axis [A]

%% ---------------- propulsion ----------------
ac.T_SL_mil = 13000; % lbf [JSON propulsion.T_SL_each_lbf]
ac.ab_ratio = 1.69; % [JSON propulsion.ab_thrust_ratio]
ac.lapse_exp = 0.7; % thrust ~ sigma^0.7 [JSON propulsion.lapse_sigma_exp]
ac.z_T = 0.0; % ft, thrust line below CG (positive gives nose-up) [A: nozzle on body axis, r4f Nozzle]
ac.tau_eng = 1.0; % s, first-order spool-up time constant for waveoff [A]

%% ---------------- carrier operations ----------------
ac.gamma_gs = -4*pi/180; % rad, glideslope used by the Carrier Approach Criteria [V: NAWCADPAX/TR-2002/71 Sec. 5.1-5.2]
ac.k_app = 1.15; % V_app / V_stall (RFP 3.3.2 b needs > 1.10) [V: 1.15 Vs legacy method, NAWCADPAX/TR-2002/71 Sec. 2.5.2]
ac.V_app_max_kt = 145; % kt [RFP 3.3.2 b]
ac.V_xwind_kt = 30; % kt, Class IV Levels 1-2 [V: MIL-F-8785C 3.3.7, crosswind table]
ac.theta_deck = 3*pi/180; % rad, attitude at end of catapult stroke (nose strut kneel/extension) [A]
ac.sink_max = 10; % ft [RFP 3.3.1 b.i]
ac.CLfrac_launch = 0.90; % lift-limit end speed uses 0.9 CLmax [RFP 3.3.1 b.ii]

%% ---------------- derivative source switch ----------------
ac.use_vspaero = false; % true = overwrite estimates with numbers typed into cca_vspaero_derivs.m

%% ---------------- derived geometry (areas, arms, MACs) ----------------
ac = cca_geom_derived(ac);
end
