function [A, B] = cca_lat_ss(ac, d, tr)
%CCA_LAT_SS  Linear lateral-directional model about a trim point. Stability axes.
%
%   x = [beta (rad); p (rad/s); r (rad/s); phi (rad)]
%   u = [da (rad, flaperon differential); dr (rad, rudders); dsd (rad, stabilator differential)]
%   [C: Etkin & Reid Ch. 4; Nelson Ch. 5. Primed L', N' include Ixz.]

m = tr.W/ac.g;
Ixx = ac.b^2*tr.W*ac.Rx^2/(4*ac.g);
Izz = ((ac.b + ac.L_total)/2)^2*tr.W*ac.Rz^2/(4*ac.g);
Ixz = ac.Ixz;
V = tr.V;
qS = tr.qbar*ac.S;
b = ac.b;
th0 = tr.gam;

Yb = qS*d.CYb/m;
Yp = qS*b*d.CYp/(2*m*V);
Yr = qS*b*d.CYr/(2*m*V);
Lb = qS*b*d.Clb/Ixx;
Lp = qS*b^2*d.Clp/(2*Ixx*V);
Lr = qS*b^2*d.Clr/(2*Ixx*V);
Nb = qS*b*d.Cnb/Izz;
Np = qS*b^2*d.Cnp/(2*Izz*V);
Nr = qS*b^2*d.Cnr/(2*Izz*V);

Lu = qS*b*[d.Clda, d.Cldr, d.Clds_d]/Ixx;
Nu = qS*b*[d.Cnda, d.Cndr, d.Cnds_d]/Izz;
Yu = qS*[d.CYda, d.CYdr, d.CYds_d]/m;

% primed (inertia-coupled) moment derivatives
G = 1/(1 - Ixz^2/(Ixx*Izz));
L1 = G*([Lb Lp Lr] + Ixz/Ixx*[Nb Np Nr]);
N1 = G*([Nb Np Nr] + Ixz/Izz*[Lb Lp Lr]);
Lu1 = G*(Lu + Ixz/Ixx*Nu);
Nu1 = G*(Nu + Ixz/Izz*Lu);

A = zeros(4,4);
A(1,:) = [Yb/V, Yp/V, Yr/V - 1, ac.g*cos(th0)/V];
A(2,:) = [L1, 0];
A(3,:) = [N1, 0];
A(4,:) = [0, 1, tan(th0), 0];

B = zeros(4,3);
B(1,:) = Yu/V;
B(2,:) = Lu1;
B(3,:) = Nu1;
end
