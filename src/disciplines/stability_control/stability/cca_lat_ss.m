function A = cca_lat_ss(ac, d, W, V, rho)
%CCA_LAT_SS  Bare-airframe lateral-directional A matrix at weight W (lb),
%   airspeed V (ft/s) and density rho, on the approach glideslope.
%   x = [beta (rad); p (rad/s); r (rad/s); phi (rad)], stability axes.
%   The inertias are for the landing point only.
%   [Etkin & Reid Ch. 4; Nelson Ch. 5. Primed L', N' include Ixz.]

m = W/ac.g;
% landing-point inertias from the mass model (cca_sc_inputs.m), body to stability axes at alpha_run
a = ac.alpha_run;
Ixx = ac.Ixx_b*cos(a)^2 + ac.Izz_b*sin(a)^2 - ac.Ixz_b*sin(2*a); % slug ft^2
Izz = ac.Ixx_b*sin(a)^2 + ac.Izz_b*cos(a)^2 + ac.Ixz_b*sin(2*a); % slug ft^2
Ixz = 0.5*(ac.Ixx_b - ac.Izz_b)*sin(2*a) + ac.Ixz_b*cos(2*a); % slug ft^2, Ixz = integral of x*z dm
qS = 0.5*rho*V^2*ac.S;
b = ac.b;
th0 = ac.gamma_gs;

Yb = qS*d.CYb/m;
Yp = qS*b*d.CYp/(2*m*V);
Yr = qS*b*d.CYr/(2*m*V);
Lb = qS*b*d.Clb/Ixx;
Lp = qS*b^2*d.Clp/(2*Ixx*V);
Lr = qS*b^2*d.Clr/(2*Ixx*V);
Nb = qS*b*d.Cnb/Izz;
Np = qS*b^2*d.Cnp/(2*Izz*V);
Nr = qS*b^2*d.Cnr/(2*Izz*V);

G = 1/(1 - Ixz^2/(Ixx*Izz));
L1 = G*([Lb Lp Lr] + Ixz/Ixx*[Nb Np Nr]);
N1 = G*([Nb Np Nr] + Ixz/Izz*[Lb Lp Lr]);

A = [Yb/V, Yp/V, Yr/V - 1, ac.g*cos(th0)/V;
     L1, 0;
     N1, 0;
     0, 1, tan(th0), 0];
end
