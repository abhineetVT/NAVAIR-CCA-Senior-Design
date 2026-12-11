function d = cca_aero_derivs(ac, x_cg, M, CL, df)
%CCA_AERO_DERIVS  Non-dimensional stability and control derivatives, per rad,
%   about a CG at station x_cg (ft), Mach M, trim lift coefficient CL and
%   symmetric flaperon setting df (rad).
%
%   These are CONCEPTUAL-DESIGN ESTIMATES (strip theory, lifting-line,
%   DATCOM-style correlations). They exist so the analysis runs before the
%   VSPAERO stability run is done. Once you have VSPAERO numbers, type them
%   into cca_vspaero_derivs.m and set ac.use_vspaero = true; every number you
%   enter there overwrites the estimate here.
%
%   Sign conventions (body/stability axes, x fwd, y right, z down):
%     ds  stabilator, positive trailing edge DOWN (gives nose-down Cm)
%     da  flaperon differential, positive gives positive (right-wing-down) roll
%     dr  rudders, positive gives positive (nose-right) yaw
%     dsd stabilator differential, positive gives positive roll
%   Rate derivatives use p_hat = p*b/(2V), q_hat = q*cbar/(2V), r_hat = r*b/(2V).

%% lift-curve slopes: Helmbold relation, same form as CcaAero.lift_curve_slope [C: Raymer Eq. 12.6 per CcaAero.m header]
beta = sqrt(1 - M^2);
CLa_w = 2*pi*ac.AR/(2 + sqrt(4 + (ac.AR*beta)^2*(1 + tan(ac.sweep_c4)^2/beta^2)));
CLa_w0 = 2*pi*ac.AR/(2 + sqrt(4 + ac.AR^2*(1 + tan(ac.sweep_c4)^2)));
CLa_h = 2*pi*ac.AR_h/(2 + sqrt(4 + (ac.AR_h*beta)^2*(1 + tan(ac.sweep_c4_h)^2/beta^2)));
CLa_v = 2*pi*ac.AR_v/(2 + sqrt(4 + (ac.AR_v*beta)^2*(1 + tan(ac.sweep_c4_v)^2/beta^2)));

%% downwash at the stabilator: DATCOM-type correlation [C: USAF DATCOM 4.4.1; also Roskam Part VI]
KA = 1/ac.AR - 1/(1 + ac.AR^1.7);
Kl = (10 - 3*ac.lam)/7;
lH = ac.x_ac_h - ac.x_ac_w; % ft, wing MAC c/4 to tail MAC c/4
hH = ac.z_h - ac.z_w; % ft, tail height above wing root chord plane
KH = (1 - abs(hH/ac.b))/(2*lH/ac.b)^(1/3);
deda = 4.44*(KA*Kl*KH*sqrt(cos(ac.sweep_c4)))^1.19*(CLa_w/CLa_w0);

%% flaperon section effectiveness: thin-airfoil flap theory (Glauert) [C]
th = acos(2*ac.fl_cf - 1);
tau_f = (1 - (th - sin(th))/pi)*ac.flap_k;
xcp_f = 0.25 + 0.5*sin(th)*(1 - cos(th))/(2*(pi - th + sin(th))); % chord fraction where the flap lift increment acts
th_r = acos(2*ac.ru_cf - 1);
tau_r = (1 - (th_r - sin(th_r))/pi)*ac.flap_k;

%% wing chord integrals between the flaperon edges
y1 = ac.fl_eta_in*ac.b/2;
y2 = ac.fl_eta_out*ac.b/2;
cfun_int = @(y) ac.cr*(y - (1 - ac.lam)*y^2/ac.b); % integral of c(y) dy
cyfun_int = @(y) ac.cr*(y^2/2 - (1 - ac.lam)*2*y^3/(3*ac.b)); % integral of c(y)*y dy
S_fl = 2*(cfun_int(y2) - cfun_int(y1)); % ft^2, flapped wing area, both sides
ym = 0.5*(y1 + y2);
cm_loc = ac.cr*(1 - (1 - ac.lam)*2*ym/ac.b);
x_cp_flap = ac.x_LE_root + ym*tan(ac.sweep_LE) + xcp_f*cm_loc; % ft, where the flap lift acts
sweep_TE = atan(tan(ac.sweep_LE) - 2*(ac.cr - ac.ct)/ac.b);
CLdf = CLa_w*tau_f*S_fl/ac.S*cos(sweep_TE); % per rad of symmetric flaperon

%% longitudinal
kh = ac.eta_h*ac.Sh/ac.S*CLa_h; % stabilator lift per rad of tail AoA, on S_ref
kv = ac.eta_v*ac.Sv/ac.S*CLa_v*cos(ac.Gam_v)^2; % canted-fin share of lift per rad (cos^2 projection) [C: NACA TR-823 V-tail projection]
arm_h = (ac.x_ac_h - x_cg)/ac.cbar;
arm_v = (ac.x_ac_v - x_cg)/ac.cbar;
eps0_ang = ac.i_w - ac.alpha0L_w + CLdf*df/CLa_w; % downwash at alpha = 0 is deda times this

d.CLa = CLa_w + (kh + kv)*(1 - deda);
d.CLds = kh;
d.CL0 = CLa_w*(ac.i_w - ac.alpha0L_w) + CLdf*df - (kh + kv)*deda*eps0_ang;
d.CLdf = CLdf;

Cma_fus = ac.K_fus*ac.W_fus^2*ac.L_fus/(ac.cbar*ac.S)*180/pi; % [C: Raymer fuselage Cm_alpha, per-deg form converted to per rad]
d.Cma = CLa_w*(x_cg - ac.x_ac_w)/ac.cbar + Cma_fus - (kh*arm_h + kv*arm_v)*(1 - deda);
d.Cmds = -kh*arm_h;
d.Cm0 = ac.Cm_ac_w + CLa_w*(ac.i_w - ac.alpha0L_w)*(x_cg - ac.x_ac_w)/ac.cbar + CLdf*df*(x_cg - x_cp_flap)/ac.cbar + (kh*arm_h + kv*arm_v)*deda*eps0_ang;
d.x_np = x_cg - d.Cma*ac.cbar/d.CLa; % ft, stick-fixed neutral point

% tail damping and downwash lag [C: Nelson, Flight Stability and Automatic Control, Ch. 3 tail-only estimates; x1.1 for wing/body is a common allowance]
d.CLq = 2*(kh*arm_h + kv*arm_v);
d.Cmq = -2*(kh*arm_h^2 + kv*arm_v^2)*1.1;
d.CLad = 2*(kh*arm_h + kv*arm_v)*deda;
d.Cmad = -2*(kh*arm_h^2 + kv*arm_v^2)*deda;

d.CD0 = ac.CD0_clean;
if df > 0
    d.CD0 = ac.CD0_clean + ac.dCD0_gear + ac.dCD0_flap;
end
d.K = 1/(pi*ac.AR*ac.e);

%% lateral-directional
l_v = ac.x_ac_v - x_cg; % ft
h_v = ac.z_ac_v - ac.z_cg; % ft, fin a.c. above CG
r_v = h_v + ac.y_ac_v/tan(ac.Gam_v); % ft, rolling-moment arm of the canted-fin side force (h + y*cot(Gamma), derived for twin canted fins)
sf = 0.724 + 3.06*(ac.Sv/ac.S)/(1 + cos(ac.sweep_c4)) + 0.4*(-ac.z_w)/ac.D_fus + 0.009*ac.AR; % eta_v*(1 + dsigma/dbeta) [C: Nelson/DATCOM sidewash fit]

CYb_v = -sf*ac.Sv/ac.S*CLa_v*sin(ac.Gam_v)^2;
S0 = pi/4*ac.W_fus*ac.D_fus; % ft^2, max body cross-section
CYb_body = -2*S0/ac.S; % [C: DATCOM wing-body sideforce, K_i = 1 for a mid wing]
d.CYb = CYb_v + CYb_body;
d.Cnb = -CYb_v*l_v/ac.b - 1.3*ac.vol_fus/(ac.S*ac.b)*(ac.D_fus/ac.W_fus); % fin + body [C: Raymer body Cn_beta]
Clb_dih = -CLa_w*ac.dihedral/6*(1 + 2*ac.lam)/(1 + ac.lam); % [C: strip theory]
Clb_sweep = -CL*tan(ac.sweep_c4)*(1 + 2*ac.lam)/(3*(1 + ac.lam)); % [C: strip theory, swept wing]
d.Clb = Clb_dih + Clb_sweep + CYb_v*r_v/ac.b;

% roll rate
Clp_w = -CLa_w/12*(1 + 3*ac.lam)/(1 + ac.lam); % [C: Nelson strip theory]
Clp_h = -CLa_h/12*(1 + 3*ac.lam_h)/(1 + ac.lam_h)*ac.eta_h*ac.Sh/ac.S*(ac.bh/ac.b)^2;
d.CYp = 2*CYb_v*r_v/ac.b;
d.Clp = Clp_w + Clp_h + 2*CYb_v*r_v^2/ac.b^2;
d.Cnp = -CL/8 - 2*CYb_v*r_v*l_v/ac.b^2; % wing term [C: Nelson]

% yaw rate
d.CYr = -2*CYb_v*l_v/ac.b;
d.Clr = CL/4 - 2*CYb_v*l_v*r_v/ac.b^2; % wing term [C: Nelson]
d.Cnr = -d.CD0/4 + 2*CYb_v*l_v^2/ac.b^2;

% flaperon differential (aileron function)
d.Clda = 2*CLa_w*tau_f/(ac.S*ac.b)*(cyfun_int(y2) - cyfun_int(y1))*cos(sweep_TE); % [C: Nelson strip integral]
d.Cnda = 2*ac.K_adverse*CL*d.Clda;
d.CYda = 0;

% stabilator differential (rolling tail)
c_h_int = @(s) ac.crh*(s*(ac.y_root_h) + s^2/2 - (1 - ac.lam_h)/ac.bh_panel*(ac.y_root_h*s^2/2 + s^3/3)); % integral of c_h(s)*y ds, y = y_root + s
d.Clds_d = 2*ac.eta_h*CLa_h/(ac.S*ac.b)*(c_h_int(ac.bh_panel) - c_h_int(0));
d.Cnds_d = 0;
d.CYds_d = 0;

% rudders (both fins deflected together)
s1 = ac.ru_eta_in*ac.bv_panel;
s2 = ac.ru_eta_out*ac.bv_panel;
cv_int = @(s) ac.crv*(s - (1 - ac.ctv/ac.crv)*s^2/(2*ac.bv_panel));
k_span = (cv_int(s2) - cv_int(s1))/(ac.Sv/2); % fraction of fin area carrying rudder
d.CYdr = -ac.eta_v*ac.Sv/ac.S*CLa_v*tau_r*k_span*sin(ac.Gam_v);
d.Cndr = -d.CYdr*l_v/ac.b;
d.Cldr = d.CYdr*r_v/ac.b;

%% bookkeeping the scripts print or plot
d.CLa_w = CLa_w;
d.CLa_h = CLa_h;
d.CLa_v = CLa_v;
d.deda = deda;
d.tau_f = tau_f;
d.tau_r = tau_r;
d.S_flap = S_fl;
d.k_span_r = k_span;

%% optional VSPAERO overwrite
if ac.use_vspaero
    v = cca_vspaero_derivs();
    f = fieldnames(v);
    for i = 1:length(f)
        if ~isnan(v.(f{i}))
            d.(f{i}) = v.(f{i});
        end
    end
    d.x_np = x_cg - d.Cma*ac.cbar/d.CLa;
end
end
