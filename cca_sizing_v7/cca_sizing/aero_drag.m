function res = aero_drag(geom, flight)
%AERO_DRAG  Component drag build-up and trimmed drag polars from geometry.
%
%   RES = AERO_DRAG(GEOM, FLIGHT) runs the full pipeline:
%     1. mod_geometry  wetted areas, reference lengths, area distribution
%     2. mod_cd0       Raymer component build-up (Mach/Re dependent)
%     3. mod_lift      vortex-lattice: CLalpha, CL0, Cm, span loading
%     4. mod_induced   Trefftz-plane induced + trim + viscous lift-dependent
%     5. mod_wave      Korn/Lock transonic, Mach-plane area rule supersonic
%     6. mod_config    gear / stores / flaps / extra deltas
%     7. mod_polar     CD(M, CL, config) with uncertainty band
%     8. mod_post      L/Dmax, CL at L/Dmax, drag-rise Mach
%
%   AERO_DRAG with no arguments runs a single-aisle transport demo, prints
%   a summary and plots.  All units SI (m, m^2, deg for angle inputs).
%
%   GEOM fields (see demo_case for a complete example)
%     .surfaces(i)  .name .x .y .z .chord   LE stations, root -> tip
%                   .twist [deg] .tc .xc_tmax .camber (NACA m) .camber_pos (p)
%                   .symmetric .expStart (span arc where exposure starts)
%                   .Q .lam (laminar fraction) .k (roughness) .kappaA (Korn)
%                   .main (reference wing) .trim (all-moving trim surface)
%                   .tau (control effectiveness) .vlm (override auto)
%     .bodies(j)    .name .x .area .perimeter [.base .upsweep .Q .lam .k]
%     .nacelles(k)  .name .x .length .Dmax [.Dinlet .count .y .z .Q .lam .k]
%                   (even count with y ~= 0 is mirrored in pairs)
%     .stores/.gear/.inlets/.misc   .name .Dq [m^2] [.count .Q]
%     .flaps        .type ('plain'|'slotted'|'split') .cf_c .Sflapped
%                   .sweep_hinge [deg] .full_span
%     .Sref .cref .bref (optional, else from main wing)
%     .mass.xcg     (optional; enables trim)
%     .CD0_LP .Kvisc .CL_minD .Ewd   (optional empirical knobs)
%
%   FLIGHT fields
%     .M  .alt [m]  .CL  .CLcruise
%     .config  .gear .stores .flap_deg .extraDq
%     .unc     fractional 1-sigma-ish bands: .cd0 .ind .wave .cfg
%     .opts    .nspan .nchord .Mvlm_max .Msup .ngrid
%     .plot

if nargin == 0
    [geom, flight] = demo_case();
end
geom   = fill_geom_defaults(geom);
flight = fill_flight_defaults(flight);

res = run_pipeline(geom, flight);
res.post = mod_post(geom, flight, res);
res.geom = geom;
res.flight = flight;

if nargout == 0
    print_summary(flight, res);
end
if flight.plot || nargout == 0
    plot_results(flight, res);
end
end

% =========================================================================
function res = run_pipeline(g, fl)
res.geo   = mod_geometry(g, fl.opts);
res.cd0   = mod_cd0(g, fl, res.geo);
res.lift  = mod_lift(g, fl, res.geo);
res.ind   = mod_induced(g, fl, res.geo, res.cd0, res.lift);
res.wave  = mod_wave(g, fl, res.geo, res.lift);
res.cfg   = mod_config(g, fl, res.geo);
res.polar = mod_polar(fl, res, fl.CL);
end

% =========================================================================
% 1. GEOMETRY
% =========================================================================
function geo = mod_geometry(g, opts)
for i = 1:numel(g.surfaces)
    geo.surf(i) = surface_geometry(g.surfaces(i)); %#ok<AGROW>
end

im = find([g.surfaces.main], 1);
if isempty(im)
    a = [geo.surf.Sarc];
    a([geo.surf.vertical]) = 0;
    [~, im] = max(a);
end
geo.im = im;
w = geo.surf(im);
geo.Sref   = getdef(g, 'Sref', w.Sproj);
geo.cref   = getdef(g, 'cref', w.mac);
geo.bref   = getdef(g, 'bref', w.span);
geo.AR     = geo.bref^2 / geo.Sref;
geo.xref   = w.xmacLE + 0.25*w.mac;

geo.body = struct('name', {}, 'L', {}, 'Swet', {}, 'Amax', {}, 'dEq', {}, ...
    'f', {}, 'base', {}, 'upsweep', {}, 'Q', {}, 'lam', {}, 'k', {});
for j = 1:numel(g.bodies)
    b = g.bodies(j);
    B.name    = b.name;
    B.L       = b.x(end) - b.x(1);
    B.Swet    = trapz(b.x, b.perimeter);
    B.Amax    = max(b.area);
    B.dEq     = sqrt(4*B.Amax/pi);
    B.f       = B.L / B.dEq;
    B.base    = b.base;
    B.upsweep = b.upsweep*pi/180;
    B.Q = b.Q; B.lam = b.lam; B.k = b.k;
    geo.body(j) = B;
end
geo.dFus = max([0, geo.body.dEq]);

geo.nac = struct('name', {}, 'L', {}, 'Swet', {}, 'f', {}, 'count', {}, ...
    'Q', {}, 'lam', {}, 'k', {});
for k = 1:numel(g.nacelles)
    n = g.nacelles(k);
    xi = linspace(0, 1, 101);
    D  = nacelle_diameter(n, xi);
    N.name  = n.name;
    N.L     = n.length;
    N.Swet  = trapz(xi*n.length, pi*D);
    N.f     = n.length / n.Dmax;
    N.count = n.count;
    N.Q = n.Q; N.lam = n.lam; N.k = n.k;
    geo.nac(k) = N;
end

geo.elem = area_elements(g);
geo.xA = linspace(geo.elem.xmin, geo.elem.xmax, opts.ngrid)';
geo.A  = area_cut(geo.elem, geo.xA, 0, 0);
geo.volume = trapz(geo.xA, geo.A);
end

function S = surface_geometry(s)
x = s.x(:); y = s.y(:); z = s.z(:); c = s.chord(:); tc = s.tc(:);
ds   = hypot(diff(y), diff(z));
sArc = [0; cumsum(ds)];
nside = 1 + logical(s.symmetric);
c1 = c(1:end-1); c2 = c(2:end); cav = (c1 + c2)/2;
nseg = numel(ds);

S.name     = s.name;
S.vertical = sum(abs(diff(y))) < 0.3*sum(ds);
S.Sarc     = nside*sum(cav.*ds);
S.Sproj    = nside*sum(cav.*abs(diff(y)));
S.semispan = sArc(end);
if S.vertical
    S.span = sArc(end);
else
    S.span = nside*sum(abs(diff(y)));
end
S.mac    = sum(ds.*(c1.^2 + c1.*c2 + c2.^2)/3) / sum(cav.*ds);
S.xmacLE = sum(ds.*cav.*(x(1:end-1) + x(2:end))/2) / sum(ds.*cav);

% Sweep of the LE, c/4, c/2 and max-thickness lines, per segment
xm = mean(s.xc_tmax);
fr = [0 0.25 0.5 xm];
Lam = zeros(nseg, 4);
for q = 1:4
    Lam(:, q) = atan(((x(2:end) + fr(q)*c2) - (x(1:end-1) + fr(q)*c1)) ./ ds);
end

% Exposed portion (span arc beyond expStart)
Sexp = 0; I2 = 0; tcw = 0; wseg = zeros(nseg, 1);
for k = 1:nseg
    a = max(sArc(k), s.expStart);
    b = sArc(k+1);
    if b <= a, continue; end
    ca = c(k) + (c(k+1) - c(k))*(a - sArc(k))/ds(k);
    cb = c(k+1);
    dA = (ca + cb)/2*(b - a);
    Sexp = Sexp + dA;
    I2   = I2 + (b - a)*(ca^2 + ca*cb + cb^2)/3;
    tcw  = tcw + dA*(tc(k) + tc(k+1))/2;
    wseg(k) = dA;
end
if Sexp <= 0          % fully buried: keep form data, zero wetted area
    wseg = cav.*ds;
    S.lref = S.mac;
    S.tc   = sum(wseg.*(tc(1:end-1) + tc(2:end))/2)/sum(wseg);
else
    S.lref = I2/Sexp;
    S.tc   = tcw/Sexp;
end
wseg = wseg/sum(wseg);
S.LamLE = wseg'*Lam(:, 1);
S.Lamc4 = wseg'*Lam(:, 2);
S.Lamc2 = wseg'*Lam(:, 3);
S.Lamm  = wseg'*Lam(:, 4);
S.xm    = xm;
S.Sexp  = nside*Sexp;
if S.tc <= 0.05
    S.Swet = 2.003*S.Sexp;
else
    S.Swet = (1.977 + 0.52*S.tc)*S.Sexp;
end
S.Q = s.Q; S.lam = s.lam; S.k = s.k; S.kappaA = s.kappaA;
end

function D = nacelle_diameter(n, xi)
% Outer mould line: inlet lip -> max diameter at 1/3 length -> back to Dinlet.
D = n.Dinlet + (n.Dmax - n.Dinlet)*27/4*xi.*(1 - xi).^2;
end

function E = area_elements(g)
% Volume elements for the area rule: thin-surface strips, bodies, nacelles,
% each with a lateral position (y, z) so oblique Mach-plane cuts can be taken.
nstrip = 20;
[E.sx, E.sc, E.sa, E.sy, E.sz] = deal(zeros(1, 0));
for i = 1:numel(g.surfaces)
    s = g.surfaces(i);
    for k = 1:numel(s.x) - 1
        dsk = hypot(s.y(k+1) - s.y(k), s.z(k+1) - s.z(k));
        e  = ((1:nstrip) - 0.5)/nstrip;
        c  = s.chord(k) + e*(s.chord(k+1) - s.chord(k));
        xl = s.x(k)     + e*(s.x(k+1) - s.x(k));
        t  = s.tc(k)    + e*(s.tc(k+1) - s.tc(k));
        y  = s.y(k)     + e*(s.y(k+1) - s.y(k));
        z  = s.z(k)     + e*(s.z(k+1) - s.z(k));
        a  = c.*t*dsk/nstrip;              % section area = a * thick(xi)
        if s.symmetric
            [xl, c, a, z, y] = deal([xl xl], [c c], [a a], [z z], [y -y]);
        end
        E.sx = [E.sx xl]; E.sc = [E.sc c]; E.sa = [E.sa a]; E.sy = [E.sy y]; E.sz = [E.sz z];
    end
end
E.body = struct('x', {}, 'area', {}, 'y', {}, 'z', {});
for j = 1:numel(g.bodies)
    E.body(j) = struct('x', g.bodies(j).x(:), 'area', g.bodies(j).area(:), 'y', 0, 'z', 0);
end
E.nac = struct('n', {}, 'y', {}, 'z', {});
for k = 1:numel(g.nacelles)
    n = g.nacelles(k);
    if mod(n.count, 2) == 0 && n.y ~= 0      % pairs mirrored about the plane of symmetry
        ys = repmat([n.y -n.y], 1, n.count/2);
    else
        ys = repmat(n.y, 1, n.count);
    end
    for y = ys
        E.nac(end+1) = struct('n', n, 'y', y, 'z', n.z);
    end
end
E.xmin = min([E.sx, arrayfun(@(b) b.x(1), E.body), arrayfun(@(q) q.n.x, E.nac)]);
E.xmax = max([E.sx + E.sc, arrayfun(@(b) b.x(end), E.body), ...
    arrayfun(@(q) q.n.x + q.n.length, E.nac)]);
E.rmax = max([hypot(E.sy, E.sz), arrayfun(@(q) hypot(q.y, q.z), E.nac), 0]);
end

function S = area_cut(E, X, B, th)
% Frontal projection of the configuration cut by the plane
% x = X + B*(y cos th + z sin th); B = 0 gives normal-plane cuts.
X = X(:);
xi = (X + B*(E.sy*cos(th) + E.sz*sin(th)) - E.sx)./E.sc;
S  = sum(biconvex(xi).*E.sa, 2);
for j = 1:numel(E.body)
    b  = E.body(j);
    xb = X + B*(b.y*cos(th) + b.z*sin(th));
    Sb = interp1(b.x, b.area, xb, 'linear', 0);
    Sb(xb > b.x(end)) = b.area(end);      % base area carried into the wake
    S = S + Sb;
end
for k = 1:numel(E.nac)
    q  = E.nac(k);
    xi = (X + B*(q.y*cos(th) + q.z*sin(th)) - q.n.x)/q.n.length;
    in = xi >= 0 & xi <= 1;
    S(in) = S(in) + pi/4*max(nacelle_diameter(q.n, xi(in)).^2 - q.n.Dinlet^2, 0);  % flow-through
end
end

function f = biconvex(xi)
% Parabolic-arc thickness shape (max 1).  Sharp leading edge keeps the
% linear-theory wave drag finite when a Mach cut lines up with the LE.
f = (xi >= 0 & xi <= 1).*4.*xi.*(1 - xi);
end

% =========================================================================
% 2. CD0 BUILD-UP  (Raymer, Aircraft Design, ch. 12)
% =========================================================================
function out = mod_cd0(g, fl, geo)
nM = numel(fl.M);
names = {};
kind  = [];
src   = {};
for i = 1:numel(geo.surf)
    if geo.surf(i).Swet > 0
        names{end+1} = geo.surf(i).name; kind(end+1) = 1; src{end+1} = geo.surf(i); %#ok<AGROW>
    end
end
for j = 1:numel(geo.body)
    names{end+1} = geo.body(j).name; kind(end+1) = 2; src{end+1} = geo.body(j); %#ok<AGROW>
end
for k = 1:numel(geo.nac)
    names{end+1} = geo.nac(k).name; kind(end+1) = 3; src{end+1} = geo.nac(k); %#ok<AGROW>
end
nc = numel(names);

[comp, Re, Cf, FF] = deal(zeros(nc, nM));
[base, ups, lp] = deal(zeros(1, nM));
Dq_misc = sum_Dq(g.misc) + sum_Dq(g.inlets);

for m = 1:nM
    M = fl.M(m);
    [~, a, rho, mu] = isa_atm(fl.alt(m));
    V = M*a;
    wsup = clamp01((M - fl.opts.Mvlm_max)/(fl.opts.Msup - fl.opts.Mvlm_max));
    for q = 1:nc
        c = src{q};
        switch kind(q)
            case 1
                l = c.lref; Swet = c.Swet;
                ff = (1 + 0.6/c.xm*c.tc + 100*c.tc^4) ...
                    * (1.34*max(M, 0.2)^0.18*cos(c.Lamm)^0.28);
            case 2
                l = c.L; Swet = c.Swet;
                ff = 1 + 60/c.f^3 + c.f/400;
            case 3
                l = c.L; Swet = c.Swet*c.count;
                ff = 1 + 0.35/c.f;
        end
        ff = (1 - wsup)*ff + wsup*1.0;        % FF -> 1 supersonic
        Re(q, m) = rho*V*l/mu;
        Cf(q, m) = skin_friction(Re(q, m), M, l, c.k, c.lam);
        FF(q, m) = ff;
        comp(q, m) = Cf(q, m)*ff*c.Q*Swet/geo.Sref;
    end
    for j = 1:numel(geo.body)
        b = geo.body(j);
        if M < 1
            base(m) = base(m) + (0.139 + 0.419*(M - 0.161)^2)*b.base/geo.Sref;
        else
            base(m) = base(m) + (0.064 + 0.042*(M - 3.84)^2)*b.base/geo.Sref;
        end
        ups(m) = ups(m) + 3.83*b.upsweep^2.5*b.Amax/geo.Sref;
    end
    lp(m) = g.CD0_LP*sum(comp(:, m));
end

out.names   = [names, {'base', 'upsweep', 'leak+protub', 'misc/inlets'}];
out.comp    = [comp; base; ups; lp; repmat(Dq_misc/geo.Sref, 1, nM)];
out.total   = sum(out.comp, 1);
out.Re = Re; out.Cf = Cf; out.FF = FF;
end

function Cf = skin_friction(Re, M, l, k, lam)
if M < 0.9
    Rc = 38.21*(l/k)^1.053;
else
    Rc = 44.62*(l/k)^1.053*M^1.16;
end
Rt  = min(Re, Rc);
Cft = 0.455/(log10(Rt)^2.58*(1 + 0.144*M^2)^0.65);
Cfl = 1.328/sqrt(Re);
Cf  = lam*Cfl + (1 - lam)*Cft;
end

% =========================================================================
% 3. LIFT MODEL  (horseshoe VLM, Prandtl-Glauert/Goethert compressibility)
% =========================================================================
function lift = mod_lift(g, fl, geo)
mesh = build_mesh(g, geo, fl.opts);
nM = numel(fl.M);
M1 = fl.opts.Mvlm_max; M2 = fl.opts.Msup;
dy = mesh.B(:, 2) - mesh.A(:, 2);
xm = (mesh.A(:, 1) + mesh.B(:, 1))/2;

lift.haveTrim = isfield(g.mass, 'xcg') && ~isempty(g.mass.xcg) && any(mesh.tau);
if lift.haveTrim
    lift.xcg = g.mass.xcg;
else
    lift.xcg = geo.xref;
end
lift.cL = 2*dy'/geo.Sref;
lift.cM = -2*(dy.*(xm - lift.xcg))'/(geo.Sref*geo.cref);

RHS = [-mesh.N(:, 3), -mesh.theta, -mesh.tau];
Lfar = 1e3*max(geo.bref, geo.xA(end) - geo.xA(1));
[Mu, ~, iu] = unique(min(fl.M(:), M1));
Gu = zeros(size(RHS, 1), 3, numel(Mu));
for u = 1:numel(Mu)
    beta = sqrt(1 - Mu(u)^2);
    sx = [1/beta 1 1];
    AIC = influence(mesh.C.*sx, mesh.A.*sx, mesh.B.*sx, mesh.N, Lfar);
    % Goethert: Gamma on the x-stretched planform already gives the
    % compressible lift when summed over the physical span (CLa ~ 1/beta in 2D)
    Gu(:, :, u) = AIC \ RHS;
end
lift.G = Gu(:, :, iu);          % [alpha, zero-alpha, trim deflection] per rad
lift.mesh = mesh;

nS = numel(g.surfaces);
[lift.CLa_vlm, lift.CL0, lift.CLd, lift.Cma, lift.Cm0, lift.Cmd, ...
    lift.CLa_sup, lift.CLa, lift.w] = deal(zeros(1, nM));
lift.share = zeros(nS, nM);
w = geo.surf(geo.im);
F = 1.07*(1 + geo.dFus/geo.bref)^2;
for j = 1:nM
    G = lift.G(:, :, j);
    L = lift.cL*G; C = lift.cM*G;
    lift.CLa_vlm(j) = L(1); lift.CL0(j) = L(2); lift.CLd(j) = L(3);
    lift.Cma(j) = C(1); lift.Cm0(j) = C(2); lift.Cmd(j) = C(3);
    for i = 1:nS
        idx = mesh.sid == i;
        lift.share(i, j) = lift.cL(idx)*G(idx, 1)/L(1);
    end
    Ms = max(fl.M(j), M2);
    lift.CLa_sup(j) = 4/sqrt(Ms^2 - 1)*min(w.Sexp/geo.Sref*F, 0.98);
    lift.w(j) = clamp01((fl.M(j) - M1)/(M2 - M1));
    lift.CLa(j) = (1 - lift.w(j))*L(1) + lift.w(j)*lift.CLa_sup(j);
end
end

function mesh = build_mesh(g, geo, opts)
bmain = geo.surf(geo.im).semispan;
A = zeros(0, 3); B = A; C = A;
th = zeros(0, 1); sid = th; tau = th;
for i = 1:numel(g.surfaces)
    s = g.surfaces(i);
    use = s.vlm;
    if isempty(use), use = ~geo.surf(i).vertical; end
    if ~use, continue; end
    P = [s.x(:) s.y(:) s.z(:)];
    c = s.chord(:);
    [Ai, Bi, Ci] = deal(zeros(0, 3)); thi = zeros(0, 1);
    for k = 1:size(P, 1) - 1
        dsk = norm(P(k+1, 2:3) - P(k, 2:3));
        ns  = max(2, round(opts.nspan*dsk/bmain));
        eta = linspace(0, 1, ns + 1)';
        em  = (eta(1:end-1) + eta(2:end))/2;
        LE  = P(k, :) + eta.*(P(k+1, :) - P(k, :));
        LEm = P(k, :) + em.*(P(k+1, :) - P(k, :));
        ce  = c(k) + eta*(c(k+1) - c(k));
        cm  = c(k) + em*(c(k+1) - c(k));
        tw  = lerp(s.twist, k, em);
        mc  = lerp(s.camber, k, em);
        pc  = lerp(s.camber_pos, k, em);
        for q = 1:opts.nchord
            xb = (q - 0.75)/opts.nchord;          % bound vortex at panel 1/4
            xc = (q - 0.25)/opts.nchord;          % control point at panel 3/4
            a = LE(1:end-1, :); a(:, 1) = a(:, 1) + xb*ce(1:end-1);
            b = LE(2:end, :);   b(:, 1) = b(:, 1) + xb*ce(2:end);
            p = LEm;            p(:, 1) = p(:, 1) + xc*cm;
            Ai = [Ai; a]; Bi = [Bi; b]; Ci = [Ci; p]; %#ok<AGROW>
            thi = [thi; tw*pi/180 - camber_slope(mc, pc, xc)]; %#ok<AGROW>
        end
    end
    if s.symmetric                 % mirror; swap A/B so bound runs -y -> +y
        mir = [1 -1 1];
        [Ai, Bi, Ci, thi] = deal([Ai; Bi.*mir], [Bi; Ai.*mir], [Ci; Ci.*mir], [thi; thi]);
    end
    A = [A; Ai]; B = [B; Bi]; C = [C; Ci]; th = [th; thi]; %#ok<AGROW>
    sid = [sid; i*ones(size(thi))]; %#ok<AGROW>
    tau = [tau; s.trim*s.tau*ones(size(thi))]; %#ok<AGROW>
end
N = [zeros(size(A, 1), 1), -(B(:, 3) - A(:, 3)), B(:, 2) - A(:, 2)];
N = N./vecnorm(N, 2, 2);
mesh = struct('A', A, 'B', B, 'C', C, 'N', N, 'theta', th, 'sid', sid, 'tau', tau);
end

function v = lerp(f, k, e)
v = f(k) + e*(f(k+1) - f(k));
end

function d = camber_slope(m, p, xi)
% dz/dx of the NACA 4-digit mean line at chord fraction xi.
d = zeros(size(m));
p = min(max(p, 0.05), 0.95);
f = xi < p;
d(f)  = 2*m(f)./p(f).^2.*(p(f) - xi);
d(~f) = 2*m(~f)./(1 - p(~f)).^2.*(p(~f) - xi);
end

function AIC = influence(P, A, B, N, Lfar)
% Normal velocity at points P induced by unit-strength horseshoes A->B.
FA = A; FA(:, 1) = FA(:, 1) + Lfar;
FB = B; FB(:, 1) = FB(:, 1) + Lfar;
[u1, v1, w1] = seg_vel(P, FA, A);
[u2, v2, w2] = seg_vel(P, A, B);
[u3, v3, w3] = seg_vel(P, B, FB);
AIC = (u1 + u2 + u3).*N(:, 1) + (v1 + v2 + v3).*N(:, 2) + (w1 + w2 + w3).*N(:, 3);
end

function [u, v, w] = seg_vel(P, P1, P2)
% Biot-Savart for straight segments P1->P2 (columns) at points P (rows).
r1x = P(:, 1) - P1(:, 1)'; r1y = P(:, 2) - P1(:, 2)'; r1z = P(:, 3) - P1(:, 3)';
r2x = P(:, 1) - P2(:, 1)'; r2y = P(:, 2) - P2(:, 2)'; r2z = P(:, 3) - P2(:, 3)';
r0 = P2 - P1;
cx = r1y.*r2z - r1z.*r2y;
cy = r1z.*r2x - r1x.*r2z;
cz = r1x.*r2y - r1y.*r2x;
c2 = cx.^2 + cy.^2 + cz.^2;
r1 = sqrt(r1x.^2 + r1y.^2 + r1z.^2);
r2 = sqrt(r2x.^2 + r2y.^2 + r2z.^2);
dt = r0(:, 1)'.*(r1x./r1 - r2x./r2) + r0(:, 2)'.*(r1y./r1 - r2y./r2) ...
   + r0(:, 3)'.*(r1z./r1 - r2z./r2);
K = dt./(4*pi*c2);
K(c2 < 1e-12*sum(r0.^2, 2)') = 0;       % on-filament cutoff (d < 1 um)
u = K.*cx; v = K.*cy; w = K.*cz;
end

% =========================================================================
% 4. INDUCED DRAG  (Trefftz plane, trimmed; Kroo viscous term; Raymer sup.)
% =========================================================================
function ind = mod_induced(g, fl, geo, cd0, lift)
Q  = trefftz_matrix(lift.mesh, geo.Sref);
sf = max(1 - 2*(geo.dFus/geo.bref)^2, 0.5);     % fuselage span-efficiency
nM = numel(fl.M);
[ind.cu, ind.ct] = deal(zeros(nM, 3));          % CDi = c1 + c2*CL + c3*CL^2
[ind.alpha, ind.delta] = deal(zeros(nM, 2));    % rad = p1 + p2*CL
for j = 1:nM
    G = lift.G(:, :, j);
    L = lift.cL*G;
    au = [-L(2)/L(1), 1/L(1)];
    ind.cu(j, :) = quad_coeffs(G(:, 2) + au(1)*G(:, 1), au(2)*G(:, 1), Q)/sf;
    if lift.haveTrim
        C = lift.cM*G;
        J = [L(1) L(3); C(1) C(3)];
        p0 = J \ [-L(2); -C(2)];
        p1 = J \ [1; 0];
        g0 = G(:, 2) + p0(1)*G(:, 1) + p0(2)*G(:, 3);
        g1 = p1(1)*G(:, 1) + p1(2)*G(:, 3);
        ind.ct(j, :)    = quad_coeffs(g0, g1, Q)/sf;
        ind.alpha(j, :) = [p0(1) p1(1)];
        ind.delta(j, :) = [p0(2) p1(2)];
    else
        ind.ct(j, :)    = ind.cu(j, :);
        ind.alpha(j, :) = au;
    end
end
ind.Kv = g.Kvisc*cd0.total;
if isempty(g.CL_minD)
    ind.CLminV = lift.CL0;
else
    ind.CLminV = g.CL_minD*ones(1, nM);
end
ind.e_inv  = 1./(pi*geo.AR*ind.cu(:, 3)');
ind.e_osw  = 1./(pi*geo.AR*(ind.ct(:, 3)' + ind.Kv));
ind.CLminDi = -ind.cu(:, 2)'./(2*ind.cu(:, 3)');

LamLE = geo.surf(geo.im).LamLE;
Ms  = max(fl.M, fl.opts.Msup);
den = 4*geo.AR*sqrt(Ms.^2 - 1) - 2;
ind.Ksup = geo.AR*(Ms.^2 - 1)*cos(LamLE)./max(den, 1e-3);
bad = den <= 0.5;
ind.Ksup(bad) = 1./lift.CLa_sup(bad);           % no-suction limit
ind.w = lift.w;
ind.CLa_sup = lift.CLa_sup;
end

function c = quad_coeffs(g0, g1, Q)
c = [g0'*Q*g0, 2*g0'*Q*g1, g1'*Q*g1];
end

function Q = trefftz_matrix(mesh, Sref)
% CDi = Gamma' * Q * Gamma for physical (V=1) horseshoe strengths.
A = mesh.A; B = mesh.B;
Py = (A(:, 2) + B(:, 2))/2;  Pz = (A(:, 3) + B(:, 3))/2;
ny = mesh.N(:, 2);           nz = mesh.N(:, 3);
ds = hypot(B(:, 2) - A(:, 2), B(:, 3) - A(:, 3));
W = vortex2d(Py, Pz, ny, nz, B, 1) + vortex2d(Py, Pz, ny, nz, A, -1);
Q = -(ds.*W)/Sref;
Q = (Q + Q')/2;
end

function W = vortex2d(Py, Pz, ny, nz, F, sgn)
ry = Py - F(:, 2)'; rz = Pz - F(:, 3)';
r2 = ry.^2 + rz.^2;
W = sgn*(-rz.*ny + ry.*nz)./(2*pi*r2);
W(r2 < 1e-12) = 0;
end

function I = ind_eval(ind, j, CL)
w  = ind.w(j);
cu = ind.cu(j, :); ct = ind.ct(j, :);
sub_u = cu(1) + cu(2)*CL + cu(3)*CL.^2;
sub_t = ct(1) + ct(2)*CL + ct(3)*CL.^2;
I.inv   = (1 - w)*sub_u + w*ind.Ksup(j)*CL.^2;
I.trim  = (1 - w)*(sub_t - sub_u);
I.visc  = (1 - w)*ind.Kv(j)*(CL - ind.CLminV(j)).^2;
I.alpha = (1 - w)*(ind.alpha(j, 1) + ind.alpha(j, 2)*CL) + w*CL/ind.CLa_sup(j);
I.delta = (1 - w)*(ind.delta(j, 1) + ind.delta(j, 2)*CL);
end

% =========================================================================
% 5. WAVE DRAG  (Korn + Lock below Mdd, Mach-plane area rule from M 1.05)
% =========================================================================
function wave = mod_wave(g, fl, geo, lift)
wave.M      = fl.M;
wave.im     = geo.im;
wave.Sref   = geo.Sref;
wave.kappa  = [geo.surf.kappaA];
wave.tc     = [geo.surf.tc];
wave.Lam    = [geo.surf.Lamc4];
wave.S      = [geo.surf.Sarc];
wave.share  = lift.share;
wave.share([geo.surf.vertical], :) = 0;

% Linear theory is singular near M = 1, so (Raymer) the M = 1.2 value is
% used from M 1.05 to 1.2.
dq = @(M) g.Ewd*mach_cut_Dq(geo.elem, max(M, 1.2), fl.opts.ngrid);
wave.CD105 = dq(1.2)/geo.Sref;
wave.CDsup = nan(size(fl.M));
for j = find(fl.M >= 1.05)
    wave.CDsup(j) = dq(fl.M(j))/geo.Sref;
end
end

function Dq = mach_cut_Dq(E, M, ngrid)
% Supersonic area rule (Harris): average over roll angle of the slender-body
% drag of the Mach-plane cut area distributions.
B   = sqrt(max(M^2 - 1, 0));
ths = (0:23)*2*pi/24;
X   = linspace(E.xmin - B*E.rmax, E.xmax + B*E.rmax, 2*ngrid)';
Dq  = 0;
for th = ths
    S  = area_cut(E, X, B, th);
    nz = find(S > 0);
    Xs = linspace(X(max(nz(1) - 1, 1)), X(min(nz(end) + 1, end)), ngrid)';
    Dq = Dq + area_rule_Dq(Xs, area_cut(E, Xs, B, th))/numel(ths);
end
end

function Dq = area_rule_Dq(x, A)
% Slender-body (von Karman) wave drag: S'(theta) = sum An sin(n theta),
% x = L/2 (1 - cos theta),  D/q = pi/4 sum n An^2.  Using dx = L/2 sin(th) dth,
% An = 4/(pi L) int dS/dth * sin(n th)/sin(th) dth, which stays bounded at the ends.
L  = x(end) - x(1);
th = linspace(0, pi, 801);
xs = x(1) + L/2*(1 - cos(th));
S  = interp1(x, A, xs, 'linear', 0);
dS = gradient(S, th);
n  = (1:30)';
U  = sin(n*th)./sin(th);                  % Chebyshev U_{n-1}(cos th)
U(:, 1)   = n;
U(:, end) = n.*(-1).^(n - 1);
An = 4/(pi*L)*trapz(th, dS.*U, 2);
Dq = pi/4*sum(n.*An.^2);
end

function [cd, Mdd, dcd] = korn_lock(wave, j, CL, M)
% Sum of Lock drag over surfaces at Mach M; also main-wing Mdd and dCD/dM.
cd = zeros(size(CL)); dcd = cd; Mdd = cd;
for i = 1:numel(wave.S)
    cL = abs(CL*wave.share(i, j)*wave.Sref/wave.S(i));
    cl = cos(wave.Lam(i));
    Md = wave.kappa(i)/cl - wave.tc(i)/cl^2 - cL/(10*cl^3);
    Mc = Md - (0.1/80)^(1/3);
    dM = max(M - Mc, 0);
    cd  = cd  + 20*dM.^4*wave.S(i)/wave.Sref;
    dcd = dcd + 80*dM.^3*wave.S(i)/wave.Sref;
    if i == wave.im, Mdd = Md; end
end
end

function cdw = wave_eval(wave, j, CL)
M = wave.M(j);
if M >= 1.05
    cdw = wave.CDsup(j)*ones(size(CL));
    return
end
[cdw, Mdd] = korn_lock(wave, j, CL, M);
for k = find(M > Mdd & Mdd < 1.05)
    % cubic fairing from Mdd (Lock value + slope) to the M=1.05 area-rule value
    M0 = Mdd(k); h = 1.05 - M0; t = (M - M0)/h;
    [y0, ~, m0] = korn_lock(wave, j, CL(k), M0);
    y1 = wave.CD105;
    cdw(k) = (2*t^3 - 3*t^2 + 1)*y0 + (t^3 - 2*t^2 + t)*h*m0 + (-2*t^3 + 3*t^2)*y1;
end
end

% =========================================================================
% 6. CONFIGURATION DELTAS
% =========================================================================
function cfg = mod_config(g, fl, geo)
c = fl.config;
cfg.gear   = c.gear*sum_Dq(g.gear)/geo.Sref;
cfg.stores = c.stores*sum_Dq(g.stores)/geo.Sref;
cfg.extra  = c.extraDq/geo.Sref;
[cfg.flap, cfg.flapInd, cfg.dCLflap] = deal(0);
f = g.flaps;
if ~isempty(f) && c.flap_deg > 0
    d = c.flap_deg;
    if strcmpi(f.type, 'plain')
        F = 0.0144; eta = min(max(1 - (d - 10)/40, 0.35), 1);
    else
        F = 0.0074; eta = min(max(1 - (d - 15)/60, 0.5), 1);
    end
    cfg.flap = F*f.cf_c*(f.Sflapped/geo.Sref)*max(d - 10, 0);
    thf = acos(2*f.cf_c - 1);
    tau = 1 - (thf - sin(thf))/pi;                 % thin-airfoil flap effectiveness
    % eta: empirical loss of effectiveness at large deflection (separation)
    cfg.dCLflap = 0.9*2*pi*tau*eta*d*pi/180*(f.Sflapped/geo.Sref)*cos(f.sweep_hinge*pi/180);
    if f.full_span, kf = 0.14; else, kf = 0.28; end
    cfg.flapInd = kf^2*cfg.dCLflap^2*cos(geo.surf(geo.im).Lamc4);
end
cfg.CD = cfg.gear + cfg.stores + cfg.extra + cfg.flap + cfg.flapInd;
end

% =========================================================================
% 7. POLAR ASSEMBLY
% =========================================================================
function P = mod_polar(fl, res, CL)
CL = CL(:)';
nM = numel(fl.M);
Z  = zeros(nM, numel(CL));
P.CL = CL; P.M = fl.M(:);
[P.cd0, P.induced, P.trim, P.visc, P.wave, P.config, P.alpha, P.delta] = deal(Z);
for j = 1:nM
    I = ind_eval(res.ind, j, CL);
    P.cd0(j, :)     = res.cd0.total(j);
    P.induced(j, :) = I.inv;
    P.trim(j, :)    = I.trim;
    P.visc(j, :)    = I.visc;
    P.wave(j, :)    = wave_eval(res.wave, j, CL);
    P.config(j, :)  = res.cfg.CD;
    P.alpha(j, :)   = I.alpha*180/pi;
    P.delta(j, :)   = I.delta*180/pi;
end
P.CD = P.cd0 + P.induced + P.trim + P.visc + P.wave + P.config;
u = fl.unc;
band = sqrt((u.cd0*P.cd0).^2 + (u.ind*(P.induced + P.trim + P.visc)).^2 ...
    + (u.wave*P.wave).^2 + (u.cfg*P.config).^2);
P.CD_lo = P.CD - band;
P.CD_hi = P.CD + band;
P.LD = CL./P.CD;
end

% =========================================================================
% 8. POST-PROCESSING
% =========================================================================
function post = mod_post(g, fl, res)
CLd = linspace(0, max(1.2, max(fl.CL)), 481);
Pd  = mod_polar(fl, res, CLd);
[post.LDmax, k] = max(Pd.LD, [], 2);
post.CL_LDmax = CLd(k)';
[post.CDmin, k] = min(Pd.CD, [], 2);
post.CL_CDmin = CLd(k)';

[~, is] = sort(res.cd0.comp(:, 1), 'descend');
post.cd0_breakdown = [res.cd0.names(is)', num2cell(res.cd0.comp(is, 1))];

post.dragRise = [];
Mlo = max(0.3, min(fl.M)); Mhi = min(max(fl.M), 1.0);
if Mhi - Mlo < 0.05, return; end
fl2 = fl;
fl2.M  = linspace(Mlo, Mhi, 61);
[Mu, iu] = unique(fl.M);
if numel(Mu) > 1
    fl2.alt = interp1(Mu, fl.alt(iu), fl2.M, 'nearest', 'extrap');
else
    fl2.alt = fl.alt(1)*ones(size(fl2.M));
end
fl2.CL = fl.CLcruise;
r2 = run_pipeline(g, fl2);
cd  = r2.polar.CD(:)';
dcd = gradient(cd, fl2.M);
i = find(dcd >= 0.1, 1);
Mdd = NaN;
if ~isempty(i) && i > 1
    Mdd = interp1(dcd(i-1:i), fl2.M(i-1:i), 0.1);
end
P = r2.polar;
post.dragRise = struct('CL', fl.CLcruise, 'M', fl2.M, 'CD', cd, 'dCDdM', dcd, 'Mdd', Mdd, ...
    'comp', [P.cd0, P.induced + P.trim + P.visc, P.wave, P.config]);
end

% =========================================================================
% OUTPUT
% =========================================================================
function print_summary(fl, res)
fprintf('\nSref %.2f m^2   cref %.3f m   bref %.2f m   AR %.2f   xcg %.2f m\n', ...
    res.geo.Sref, res.geo.cref, res.geo.bref, res.geo.AR, res.lift.xcg);
fprintf('\n   M     alt[m]    CD0     CLa/rad  e_inv  e_osw  CL0     L/Dmax  CL*    dtrim*[deg]\n');
for j = 1:numel(fl.M)
    [~, k] = min(abs(res.polar.CL - res.post.CL_LDmax(j)));
    fprintf('  %.3f  %6.0f  %.5f  %6.3f  %.3f  %.3f  %6.3f  %6.2f  %.3f  %6.2f\n', ...
        fl.M(j), fl.alt(j), res.cd0.total(j), res.lift.CLa(j), res.ind.e_inv(j), ...
        res.ind.e_osw(j), res.lift.CL0(j), res.post.LDmax(j), res.post.CL_LDmax(j), ...
        res.polar.delta(j, k));
end
fprintf('\nCD0 breakdown at M = %.2f (counts):\n', fl.M(1));
b = res.post.cd0_breakdown;
for q = 1:size(b, 1)
    fprintf('  %-14s %7.1f\n', b{q, 1}, 1e4*b{q, 2});
end
if ~isempty(res.post.dragRise)
    fprintf('\nDrag-rise Mach (dCD/dM = 0.1) at CL = %.2f: %.3f\n', ...
        res.post.dragRise.CL, res.post.dragRise.Mdd);
end
fprintf('Configuration delta CD: %.5f\n\n', res.cfg.CD);
end

function plot_results(fl, res)
P = res.polar; nM = numel(P.M); cols = parula(nM + 1);
figure('Name', 'aero_drag', 'Color', 'w');

subplot(2, 2, 1); hold on; grid on; box on;
for j = 1:nM
    fill([P.CD_lo(j, :), fliplr(P.CD_hi(j, :))], [P.CL, fliplr(P.CL)], cols(j, :), ...
        'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility', 'off');
    plot(P.CD(j, :), P.CL, '-', 'Color', cols(j, :), 'LineWidth', 1.2, ...
        'DisplayName', sprintf('M %.2f', P.M(j)));
end
xlabel('C_D'); ylabel('C_L'); title('Drag polars (shaded: uncertainty band)');
legend('Location', 'southeast', 'FontSize', 7);

subplot(2, 2, 2); hold on; grid on; box on;
for j = 1:nM
    plot(P.CL, P.LD(j, :), '-', 'Color', cols(j, :), 'LineWidth', 1.2);
end
plot(res.post.CL_LDmax, res.post.LDmax, 'k.', 'MarkerSize', 12);
xlabel('C_L'); ylabel('L/D'); title('Lift-to-drag'); ylim([0, 1.15*max(res.post.LDmax)]);

subplot(2, 2, 3); grid on; box on;
dr = res.post.dragRise;
if ~isempty(dr)
    area(dr.M, dr.comp); hold on;
    if ~isnan(dr.Mdd)
        plot([dr.Mdd dr.Mdd], ylim, 'k--');
    end
    legend({'CD0', 'induced+trim+visc', 'wave', 'config'}, 'Location', 'northwest', 'FontSize', 7);
    title(sprintf('Drag vs Mach at C_L = %.2f (M_{DD} = %.3f)', dr.CL, dr.Mdd));
    xlabel('M'); ylabel('C_D');
end

subplot(2, 2, 4); grid on; box on;
b = res.post.cd0_breakdown;
barh(1e4*cell2mat(b(end:-1:1, 2)));
set(gca, 'YTick', 1:size(b, 1), 'YTickLabel', b(end:-1:1, 1), 'FontSize', 8);
xlabel('counts'); title(sprintf('C_{D0} build-up, M = %.2f, %.0f m', fl.M(1), fl.alt(1)));
end

% =========================================================================
% DEFAULTS, ATMOSPHERE, HELPERS
% =========================================================================
function g = fill_geom_defaults(g)
for f = {'bodies', 'nacelles', 'stores', 'gear', 'inlets', 'misc', 'flaps'}
    if ~isfield(g, f{1}), g.(f{1}) = struct([]); end
end
if ~isfield(g, 'mass') || isempty(g.mass), g.mass = struct(); end
g = sdef(g, 'CD0_LP', 0.03);
g = sdef(g, 'Kvisc', 0.38);
g = sdef(g, 'CL_minD', []);
g = sdef(g, 'Ewd', 1.0);

s = g.surfaces;
for i = 1:numel(s)
    if ~isfield(s, 'name') || isempty(s(i).name), s(i).name = sprintf('surface%d', i); end
end
defs = {'z', 0; 'twist', 0; 'tc', 0.12; 'xc_tmax', 0.3; 'camber', 0; 'camber_pos', 0.4; ...
    'symmetric', true; 'expStart', 0; 'Q', 1; 'lam', 0.1; 'k', 0.634e-5; ...
    'kappaA', 0.87; 'main', false; 'trim', false; 'tau', 1; 'vlm', []};
for q = 1:size(defs, 1)
    s = sdef(s, defs{q, :});
end
for i = 1:numel(s)
    n = numel(s(i).x);
    for f = {'z', 'twist', 'tc', 'xc_tmax', 'camber', 'camber_pos'}
        if isscalar(s(i).(f{1})), s(i).(f{1}) = repmat(s(i).(f{1}), n, 1); end
    end
end
g.surfaces = s;

b = g.bodies;
for j = 1:numel(b)
    if ~isfield(b, 'name') || isempty(b(j).name), b(j).name = sprintf('body%d', j); end
    if ~isfield(b, 'base') || isempty(b(j).base), b(j).base = b(j).area(end); end
end
b = sdef(sdef(sdef(sdef(b, 'upsweep', 0), 'Q', 1), 'lam', 0), 'k', 0.634e-5);
g.bodies = b;

n = g.nacelles;
for k = 1:numel(n)
    if ~isfield(n, 'name') || isempty(n(k).name), n(k).name = sprintf('nacelle%d', k); end
    if ~isfield(n, 'Dinlet') || isempty(n(k).Dinlet), n(k).Dinlet = 0.8*n(k).Dmax; end
end
n = sdef(sdef(sdef(sdef(n, 'count', 1), 'Q', 1.3), 'lam', 0.1), 'k', 0.634e-5);
n = sdef(sdef(n, 'y', 0), 'z', 0);
g.nacelles = n;

for f = {'stores', 'gear', 'inlets', 'misc'}
    g.(f{1}) = sdef(sdef(g.(f{1}), 'count', 1), 'Q', 1);
end
if ~isempty(g.flaps)
    g.flaps = sdef(sdef(sdef(g.flaps, 'type', 'slotted'), 'sweep_hinge', 0), 'full_span', false);
end
end

function fl = fill_flight_defaults(fl)
fl.M = fl.M(:)';
fl = sdef(fl, 'alt', 0);
if isscalar(fl.alt), fl.alt = fl.alt*ones(size(fl.M)); end
fl.alt = fl.alt(:)';
fl = sdef(fl, 'CL', 0:0.05:1);
fl.CL = fl.CL(:)';
fl = sdef(fl, 'CLcruise', 0.5);
fl = sdef(fl, 'plot', false);
if ~isfield(fl, 'config'), fl.config = struct(); end
fl.config = sdef(sdef(sdef(sdef(fl.config, 'gear', false), 'stores', false), ...
    'flap_deg', 0), 'extraDq', 0);
if ~isfield(fl, 'unc'), fl.unc = struct(); end
fl.unc = sdef(sdef(sdef(sdef(fl.unc, 'cd0', 0.05), 'ind', 0.10), 'wave', 0.30), 'cfg', 0.25);
if ~isfield(fl, 'opts'), fl.opts = struct(); end
fl.opts = sdef(sdef(sdef(sdef(sdef(fl.opts, 'nspan', 24), 'nchord', 6), ...
    'Mvlm_max', 0.95), 'Msup', 1.2), 'ngrid', 301);
end

function s = sdef(s, name, val)
for k = 1:numel(s)
    if ~isfield(s, name) || isempty(s(k).(name))
        s(k).(name) = val;
    end
end
end

function v = getdef(s, name, val)
if isfield(s, name) && ~isempty(s.(name)), v = s.(name); else, v = val; end
end

function Dq = sum_Dq(items)
Dq = 0;
for k = 1:numel(items)
    Dq = Dq + items(k).Dq*items(k).count*items(k).Q;
end
end

function x = clamp01(x)
x = min(max(x, 0), 1);
end

function [T, a, rho, mu] = isa_atm(h)
% International Standard Atmosphere to 32 km.
R = 287.05287; g0 = 9.80665;
if h <= 11000
    T = 288.15 - 0.0065*h;
    p = 101325*(T/288.15)^(g0/(R*0.0065));
elseif h <= 20000
    T = 216.65;
    p = 22632.06*exp(-g0/(R*T)*(h - 11000));
else
    T = 216.65 + 0.001*(h - 20000);
    p = 5474.889*(T/216.65)^(-g0/(R*0.001));
end
rho = p/(R*T);
a   = sqrt(1.4*R*T);
mu  = 1.458e-6*T^1.5/(T + 110.4);
end

% =========================================================================
% DEMO: single-aisle transport (A320-class, approximate public data)
% =========================================================================
function [g, fl] = demo_case()
t27 = tand(27);
yw = [0 2.0 6.3 17.05]';
g.surfaces(1) = struct('name', 'wing', 'x', 12 + t27*yw, 'y', yw, ...
    'z', -1.0 + yw*tand(5), 'chord', [6.9 6.1 3.75 1.5]', 'twist', [2 2 0 -3]', ...
    'tc', [0.15 0.15 0.12 0.105]', 'xc_tmax', 0.37, 'camber', 0.02, 'camber_pos', 0.6, ...
    'symmetric', true, 'expStart', 2.0, 'Q', 1.0, 'lam', 0.1, 'kappaA', 0.95, ...
    'main', true, 'trim', false);
yh = [0 6.2]';
g.surfaces(2) = struct('name', 'htail', 'x', 32 + tand(32)*yh, 'y', yh, ...
    'z', [1.0 1.0]', 'chord', [3.6 1.3]', 'twist', 0, 'tc', 0.11, 'xc_tmax', 0.3, ...
    'camber', 0, 'camber_pos', 0.4, 'symmetric', true, 'expStart', 1.0, 'Q', 1.05, ...
    'lam', 0.1, 'kappaA', 0.87, 'main', false, 'trim', true);
zv = [2.0 8.0]';
g.surfaces(3) = struct('name', 'vtail', 'x', 30.5 + tand(35)*(zv - 2), 'y', [0 0]', ...
    'z', zv, 'chord', [5.5 1.8]', 'twist', 0, 'tc', 0.10, 'xc_tmax', 0.3, ...
    'camber', 0, 'camber_pos', 0.4, 'symmetric', false, 'expStart', 0, 'Q', 1.05, ...
    'lam', 0.1, 'kappaA', 0.87, 'main', false, 'trim', false);

xf = linspace(0, 37.6, 81)'; R = 1.98;
r = R*ones(size(xf));
nose = xf < 6;  r(nose) = R*(1 - (1 - xf(nose)/6).^2).^0.75;
tail = xf > 24; r(tail) = R - (R - 0.15)*((xf(tail) - 24)/13.6).^1.5;
g.bodies = struct('name', 'fuselage', 'x', xf, 'area', pi*r.^2, ...
    'perimeter', 2*pi*r, 'upsweep', 6);

g.nacelles = struct('name', 'nacelles', 'x', 9.5, 'length', 4.4, 'Dmax', 2.2, ...
    'Dinlet', 1.75, 'count', 2, 'y', 5.75, 'z', -2.0, 'Q', 1.3);
g.gear  = struct('name', 'main+nose gear', 'Dq', 1.6);
g.misc  = struct('name', 'antennas/drains', 'Dq', 0.08);
g.flaps = struct('type', 'slotted', 'cf_c', 0.30, 'Sflapped', 55, ...
    'sweep_hinge', 12, 'full_span', false);
g.mass.xcg = 16.3;

fl.M   = [0.30 0.50 0.60 0.70 0.74 0.76 0.78 0.80 0.82 0.84];
fl.alt = 10668;
fl.CL  = 0:0.05:0.9;
fl.CLcruise = 0.5;
fl.config = struct('gear', false, 'stores', false, 'flap_deg', 0);
end
