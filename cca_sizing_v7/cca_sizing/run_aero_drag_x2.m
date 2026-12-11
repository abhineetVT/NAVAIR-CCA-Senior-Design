%RUN_AERO_DRAG_X2  Run the selected aircraft (cca_requirements_x2.json) through aero_drag.m
%   Put this file, aero_drag.m and the JSON in the same folder and run it.
%   aero_drag.m works in SI, so everything below is built in feet from the JSON
%   (same formulas the sizing code uses) and converted to metres at the end.
%
%   Updated for the current repo JSON (cca_sizing_v7/cca_sizing/aircraft json/cca_requirements_x2.json):
%   wing area now comes from the JSON (wing_area_fixed_ft2 = 320, honored by the sizing loop) and
%   nacelle length is computed from the JSON the same way CcaGeom does.
%
%   NOT in the JSON (so they are assumptions you can change below):
%     wing position, CG, flap geometry, gear drag.
clear; clc;

%% ---- inputs you may change -------------------------------------------------
json_file        = 'cca_requirements_x2.json';
if ~isfile(json_file), json_file = fullfile('aircraft json', 'cca_requirements_x2.json'); end
S_ref_ft2        = [];       % wing area [ft^2]; [] = use geometry.wing_area_fixed_ft2 from the JSON (320)
x_wing_c4_frac   = 0.50;     % wing MAC quarter-chord location, fraction of fuselage length
x_nac_frac       = 0.40;     % nacelle start, fraction of fuselage length
l_nac_ft         = [];       % nacelle length [ft]; [] = computed from the JSON as in CcaGeom:
                             %   length_over_engine_length * engine_len_k * T_SL_each^0.4
y_fin_root_ft    = [];       % fin root offset from centreline [ft]; [] = 0.35*fuselage width
xcg_ft           = [];       % CG station [ft] (enables tail trim in aero_drag); [] = untrimmed
nose_base_frac   = 0;        % base area as a fraction of the aft fuselage area (0 = exhaust nozzle, no base drag)
mission_name     = 'carrier_strike';   % flight conditions = the Mach/altitude of each mission segment

% Wetted areas from the sizing code (run_demo printout) for comparison [ft^2].
% NaN = not entered. Paste the current run_demo values here to get the comparison column.
ref_sizing = struct('wing',NaN,'fuselage',NaN,'nacelle',NaN,'htail',NaN,'vtail',NaN);

%% ---- build geometry from the JSON -----------------------------------------
ft  = 0.3048;                          % ft -> m
J   = jsondecode(fileread(json_file));
G   = J.geometry;
CL_cruise = 0.48;   % CL used for the drag-rise / drag-vs-Mach panel (cruise CL)

% --- flight conditions = every distinct (altitude, Mach) among the mission segments, in mission order.
%     The FIRST one is used for the CD0 build-up table and bar chart.
segs = J.missions.(mission_name).segments;
if isstruct(segs), segs = num2cell(segs); end
conds = zeros(0,2);
for i = 1:numel(segs)
    sg = segs{i};
    if isfield(sg,'mach') && isfield(sg,'alt_ft')
        conds(end+1,:) = [sg.alt_ft, sg.mach]; %#ok<AGROW>
    end
end
[~, ia] = unique(conds, 'rows', 'stable');
conds = conds(ia,:);
alt_ft_list = conds(:,1)';
M_list      = conds(:,2)';
fprintf('Mission flight conditions used:\n');
for j = 1:numel(M_list), fprintf('  M %.2f at %6.0f ft\n', M_list(j), alt_ft_list(j)); end
assert(strcmp(G.tail_type,'twin_vertical'), 'This builder only handles tail_type = twin_vertical.');

if isempty(S_ref_ft2)
    assert(isfield(G,'wing_area_fixed_ft2'), 'JSON has no geometry.wing_area_fixed_ft2; set S_ref_ft2 above.');
    S_ref_ft2 = G.wing_area_fixed_ft2;
end
if isempty(l_nac_ft)
    P = J.propulsion;
    l_nac_ft = G.nacelle.length_over_engine_length * P.engine_len_k * P.T_SL_each_lbf^0.4;   % ft
end
fprintf('S_ref = %.1f ft^2 (JSON), nacelle length = %.2f ft\n', S_ref_ft2, l_nac_ft);

S   = S_ref_ft2;  AR = G.AR;  lam = G.taper_ratio;
b   = sqrt(AR*S);
cr  = 2*S/(b*(1+lam));   ct = lam*cr;
tanLE = tand(G.sweep_c4_deg) + (1/AR)*(1-lam)/(1+lam);
MAC  = (2/3)*cr*(1+lam+lam^2)/(1+lam);
yMAC = (b/6)*(1+2*lam)/(1+lam);

F   = G.fuselage;
Lf  = F.nose_length_ft + F.constant_length_ft + F.tailcone_length_ft;
x_c4 = x_wing_c4_frac*Lf;                       % wing MAC c/4 station
x0   = x_c4 - 0.25*MAC - yMAC*tanLE;            % wing root LE station

% --- wing (root at the centreline, exposure starts at the fuselage side)
wing = mk_surf('wing', [x0; x0+tanLE*b/2]*ft, [0; b/2]*ft, [0; (b/2)*tand(G.dihedral_deg)]*ft, ...
    [cr; ct]*ft, [G.incidence_deg; G.incidence_deg+G.twist_deg], ...
    [G.thickness_ratio_root; G.thickness_ratio_tip], 0.02, true, 0.5*F.width_ft*ft, 1.0, G.kappaA, true, false);

% --- horizontal tail (tail-volume sizing, as in CcaGeom)
H   = G.horizontal_tail;
Sht = H.volume_coefficient*S*MAC/H.arm_ft;
bh  = sqrt(H.AR*Sht);  crh = 2*Sht/(bh*(1+H.taper_ratio));  cth = H.taper_ratio*crh;
tanLEh = tand(H.sweep_c4_deg) + (1/H.AR)*(1-H.taper_ratio)/(1+H.taper_ratio);
MACh  = (2/3)*crh*(1+H.taper_ratio+H.taper_ratio^2)/(1+H.taper_ratio);
yMACh = (bh/6)*(1+2*H.taper_ratio)/(1+H.taper_ratio);
xh0   = (x_c4 + H.arm_ft) - 0.25*MACh - yMACh*tanLEh;
htail = mk_surf('htail', [xh0; xh0+tanLEh*bh/2]*ft, [0; bh/2]*ft, [0; 0], [crh; cth]*ft, 0, H.thickness_ratio, ...
    0, true, 0.5*F.tailcone_end_width_ft*ft, 1.05, 0.87, false, ~isempty(xcg_ft));

% --- twin canted fins (total area = 0.85 * single-fin area, as in CcaGeom)
V    = G.vertical_tail;  cant = G.twin_vertical.cant_deg;
Svt  = 0.85*V.volume_coefficient*S*b/V.arm_ft;     % both fins
Sf   = Svt/2;                                      % one fin
hf   = sqrt(V.AR*Sf);                              % slant span of one fin
crv  = 2*Sf/(hf*(1+V.taper_ratio));  ctv = V.taper_ratio*crv;
tanLEv = tand(V.sweep_c4_deg) + (1/V.AR)*(1-V.taper_ratio)/(1+V.taper_ratio);
MACv  = (2/3)*crv*(1+V.taper_ratio+V.taper_ratio^2)/(1+V.taper_ratio);
sMACv = (hf/3)*(1+2*V.taper_ratio)/(1+V.taper_ratio);
xv0   = (x_c4 + V.arm_ft) - 0.25*MACv - sMACv*tanLEv;
if isempty(y_fin_root_ft), y_fin_root_ft = 0.35*F.width_ft; end
z_fin0 = 0.5*F.tailcone_end_height_ft;
fins = mk_surf('fins', [xv0; xv0+tanLEv*hf]*ft, [y_fin_root_ft; y_fin_root_ft+hf*sind(cant)]*ft, ...
    [z_fin0; z_fin0+hf*cosd(cant)]*ft, [crv; ctv]*ft, 0, V.thickness_ratio, 0, true, 0, 1.05, 0.87, false, false);

geom.surfaces = [wing, htail, fins];

% --- fuselage: cone nose + constant section + linear tailcone (same as CcaGeom)
ln = F.nose_length_ft; lc = F.constant_length_ft; lt = F.tailcone_length_ft;
xf = linspace(0, Lf, 160)';
wf = zeros(size(xf)); hf_ = wf;
for i = 1:numel(xf)
    x = xf(i);
    if x <= ln
        k = x/ln;  wf(i) = F.width_ft*k;  hf_(i) = F.height_ft*k;
    elseif x <= ln+lc
        wf(i) = F.width_ft;  hf_(i) = F.height_ft;
    else
        k = (x-ln-lc)/lt;
        wf(i) = F.width_ft  + k*(F.tailcone_end_width_ft  - F.width_ft);
        hf_(i) = F.height_ft + k*(F.tailcone_end_height_ft - F.height_ft);
    end
end
a_ = wf/2;  b_ = hf_/2;
a_fus = pi*a_.*b_*ft^2;                                         % m^2
perim = pi*(3*(a_+b_) - sqrt((3*a_+b_).*(a_+3*b_)))*ft;        % m (Ramanujan ellipse perimeter)
geom.bodies = struct('name','fuselage','x',xf*ft,'area',a_fus,'perimeter',perim, ...
    'upsweep',atand(((F.height_ft-F.tailcone_end_height_ft)/2)/lt), 'base', nose_base_frac*a_fus(end));

% --- nacelle: surrogate for inlet/duct/engine skin, same size as the sizing code's nacelle
N = G.nacelle;
geom.nacelles = struct('name','nacelle','x',x_nac_frac*Lf*ft,'length',l_nac_ft*ft, ...
    'Dmax',N.diameter_ft*ft,'count',1,'y',0,'z',0,'Q',1.0);

% not in the JSON: gear / flaps / misc drag left empty (clean configuration)
geom.stores = struct([]);  geom.gear = struct([]);  geom.misc = struct([]);
geom.inlets = struct([]);  geom.flaps = struct([]);
geom.mass = struct();
if ~isempty(xcg_ft), geom.mass.xcg = xcg_ft*ft; end

%% ---- flight conditions ---------------------------------------------------
flight.M        = M_list;
flight.alt      = alt_ft_list*ft;            % m
flight.CL       = 0:0.05:1.2;
flight.CLcruise = CL_cruise;                 % CL used for the drag-rise Mach
flight.plot     = false;      % we make our own summary figure below

%% ---- run ---------------------------------------------------------------------
res = aero_drag(geom, flight);                 % polars at the mission conditions

% Drag-rise sweep at ONE altitude (30 kft) so the Mach trend is not polluted by altitude changes
fs = flight;  fs.M = 0.30:0.05:0.95;  fs.alt = 30000*ft;  fs.CLcruise = CL_cruise;
rs = aero_drag(geom, fs);
dr = rs.post.dragRise;

%% ---- report ------------------------------------------------------------------
m2ft2 = 1/ft^2;
fprintf('\nS_ref %.1f ft^2 | b %.2f ft | AR %.2f | wing c/4 at x = %.1f ft | fuselage %.1f ft\n', ...
    res.geo.Sref*m2ft2, res.geo.bref/ft, res.geo.AR, x_c4, Lf);

fprintf('\nWetted area, ft^2:   aero_drag   sizing code (ref_sizing above)\n');
prow = @(nm, a, r) fprintf('  %-16s %9.1f   %9s\n', nm, a, ternary(isnan(r), 'n/a', sprintf('%.1f', r)));
prow('wing',            res.geo.surf(1).Swet*m2ft2, ref_sizing.wing);
prow('horizontal tail', res.geo.surf(2).Swet*m2ft2, ref_sizing.htail);
prow('fins (both)',     res.geo.surf(3).Swet*m2ft2, ref_sizing.vtail);
prow('fuselage',        res.geo.body(1).Swet*m2ft2, ref_sizing.fuselage);
prow('nacelle',         res.geo.nac(1).Swet*m2ft2,  ref_sizing.nacelle);
Sw_aero = (res.geo.surf(1).Swet + res.geo.surf(2).Swet + res.geo.surf(3).Swet + res.geo.body(1).Swet + res.geo.nac(1).Swet)*m2ft2;
prow('TOTAL', Sw_aero, ref_sizing.wing + ref_sizing.htail + ref_sizing.vtail + ref_sizing.fuselage + ref_sizing.nacelle);

fprintf('\n   M    alt[ft]    CD0     e_osw   L/Dmax   CL@L/Dmax\n');
for j = 1:numel(M_list)
    fprintf(' %.2f  %7.0f  %.5f  %.3f   %6.2f   %.3f\n', M_list(j), alt_ft_list(j), ...
        res.cd0.total(j), res.ind.e_osw(j), res.post.LDmax(j), res.post.CL_LDmax(j));
end

fprintf('\nCD0 breakdown at M = %.2f (counts):\n', M_list(1));
bd = res.post.cd0_breakdown;
for q = 1:size(bd,1), fprintf('  %-14s %7.1f\n', bd{q,1}, 1e4*bd{q,2}); end
if ~isempty(dr)
    fprintf('\nDrag-rise Mach (dCD/dM = 0.1) at CL = %.2f, 30 kft: %.3f\n', dr.CL, dr.Mdd);
end

%% ---- summary figure for the slide ---------------------------------------------
P = res.polar;  nM = numel(M_list);  cols = lines(nM);
lbl = arrayfun(@(j) sprintf('M %.2f, %.0f kft', M_list(j), alt_ft_list(j)/1000), 1:nM, 'UniformOutput', false);
fig = figure('Color','w','Position',[100 100 1250 820]);

subplot(2,2,1); hold on; grid on; box on;
for j = 1:nM
    plot(P.CD(j,:), P.CL, '-', 'Color', cols(j,:), 'LineWidth', 1.8, 'DisplayName', lbl{j});
    [~, k] = min(abs(P.CL - res.post.CL_LDmax(j)));
    plot(P.CD(j,k), P.CL(k), 's', 'Color', cols(j,:), 'MarkerFaceColor', 'w', 'MarkerSize', 7, 'HandleVisibility', 'off');
end
xlabel('C_D'); ylabel('C_L'); title('Drag polar (squares = L/D_{max})'); legend('Location','southeast','FontSize',8);

subplot(2,2,2); hold on; grid on; box on;
for j = 1:nM
    plot(P.CL, P.LD(j,:), '-', 'Color', cols(j,:), 'LineWidth', 1.8);
    plot(res.post.CL_LDmax(j), res.post.LDmax(j), 's', 'Color', cols(j,:), 'MarkerFaceColor', 'w', 'MarkerSize', 7);
end
xlabel('C_L'); ylabel('L/D'); title('Lift-to-drag ratio'); xlim([0 1.0]);
ylim([0, 1.15*max(res.post.LDmax)]);

subplot(2,2,3); hold on; grid on; box on;
if ~isempty(dr)
    area(dr.M, dr.comp(:,1:3));
    if ~isnan(dr.Mdd), xline(dr.Mdd, 'k--', sprintf('M_{DD} = %.2f', dr.Mdd), 'LabelVerticalAlignment','bottom'); end
    xline(G.dash_mach, ':', 'dash M', 'LabelVerticalAlignment','top');
    legend({'CD0','induced + trim + viscous','wave'}, 'Location','northwest', 'FontSize', 8);
    xlabel('Mach'); ylabel('C_D'); title(sprintf('Drag vs Mach at C_L = %.2f, 30 kft', dr.CL));
end

subplot(2,2,4); grid on; box on;
bd = res.post.cd0_breakdown;
barh(1e4*cell2mat(bd(end:-1:1,2)));
set(gca, 'YTick', 1:size(bd,1), 'YTickLabel', bd(end:-1:1,1), 'FontSize', 9);
xlabel('drag counts (C_D \times 10^4)'); title(sprintf('CD0 build-up, %s', lbl{1}));

exportgraphics(fig, 'aero_summary_x2.png', 'Resolution', 200);
fprintf('\nSaved aero_summary_x2.png\n');

%% ---- standalone L/D vs CL figure (slide) --------------------------------------
f2 = figure('Color','w','Position',[100 100 900 620]); hold on; grid on; box on;
for j = 1:nM
    plot(P.CL, P.LD(j,:), '-', 'Color', cols(j,:), 'LineWidth', 2, 'DisplayName', lbl{j});
    plot(res.post.CL_LDmax(j), res.post.LDmax(j), 's', 'Color', cols(j,:), ...
        'MarkerFaceColor', 'w', 'MarkerSize', 8, 'HandleVisibility', 'off');
end
xline(CL_cruise, 'k--', sprintf('cruise C_L = %.2f', CL_cruise), 'LineWidth', 1.5, ...
    'LabelVerticalAlignment', 'bottom', 'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
LDc = interp1(P.CL, P.LD(1,:), CL_cruise);
plot(CL_cruise, LDc, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 7, 'HandleVisibility', 'off');
xlabel('C_L'); ylabel('L/D'); xlim([0 1.0]); ylim([0, 1.15*max(res.post.LDmax)]);
title('Lift-to-drag ratio (squares = L/D_{max})'); legend('Location', 'southeast', 'FontSize', 9);
set(gca, 'FontSize', 12);
exportgraphics(f2, 'aero_LD_vs_CL_x2.png', 'Resolution', 250);
fprintf('Saved aero_LD_vs_CL_x2.png  (L/D at CL=%.2f, first condition: %.2f)\n', CL_cruise, LDc);


%% ---- local helpers ---------------------------------------------------------
function v = ternary(c, a, b)
if c, v = a; else, v = b; end
end

function s = mk_surf(name, x, y, z, c, tw, tc, camber, sym, expStart, Q, kappa, main, trim)
% One lifting surface with every field aero_drag expects (lengths in metres).
s = struct('name', name, 'x', x(:), 'y', y(:), 'z', z(:), 'chord', c(:), 'twist', tw(:), 'tc', tc(:), ...
    'xc_tmax', 0.40, 'camber', camber, 'camber_pos', 0.4, 'symmetric', sym, 'expStart', expStart, ...
    'Q', Q, 'lam', 0, 'k', 0.634e-5, 'kappaA', kappa, 'main', main, 'trim', trim, 'tau', 1, 'vlm', []);
end
