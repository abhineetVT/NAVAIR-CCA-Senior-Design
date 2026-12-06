function [A, B, Bw] = cca_lon_ss(ac, d, tr, T_avail)
%CCA_LON_SS  Linear longitudinal model about a trim point (course Section 3:
%   A = df/dx, B = df/du at the equilibrium). Stability axes.
%
%   x = [du (ft/s); dalpha (rad); dq (rad/s); dtheta (rad)]
%   u = [dds (rad, stabilator); ddT (fraction of available thrust T_avail)]
%   w = [u_g (ft/s, tailwind gust along x); w_g (ft/s, downdraft, +down)]
%
%   Dimensional derivatives follow the usual small-perturbation build-up
%   [C: Etkin & Reid Ch. 4; Nelson Ch. 4]. The alpha-dot term is moved to
%   the left side: (V - Z_ad) alpha_dot = ..., then substituted into q_dot.

m = tr.W/ac.g;
Iyy = ac.L_total^2*tr.W*ac.Ry^2/(4*ac.g);
V = tr.V;
qS = tr.qbar*ac.S;
c = ac.cbar;
g0 = tr.gam; % stability axes: reference pitch attitude = flight path angle

CDa = 2*d.K*tr.CL*d.CLa;
Xu = -qS*2*tr.CD/(m*V); % jet thrust taken as constant with speed
Xa = qS*(tr.CL - CDa)/m;
Zu = -qS*2*tr.CL/(m*V);
Za = -qS*(d.CLa + tr.CD)/m;
Zad = -qS*c*d.CLad/(2*m*V);
Zq = -qS*c*d.CLq/(2*m*V);
Ma = qS*c*d.Cma/Iyy;
Mad = qS*c^2*d.Cmad/(2*Iyy*V);
Mq = qS*c^2*d.Cmq/(2*Iyy*V);
Mu = 0; % Cm_u = 0 at approach Mach
Zds = -qS*d.CLds/m;
Mds = qS*c*d.Cmds/Iyy;
XdT = T_avail*cos(tr.alpha)/m;
ZdT = -T_avail*sin(tr.alpha)/m;
MdT = T_avail*ac.z_T/Iyy;

den = V - Zad;
A = zeros(4,4);
A(1,:) = [Xu, Xa, 0, -ac.g*cos(g0)];
A(2,:) = [Zu, Za, V + Zq, -ac.g*sin(g0)]/den;
A(3,:) = [Mu, Ma, Mq, 0] + Mad*A(2,:);
A(4,:) = [0, 0, 1, 0];

B = zeros(4,2);
B(1,:) = [0, XdT];
B(2,:) = [Zds, ZdT]/den;
B(3,:) = [Mds, MdT] + Mad*B(2,:);

% Gusts change the air-relative u and alpha, so they enter through the
% aerodynamic columns of A (same idea as the road input B_w w in the
% course's suspension example). A downdraft w_g lowers alpha by w_g/V.
% Columns 1 and 2 of A hold only aerodynamic terms, so:
Bw = [-A(:,1), -A(:,2)/V];
end
