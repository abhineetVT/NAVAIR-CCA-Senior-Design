function out = cca_long_sim(ac, d, W, rho, s0, thr, ctrl, tf)
%CCA_LONG_SIM  Nonlinear longitudinal (3-DOF, vertical plane) simulation for
%   the catapult launch and the waveoff. This is the course's x_dot = f(x,u)
%   before linearisation, integrated with a fixed-step RK4 loop.
%
%   state s = [V; gamma; q; theta; h; x; T]
%     V (ft/s), gamma flight-path angle (rad), q (rad/s), theta (rad),
%     h height change (ft, + up), x distance (ft), T thrust (lbf)
%   thr.T_cmd (lbf) is commanded at t >= thr.t_on; thrust follows a
%     first-order lag with time constant ac.tau_eng.
%   ctrl.mode = 'fixed' : ds = ctrl.ds (hands-off launch with launch trim)
%   ctrl.mode = 'alpha' : ds = ctrl.ds0 + ctrl.Ka*(alpha - ctrl.alpha_cmd) + ctrl.Kq*q,
%                          limited to +/- ac.ds_max (simple AoA hold)
%   Aero: CL = CL0 + CLa*alpha + CLds*ds + CLq*q_hat, capped at ac.CLmax_land
%   (stall); CD = CD0 + K*CL^2; Cm = Cm0 + Cma*alpha + Cmds*ds + Cmq*q_hat.

dt = 0.01;
m = W/ac.g;
Iyy = ac.L_total^2*W*ac.Ry^2/(4*ac.g);
s = s0;
t = 0;
k = 1;
out.t = 0;
out.s = s0;
out.alpha = s0(4) - s0(2);
out.ds = NaN;
while t(k) < tf
    k1 = lrates(s, t(k), ac, d, rho, thr, ctrl, m, Iyy);
    k2 = lrates(s + 0.5*dt*k1, t(k) + 0.5*dt, ac, d, rho, thr, ctrl, m, Iyy);
    k3 = lrates(s + 0.5*dt*k2, t(k) + 0.5*dt, ac, d, rho, thr, ctrl, m, Iyy);
    k4 = lrates(s + dt*k3, t(k) + dt, ac, d, rho, thr, ctrl, m, Iyy);
    s = s + dt/6*(k1 + 2*k2 + 2*k3 + k4);
    k = k + 1;
    t(k) = t(k-1) + dt;
    [~, ds_now] = lrates(s, t(k), ac, d, rho, thr, ctrl, m, Iyy);
    out.t(k) = t(k);
    out.s(:,k) = s;
    out.alpha(k) = s(4) - s(2);
    out.ds(k) = ds_now;
end
out.ds(1) = out.ds(2);
end

function [sd, ds] = lrates(s, tt, ac, d, rho, thr, ctrl, m, Iyy)
    V = s(1);
    gam = s(2);
    q = s(3);
    th = s(4);
    T = s(7);
    al = th - gam;
    if strcmp(ctrl.mode, 'fixed')
        ds = ctrl.ds;
    else
        ds = ctrl.ds0 + ctrl.Ka*(al - ctrl.alpha_cmd) + ctrl.Kq*q;
    end
    ds = max(-ac.ds_max, min(ac.ds_max, ds));
    qb = 0.5*rho*V^2;
    qh = q*ac.cbar/(2*V);
    CL = d.CL0 + d.CLa*al + d.CLds*ds + d.CLq*qh;
    CL = min(CL, ac.CLmax_land);
    CD = d.CD0 + d.K*CL^2;
    Cm = d.Cm0 + d.Cma*al + d.Cmds*ds + d.Cmq*qh;
    L = qb*ac.S*CL;
    D = qb*ac.S*CD;
    Mp = qb*ac.S*ac.cbar*Cm + T*ac.z_T;
    if tt >= thr.t_on
        Tc = thr.T_cmd;
    else
        Tc = thr.T0;
    end
    sd = zeros(7,1);
    sd(1) = (T*cos(al) - D)/m - ac.g*sin(gam);
    sd(2) = (L + T*sin(al))/(m*V) - ac.g*cos(gam)/V;
    sd(3) = Mp/Iyy;
    sd(4) = q;
    sd(5) = V*sin(gam);
    sd(6) = V*cos(gam);
    sd(7) = (Tc - T)/ac.tau_eng;
end
