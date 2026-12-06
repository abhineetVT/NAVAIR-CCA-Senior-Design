function [V_app, Vs, V_alim] = cca_approach_speed(ac, W, rho, xcg_fwd)
%CCA_APPROACH_SPEED  Approach speed = the larger of k_app*Vs (stall margin)
%   and the speed at which the TRIMMED CL at the AoA limit holds the weight.
%   Evaluated at the forward CG, where the stabilator down-load is largest.

r2d = 180/pi;
Vs = sqrt(2*W/(rho*ac.S*ac.CLmax_land)); % ft/s, landing configuration
d0 = cca_aero_derivs(ac, xcg_fwd, 0.15, 0.9, ac.df_land);
a_lim = ac.alpha_lim_deg/r2d;
ds_alim = -(d0.Cm0 + d0.Cma*a_lim)/d0.Cmds;
CL_alim = d0.CL0 + d0.CLa*a_lim + d0.CLds*ds_alim;
V_alim = sqrt(2*W*cos(ac.gamma_gs)/(rho*ac.S*CL_alim));
V_app = max(ac.k_app*Vs, V_alim);
end
