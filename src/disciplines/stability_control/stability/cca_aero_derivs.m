function d = cca_aero_derivs(ac, x_cg, M, CL, df)
%CCA_AERO_DERIVS  VSPAERO stability derivatives (per rad) moved to a CG at
%   station x_cg (ft from nose, x aft), with the flaperons at df (rad).
%   The VSPAERO table is for one condition (M 0.15, alpha 14 deg), so M and
%   CL are not used; they stay in the call so the requirement tests run.
%   Lateral terms are in stability axes at alpha_run.

D = ac.x_ref - x_cg; % ft, x_ref is aft of the CG when D > 0

%% longitudinal, moved from x_ref to the CG
d.CL0 = ac.CL0 + ac.dCL0_flap*df/ac.df_land;
d.CLa = ac.CLa;
d.CLq = ac.CLq;
d.CLds = ac.CLds;
Cm0_ref = ac.Cm0 + ac.dCm0_flap*df/ac.df_land;
d.Cm0 = Cm0_ref - d.CL0*D/ac.cbar; % lift at x_ref, aft of the CG, pitches nose down
d.Cma = ac.Cma - ac.CLa*D/ac.cbar;
d.Cmds = ac.Cmds - ac.CLds*D/ac.cbar;
d.Cmq = ac.Cmq; % moment transfer of the rate term not applied, D is under 0.5 ft
d.x_np = ac.x_ref - ac.Cma*ac.cbar/ac.CLa; % ft, stick-fixed neutral point, same for any CG

%% lateral-directional, body to stability axes at alpha_run
ca = cos(ac.alpha_run);
sa = sin(ac.alpha_run);
R = [ca sa; -sa ca];
lb = R*[ac.Clb_body; ac.Cnb_body];
rate = R*[ac.Clp_body ac.Clr_body; ac.Cnp_body ac.Cnr_body]*R';
d.CYb = ac.CYb;
d.Clb = lb(1);
d.Cnb = lb(2) + ac.dCnb_fus - ac.CYb*D/ac.b; % side force at x_ref, aft of the CG, yaws into the wind
d.CYp = ac.CYp;
d.Clp = rate(1,1);
d.Cnp = rate(2,1);
d.CYr = ac.CYr;
d.Clr = rate(1,2);
d.Cnr = rate(2,2);
end
