function ac = cca_sc_inputs()
%CCA_SC_INPUTS  Inputs for the X2 (Fulmar) stability analysis: reference
%   geometry, the VSPAERO stability derivatives, and the carrier approach
%   condition. Weights and CGs come from x2_mass_table.csv through
%   cca_mass_points.m, not from this file.
%
%   Units: ft, lbf, slug, s. Angles in rad. Derivatives per rad.
%   Model axes for stations: x aft from the nose (OpenVSP).
%
%   Source tags:
%     [VSPAERO] VSPAERO 3.57.1 VLM run on X2_V3.vsp3, outer mold line only,
%               M 0.15, alpha 14 deg, reference S/b/cbar below, moment
%               reference x_ref. Static terms are finite differences of
%               converged runs (alpha fit over 10-18 deg, beta +-2 deg,
%               stabilator +-2 deg); rate terms from the converged .stab file.
%               Doc "X-2 Weight & Balance and Stability Analysis", Step 3 table.
%     [RAYMER]  D. Raymer, Aircraft Design: A Conceptual Approach, 2nd ed., 1992
%     [RFP]     2026-2027 UG Team Navy RFP, paragraph number
%     [CODE]    estimate from the earlier strip-theory code, still used where VSPAERO has no answer
%     [A]       assumption, replace when a better number exists

%% constants
ac.g = 32.174; % ft/s^2
ac.rho_sl = 0.0023769; % slug/ft^3, ISA sea level
ac.a_sl = 1116.4; % ft/s, ISA sea-level speed of sound
ac.kt = 1.68781; % ft/s per knot

%% reference geometry (same values set in the VSPAERO reference panel)
ac.S = 320; % ft^2, wing reference area [CoDR slide 25; JSON geometry.wing_area_fixed_ft2]
ac.b = 32.0; % ft, span [CoDR slide 25; X2_V3.vsp3 Wing]
ac.cbar = 11.055; % ft, MAC [X2_V3.vsp3 Wing]
ac.x_mac_LE = 17.971; % ft from nose, MAC leading edge [X2_V3.vsp3 Wing; x2_mass_table.csv]
ac.L_total = 36.0; % ft, overall length [CoDR slide 25]

%% VSPAERO longitudinal derivatives, clean, about x_ref
ac.x_ref = 20.2; % ft from nose, VSPAERO moment reference [VSPAERO]
ac.alpha_run = 14*pi/180; % rad, alpha of the VSPAERO run, about the approach trim [VSPAERO]
ac.CL0 = 0.1422; % alpha-fit intercept, clean [VSPAERO]
ac.CLa = 3.382; % alpha fit [VSPAERO]
ac.CLq = 5.253; % .stab file [VSPAERO]
ac.CLds = 0.739; % stabilator +-2 deg, positive trailing edge down [VSPAERO]
ac.Cm0 = -0.0110; % alpha-fit intercept, clean, about x_ref [VSPAERO]
ac.Cma = 0.0626; % alpha fit, about x_ref [VSPAERO]
ac.Cmq = -2.606; % .stab file [VSPAERO]
ac.Cmds = -0.575; % stabilator +-2 deg, about x_ref [VSPAERO]

%% VSPAERO lateral-directional derivatives, body axes, about x_ref
% cca_aero_derivs.m rotates these into stability axes at alpha_run
ac.CYb = -0.358; % beta +-2 deg (unchanged by the rotation) [VSPAERO]
ac.Clb_body = -0.257; % beta +-2 deg [VSPAERO]
ac.Cnb_body = 0.110; % beta +-2 deg [VSPAERO]
ac.Clp_body = -0.338; % .stab file [VSPAERO]
ac.Cnp_body = -0.152; % .stab file [VSPAERO]
ac.Clr_body = 0.161; % .stab file [VSPAERO]
ac.Cnr_body = -0.039; % .stab file [VSPAERO]
ac.CYp = 0; % not in the VSPAERO table used here, small for this mode [A]
ac.CYr = 0; % not in the VSPAERO table used here, small for this mode [A]

%% fuselage side area, which the thin-surface VLM cannot see
% Raymer Eq. 16.47 (2nd ed. p. 440): Cn_beta_fus = -1.3*Vol/(S*b)*(D/W)
fus_x = [0.0 2.4 5.4 9.0 13.0 17.5 22.0 26.5 30.0 32.8]; % ft [X2_V3.vsp3 Fuselage stations]
fus_w = [0.55 1.85 3.30 4.90 6.10 6.70 6.80 6.30 5.40 3.30]; % ft [X2_V3.vsp3 Fuselage]
fus_h = [0.42 1.30 2.30 3.55 4.35 4.65 4.45 3.85 3.45 2.95]; % ft [X2_V3.vsp3 Fuselage]
vol = 0;
for i = 1:length(fus_x)-1
    A1 = pi/4*fus_w(i)*fus_h(i); % ellipse area at each station
    A2 = pi/4*fus_w(i+1)*fus_h(i+1);
    vol = vol + 0.5*(A1 + A2)*(fus_x(i+1) - fus_x(i));
end
ac.vol_fus = vol; % ft^3, about 515.5
ac.W_fus = 6.80; % ft, max body width [X2_V3.vsp3 Fuselage]
ac.D_fus = 4.65; % ft, max body depth [X2_V3.vsp3 Fuselage]
ac.dCnb_fus = -1.3*ac.vol_fus/(ac.S*ac.b)*ac.D_fus/ac.W_fus; % about -0.0448 [RAYMER Eq. 16.47]

%% landing flaperons (the VSPAERO model has no flaps)
ac.df_land = 20*pi/180; % rad, landing setting [A]
ac.dCL0_flap = 0.2813; % CL increment at df_land [CODE strip theory, cca_aero_derivs.m before VSPAERO]
ac.dCm0_flap = -0.0442; % Cm increment at df_land, about x_ref [CODE strip theory]
ac.CLmax_land = 1.80; % CLmax clean 1.35 + flaps 0.45 [CcaAero.m; CoDR slide 28]
ac.CD0_land = 0.0385; % clean 0.0135 + gear 0.015 + flaps 0.010 [A]

%% inertia at the landing point, from the internal-component mass model
% OpenVSP Mass Properties on x2_internal.vsp3, sets MP_TOGW, MP_NoStores, MP_ZeroFuel (run 13 Dec 2026, 20 X slices):
% weight (lb), x y z CG (ft, OpenVSP axes, x aft, z up), Ixx Iyy Izz Ixz (lb ft^2 about the set's own CG)
TO = [17218.0 18.909 0.0 0.065 237474.975 1072816.374 1278886.107 -839.358]; % MP_TOGW
NS = [16402.0 19.104 0.0 0.105 236616.041 1049932.626 1256237.189 -3474.662]; % MP_NoStores
ZF = [11702.0 19.817 0.0 -0.110 125526.896 888657.143 992344.718 5485.617]; % MP_ZeroFuel
f_land = 1 - (2068 + 2084)/5516; % fuel left at landing, same burn as cca_mass_points.m
% move each set to the nose (parallel axis), then landing = zero fuel - stores + fuel left
O_TO = [TO(1), TO(1)*TO(2:4), TO(5) + TO(1)*(TO(3)^2 + TO(4)^2), TO(7) + TO(1)*(TO(2)^2 + TO(3)^2), TO(8) + TO(1)*TO(2)*TO(4)];
O_NS = [NS(1), NS(1)*NS(2:4), NS(5) + NS(1)*(NS(3)^2 + NS(4)^2), NS(7) + NS(1)*(NS(2)^2 + NS(3)^2), NS(8) + NS(1)*NS(2)*NS(4)];
O_ZF = [ZF(1), ZF(1)*ZF(2:4), ZF(5) + ZF(1)*(ZF(3)^2 + ZF(4)^2), ZF(7) + ZF(1)*(ZF(2)^2 + ZF(3)^2), ZF(8) + ZF(1)*ZF(2)*ZF(4)];
O_L = O_ZF - (O_TO - O_NS) + f_land*(O_TO - O_ZF); % [W, Wx, Wy, Wz, Ixx, Izz, Ixz] about the nose
W_L = O_L(1);
c_L = O_L(2:4)/W_L; % landing CG, gear retracted
ac.Ixx_b = (O_L(5) - W_L*(c_L(2)^2 + c_L(3)^2))/ac.g; % slug ft^2, body axes, about 4,742
ac.Izz_b = (O_L(6) - W_L*(c_L(1)^2 + c_L(2)^2))/ac.g; % slug ft^2, body axes, about 32,268
ac.Ixz_b = (O_L(7) - W_L*c_L(1)*c_L(3))/ac.g; % slug ft^2, body axes, about 26 (x and z both flip, sign kept); either OpenVSP sign convention gives the same modes
% cca_lat_ss.m rotates these into stability axes at alpha_run

%% carrier approach
ac.gamma_gs = -4*pi/180; % rad, glideslope [NAWCADPAX/TR-2002/71 Sec. 5.1-5.2]
ac.k_app = 1.15; % V_app / V_stall [NAWCADPAX/TR-2002/71 Sec. 2.5.2; RFP 3.3.2 b needs > 1.10]
ac.alpha_lim_deg = 15; % usable AoA on approach, tail scrape [A]
ac.V_app = 90*ac.kt; % ft/s, approach speed 1.1 Vs at the RFP arrestment weight [CoDR slide 28; report Sec. III.D]
end
