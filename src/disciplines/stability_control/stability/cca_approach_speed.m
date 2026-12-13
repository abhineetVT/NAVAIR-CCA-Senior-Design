function [V_app, Vs] = cca_approach_speed(ac, W, rho, x_cg)
%CCA_APPROACH_SPEED  Approach speed = the larger of k_app*Vs (stall margin)
%   and the speed at which the trimmed CL at the AoA limit holds the weight.

Vs = sqrt(2*W/(rho*ac.S*ac.CLmax_land)); % ft/s, landing configuration
d = cca_aero_derivs(ac, x_cg, 0.15, 0.9, ac.df_land);
a_lim = ac.alpha_lim_deg*pi/180;
ds_lim = -(d.Cm0 + d.Cma*a_lim)/d.Cmds; % stabilator to trim at the AoA limit
CL_lim = d.CL0 + d.CLa*a_lim + d.CLds*ds_lim;
V_lim = sqrt(2*W*cos(ac.gamma_gs)/(rho*ac.S*CL_lim));
V_app = max(ac.k_app*Vs, V_lim);
end
