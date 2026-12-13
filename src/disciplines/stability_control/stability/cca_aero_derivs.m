function d = cca_aero_derivs(ac, x_cg, M, CL, df)
%CCA_AERO_DERIVS  Stability derivatives (per rad) about a CG at station x_cg
%   (ft), Mach M, lift coefficient CL and symmetric flaperon setting df (rad).
%   Only what the CG-shift and Dutch roll analysis needs: the longitudinal
%   terms for the neutral point and approach speed, and the lateral-
%   directional stability derivatives for the A matrix.
%
%   Conceptual-design estimates (strip theory, lifting line, DATCOM-style
%   correlations) until the VSPAERO stability run replaces them.
%   Axes: x forward, y right, z down. p_hat = p*b/(2V), r_hat = r*b/(2V).

%% lift-curve slopes, Helmbold [C: Raymer Eq. 12.6, same form as CcaAero.m]
beta = sqrt(1 - M^2);
CLa_w = 2*pi*ac.AR/(2 + sqrt(4 + (ac.AR*beta)^2*(1 + tan(ac.sweep_c4)^2/beta^2)));
CLa_w0 = 2*pi*ac.AR/(2 + sqrt(4 + ac.AR^2*(1 + tan(ac.sweep_c4)^2)));
CLa_h = 2*pi*ac.AR_h/(2 + sqrt(4 + (ac.AR_h*beta)^2*(1 + tan(ac.sweep_c4_h)^2/beta^2)));
CLa_v = 2*pi*ac.AR_v/(2 + sqrt(4 + (ac.AR_v*beta)^2*(1 + tan(ac.sweep_c4_v)^2/beta^2)));

%% downwash at the stabilator [C: USAF DATCOM 4.4.1]
KA = 1/ac.AR - 1/(1 + ac.AR^1.7);
Kl = (10 - 3*ac.lam)/7;
lH = ac.x_ac_h - ac.x_ac_w; % ft, wing c/4 to tail c/4
hH = ac.z_h - ac.z_w; % ft, tail height above the wing root chord
KH = (1 - abs(hH/ac.b))/(2*lH/ac.b)^(1/3);
deda = 4.44*(KA*Kl*KH*sqrt(cos(ac.sweep_c4)))^1.19*(CLa_w/CLa_w0);

%% flaperon lift at the landing setting [C: thin-airfoil flap theory]
th = acos(2*ac.fl_cf - 1);
tau_f = (1 - (th - sin(th))/pi)*ac.flap_k;
xcp_f = 0.25 + 0.5*sin(th)*(1 - cos(th))/(2*(pi - th + sin(th))); % chord fraction where the flap lift acts
y1 = ac.fl_eta_in*ac.b/2;
y2 = ac.fl_eta_out*ac.b/2;
cint = @(y) ac.cr*(y - (1 - ac.lam)*y^2/ac.b); % integral of c(y) dy
S_fl = 2*(cint(y2) - cint(y1)); % ft^2, flapped wing area
ym = 0.5*(y1 + y2);
c_ym = ac.cr*(1 - (1 - ac.lam)*2*ym/ac.b);
x_cp_flap = ac.x_LE_root + ym*tan(ac.sweep_LE) + xcp_f*c_ym; % ft
sweep_TE = atan(tan(ac.sweep_LE) - 2*(ac.cr - ac.ct)/ac.b);
CLdf = CLa_w*tau_f*S_fl/ac.S*cos(sweep_TE);

%% longitudinal
kh = ac.eta_h*ac.Sh/ac.S*CLa_h; % stabilator lift per rad of tail AoA, on S
kv = ac.eta_v*ac.Sv/ac.S*CLa_v*cos(ac.Gam_v)^2; % canted-fin share of lift [C: NACA TR-823]
arm_h = (ac.x_ac_h - x_cg)/ac.cbar;
arm_v = (ac.x_ac_v - x_cg)/ac.cbar;
eps0 = ac.i_w - ac.alpha0L_w + CLdf*df/CLa_w;

d.CLa = CLa_w + (kh + kv)*(1 - deda);
d.CLds = kh;
d.CL0 = CLa_w*(ac.i_w - ac.alpha0L_w) + CLdf*df - (kh + kv)*deda*eps0;
Cma_fus = ac.K_fus*ac.W_fus^2*ac.L_fus/(ac.cbar*ac.S)*180/pi; % [C: Raymer fuselage Cm_alpha]
d.Cma = CLa_w*(x_cg - ac.x_ac_w)/ac.cbar + Cma_fus - (kh*arm_h + kv*arm_v)*(1 - deda);
d.Cmds = -kh*arm_h;
d.Cm0 = ac.Cm_ac_w + CLa_w*(ac.i_w - ac.alpha0L_w)*(x_cg - ac.x_ac_w)/ac.cbar + CLdf*df*(x_cg - x_cp_flap)/ac.cbar + (kh*arm_h + kv*arm_v)*deda*eps0;
d.x_np = x_cg - d.Cma*ac.cbar/d.CLa; % ft, stick-fixed neutral point

%% lateral-directional
CD0 = ac.CD0_clean;
if df > 0
    CD0 = ac.CD0_clean + ac.dCD0_gear + ac.dCD0_flap;
end
l_v = ac.x_ac_v - x_cg; % ft, fin arm
h_v = ac.z_ac_v - ac.z_cg; % ft, fin a.c. above CG
r_v = h_v + ac.y_ac_v/tan(ac.Gam_v); % ft, rolling-moment arm of the canted-fin side force
sf = 0.724 + 3.06*(ac.Sv/ac.S)/(1 + cos(ac.sweep_c4)) + 0.4*(-ac.z_w)/ac.D_fus + 0.009*ac.AR; % [C: Nelson/DATCOM sidewash]
CYb_v = -sf*ac.Sv/ac.S*CLa_v*sin(ac.Gam_v)^2;
S0 = pi/4*ac.W_fus*ac.D_fus; % ft^2, max body cross-section

d.CYb = CYb_v - 2*S0/ac.S; % fin + body [C: DATCOM]
d.Cnb = -CYb_v*l_v/ac.b - 1.3*ac.vol_fus/(ac.S*ac.b)*(ac.D_fus/ac.W_fus); % fin + body [C: Raymer]
Clb_dih = -CLa_w*ac.dihedral/6*(1 + 2*ac.lam)/(1 + ac.lam); % [C: strip theory]
Clb_sweep = -CL*tan(ac.sweep_c4)*(1 + 2*ac.lam)/(3*(1 + ac.lam)); % [C: strip theory]
d.Clb = Clb_dih + Clb_sweep + CYb_v*r_v/ac.b;

Clp_w = -CLa_w/12*(1 + 3*ac.lam)/(1 + ac.lam); % [C: Nelson]
Clp_h = -CLa_h/12*(1 + 3*ac.lam_h)/(1 + ac.lam_h)*ac.eta_h*ac.Sh/ac.S*(ac.bh/ac.b)^2;
d.CYp = 2*CYb_v*r_v/ac.b;
d.Clp = Clp_w + Clp_h + 2*CYb_v*r_v^2/ac.b^2;
d.Cnp = -CL/8 - 2*CYb_v*r_v*l_v/ac.b^2; % [C: Nelson]

d.CYr = -2*CYb_v*l_v/ac.b;
d.Clr = CL/4 - 2*CYb_v*l_v*r_v/ac.b^2; % [C: Nelson]
d.Cnr = -CD0/4 + 2*CYb_v*l_v^2/ac.b^2;
end
