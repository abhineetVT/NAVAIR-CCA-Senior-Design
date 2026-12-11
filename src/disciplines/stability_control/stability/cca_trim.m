function tr = cca_trim(ac, d, W, V, rho, gam)
%CCA_TRIM  Longitudinal trim (the course's equilibrium f(x_eq, u_eq) = 0) on
%   a straight flight path of angle gam (rad) at true airspeed V (ft/s).
%
%   Lift = W cos(gam) and Cm = 0 give two linear equations in alpha and ds:
%       [CLa  CLds] [alpha]   [CL_req - CL0]
%       [Cma  Cmds] [ds   ] = [ -Cm0       ]
%   Thrust then balances drag along the path: T = D + W sin(gam).
%   (Thrust is assumed to act through the CG; the thrust-line offset z_T is
%   handled in the state-space model.)

qbar = 0.5*rho*V^2;
CL_req = W*cos(gam)/(qbar*ac.S);
M2 = [d.CLa d.CLds; d.Cma d.Cmds];
rhs = [CL_req - d.CL0; -d.Cm0];
sol = M2\rhs;
tr.alpha = sol(1);
tr.ds = sol(2);
tr.CL = CL_req;
tr.CD = d.CD0 + d.K*CL_req^2;
tr.T = qbar*ac.S*tr.CD + W*sin(gam);
tr.qbar = qbar;
tr.V = V;
tr.rho = rho;
tr.W = W;
tr.gam = gam;
end
