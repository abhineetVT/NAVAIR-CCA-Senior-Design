function ac = cca_sc_inputs()
%CCA_SC_INPUTS  Geometry inputs for the X2 (Fulmar) stability analysis:
%   CG shift over the strike mission and the bare-airframe Dutch roll at
%   carrier approach. Weights and CGs come from x2_mass_table.csv through
%   cca_mass_points.m, not from this file.
%
%   Units: ft, lbf, slug, s. Angles in rad.
%
%   Source tags:
%     [VSP]  src/disciplines/geometry/openvsp_X2/X2_V3.vsp3, geom named
%     [JSON] src/data/aircraft/cca_requirements_x2.json, key named
%     [RFP]  2026-2027 UG Team Navy RFP, paragraph number
%     [C]    standard textbook relation
%     [A]    assumption, replace when a better number exists

%% constants
ac.g = 32.174; % ft/s^2
ac.rho_sl = 0.0023769; % slug/ft^3, ISA sea level
ac.a_sl = 1116.4; % ft/s, ISA sea-level speed of sound
ac.kt = 1.68781; % ft/s per knot

%% wing (reference)
ac.S = 320; % ft^2 [JSON geometry.wing_area_fixed_ft2]
ac.b = 32.0; % ft, span [VSP Wing]
ac.AR = 3.2; % [JSON geometry.AR]
ac.lam = 0.28; % taper ratio [JSON geometry.taper_ratio]
ac.cr = 15.625; % ft, centreline root chord [VSP Wing]
ac.ct = 4.375; % ft, tip chord [VSP Wing]
ac.cbar = 11.055; % ft, MAC [x2_mass_table.csv note, OpenVSP model]
ac.x_mac_LE = 17.971; % ft, MAC leading-edge station [x2_mass_table.csv note, OpenVSP model]
ac.x_ac_w = ac.x_mac_LE + 0.25*ac.cbar; % ft, MAC quarter-chord station
ac.sweep_LE = 36.28*pi/180; % rad [VSP Wing]
ac.sweep_c4 = 29.17*pi/180; % rad [JSON geometry.sweep_c4_deg]
ac.x_LE_root = 13.2; % ft, wing apex station [VSP Wing]
ac.z_w = 0.35; % ft, wing root height above body axis [VSP Wing]
ac.dihedral = -2*pi/180; % rad [JSON geometry.dihedral_deg]
ac.i_w = 1*pi/180; % rad, wing incidence [JSON geometry.incidence_deg]
ac.alpha0L_w = -0.5*pi/180; % rad, zero-lift angle, 1% camber with -2 deg washout [A]
ac.Cm_ac_w = -0.02; % wing-body Cm about its a.c., 1% camber [A]
ac.CD0_clean = 0.0135; % clean CD0 at low Mach [A] (CoDR slide 28 gives 0.0141 at cruise)
ac.dCD0_gear = 0.015; % gear-down increment [A]
ac.dCD0_flap = 0.010; % flaperon increment at the landing setting [A]
ac.CLmax_land = 1.80; % CLmax clean 1.35 + flaps 0.45 (CcaAero.m; CoDR slide 28)
ac.alpha_lim_deg = 15; % usable AoA on approach (tail scrape) [A]

%% fuselage
fus_x = [0.0 2.4 5.4 9.0 13.0 17.5 22.0 26.5 30.0 32.8]; % ft [VSP Fuselage stations]
fus_w = [0.55 1.85 3.30 4.90 6.10 6.70 6.80 6.30 5.40 3.30]; % ft [VSP Fuselage]
fus_h = [0.42 1.30 2.30 3.55 4.35 4.65 4.45 3.85 3.45 2.95]; % ft [VSP Fuselage]
vol = 0;
for i = 1:length(fus_x)-1
    A1 = pi/4*fus_w(i)*fus_h(i); % ellipse area of each station
    A2 = pi/4*fus_w(i+1)*fus_h(i+1);
    vol = vol + 0.5*(A1 + A2)*(fus_x(i+1) - fus_x(i));
end
ac.vol_fus = vol; % ft^3
ac.L_fus = 32.8; % ft, body length [VSP Fuselage]
ac.W_fus = 6.80; % ft, max body width [VSP Fuselage]
ac.D_fus = 4.65; % ft, max body depth [VSP Fuselage]
ac.K_fus = 0.015; % Raymer fuselage pitching-moment factor, per deg [C][A]
ac.L_total = 36.0; % ft, overall length [VSP]

%% all-moving stabilators (both sides)
ac.bh_panel = 7.5; % ft, exposed span per side [VSP Stabilator]
ac.crh = 7.0; % ft [VSP Stabilator]
ac.cth = 1.789; % ft [VSP Stabilator]
ac.sweep_LE_h = 32*pi/180; % rad [VSP Stabilator]
ac.sweep_c4_h = 24.28*pi/180; % rad [JSON geometry.horizontal_tail.sweep_c4_deg]
ac.y_root_h = 2.0; % ft, root station [VSP Stabilator]
ac.x_LE_root_h = 28.6; % ft [VSP Stabilator]
ac.z_h = 0.374; % ft [VSP Stabilator]
ac.eta_h = 0.90; % tail dynamic-pressure ratio [C][A]

%% twin canted fins (both)
ac.bv_panel = 6.0; % ft, span along the fin [VSP Fin]
ac.crv = 6.2; % ft [VSP Fin]
ac.ctv = 3.5896; % ft [VSP Fin]
ac.sweep_LE_v = 40*pi/180; % rad [VSP Fin]
ac.sweep_c4_v = 36.14*pi/180; % rad [JSON geometry.vertical_tail.sweep_c4_deg]
ac.x_LE_root_v = 23.6; % ft [VSP Fin]
ac.y_root_v = 2.45; % ft [VSP Fin]
ac.z_root_v = 0.7748; % ft [VSP Fin]
ac.Gam_v = 60*pi/180; % rad, fin dihedral = 90 - 30 deg cant [VSP Fin]
ac.eta_v = 0.95; % fin dynamic-pressure ratio [C][A]

%% flaperons (only the landing setting is used, for the approach lift)
ac.fl_eta_in = 0.25; % inboard edge, 2y/b [A]
ac.fl_eta_out = 0.90; % outboard edge, 2y/b [C: Raymer, outboard limit about 90% span]
ac.fl_cf = 0.25; % flaperon chord / local chord [C: Raymer 0.15-0.25]
ac.df_land = 20*pi/180; % rad, landing setting [A]
ac.flap_k = 0.85; % gap/viscous correction on thin-airfoil flap effectiveness [A]

%% inertia (Roskam radii of gyration, jet fighter)
ac.Rx = 0.23; % [C: Roskam, as tabulated in METU thesis Table 3.2]
ac.Rz = 0.52; % [C: same table]
ac.Ixz = 0; % slug ft^2 [A]
ac.z_cg = 0.0; % ft, CG height on the body axis (mass table z_cg is within 0.1 ft)

%% carrier approach
ac.gamma_gs = -4*pi/180; % rad, glideslope [NAWCADPAX/TR-2002/71 Sec. 5.1-5.2]
ac.k_app = 1.15; % V_app / V_stall [NAWCADPAX/TR-2002/71 Sec. 2.5.2; RFP 3.3.2 b needs > 1.10]

%% derived tail geometry
ac.Sh = 2*ac.bh_panel*(ac.crh + ac.cth)/2; % ft^2, both sides
ac.lam_h = ac.cth/ac.crh;
ac.cbar_h = 2/3*ac.crh*(1 + ac.lam_h + ac.lam_h^2)/(1 + ac.lam_h); % ft
ac.ymac_h = ac.bh_panel/3*(1 + 2*ac.lam_h)/(1 + ac.lam_h); % ft from the stabilator root
ac.x_ac_h = ac.x_LE_root_h + ac.ymac_h*tan(ac.sweep_LE_h) + 0.25*ac.cbar_h; % ft
ac.AR_h = (2*ac.bh_panel)^2/ac.Sh;
ac.bh = 2*(ac.y_root_h + ac.bh_panel); % ft, tip to tip

ac.Sv = 2*ac.bv_panel*(ac.crv + ac.ctv)/2; % ft^2, both fins
lv = ac.ctv/ac.crv;
ac.cbar_v = 2/3*ac.crv*(1 + lv + lv^2)/(1 + lv); % ft
ac.ymac_v = ac.bv_panel/3*(1 + 2*lv)/(1 + lv); % ft along the fin
ac.x_ac_v = ac.x_LE_root_v + ac.ymac_v*tan(ac.sweep_LE_v) + 0.25*ac.cbar_v; % ft
ac.z_ac_v = ac.z_root_v + ac.ymac_v*sin(ac.Gam_v); % ft above body axis
ac.y_ac_v = ac.y_root_v + ac.ymac_v*cos(ac.Gam_v); % ft from centreline
ac.AR_v = ac.bv_panel^2/(ac.Sv/2); % per fin
end
