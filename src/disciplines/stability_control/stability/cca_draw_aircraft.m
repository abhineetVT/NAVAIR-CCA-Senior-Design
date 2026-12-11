function h = cca_draw_aircraft(ac, xcg, pos, phi, theta, psi, scale, col)
%CCA_DRAW_AIRCRAFT  Wireframe of the r4f planform (wing, body, stabilators,
%   canted fins) drawn at position pos = [north; east; up] (ft) with Euler
%   angles phi, theta, psi (rad). scale enlarges the drawing so it shows on
%   a trajectory thousands of feet long. Returns the line handles.
%
%   Outline points come from the same inputs as the analysis (cca_sc_inputs),
%   as stations in ft (x aft from the nose, y right, z up), then moved to
%   body axes about the CG (x forward, y right, z down).

%% outline polygons, stations in ft (x aft, y right, z up)
xt = ac.x_LE_root + (ac.b/2)*tan(ac.sweep_LE); % wing tip LE station
wing = [ac.x_LE_root 0 ac.z_w; xt ac.b/2 ac.z_w; xt + ac.ct ac.b/2 ac.z_w; ac.x_LE_root + ac.cr 0 ac.z_w; xt + ac.ct -ac.b/2 ac.z_w; xt -ac.b/2 ac.z_w; ac.x_LE_root 0 ac.z_w];

xth = ac.x_LE_root_h + ac.bh_panel*tan(ac.sweep_LE_h); % stabilator tip LE station
yt = ac.y_root_h + ac.bh_panel;
stab_r = [ac.x_LE_root_h ac.y_root_h ac.z_h; xth yt ac.z_h; xth + ac.cth yt ac.z_h; ac.x_LE_root_h + ac.crh ac.y_root_h ac.z_h; ac.x_LE_root_h ac.y_root_h ac.z_h];
stab_l = stab_r;
stab_l(:,2) = -stab_l(:,2);

xtv = ac.x_LE_root_v + ac.bv_panel*tan(ac.sweep_LE_v); % fin tip LE station
ytv = ac.y_root_v + ac.bv_panel*cos(ac.Gam_v);
ztv = ac.z_root_v + ac.bv_panel*sin(ac.Gam_v);
fin_r = [ac.x_LE_root_v ac.y_root_v ac.z_root_v; xtv ytv ztv; xtv + ac.ctv ytv ztv; ac.x_LE_root_v + ac.crv ac.y_root_v ac.z_root_v; ac.x_LE_root_v ac.y_root_v ac.z_root_v];
fin_l = fin_r;
fin_l(:,2) = -fin_l(:,2);

fus_x = [0.0 2.4 5.4 9.0 13.0 17.5 22.0 26.5 30.0 32.8]; % ft [r4f fus_x]
fus_w = [0.55 1.85 3.30 4.90 6.10 6.70 6.80 6.30 5.40 3.30]; % ft [r4f fus_w]
body = [];
for i = 1:length(fus_x)
    body(end+1,:) = [fus_x(i) fus_w(i)/2 0];
end
for i = length(fus_x):-1:1
    body(end+1,:) = [fus_x(i) -fus_w(i)/2 0];
end
body(end+1,:) = body(1,:);

parts = {wing, stab_r, stab_l, fin_r, fin_l, body};

%% body axes -> earth axes (north, east, up)
% Body: xb = -(x - xcg), yb = y, zb = -z. Rotation body -> NED is
% Rz(psi)*Ry(theta)*Rx(phi); NED -> (north, east, up) flips the last axis.
cf = cos(phi);
sf = sin(phi);
ct = cos(theta);
st = sin(theta);
cp = cos(psi);
sp = sin(psi);
Rx = [1 0 0; 0 cf -sf; 0 sf cf];
Ry = [ct 0 st; 0 1 0; -st 0 ct];
Rz = [cp -sp 0; sp cp 0; 0 0 1];
R = Rz*Ry*Rx;

h = [];
for k = 1:length(parts)
    P = parts{k};
    xyz = [];
    for i = 1:size(P,1)
        pb = [-(P(i,1) - xcg); P(i,2); -P(i,3)]*scale;
        pn = R*pb;
        xyz(:,i) = pos + [pn(1); pn(2); -pn(3)];
    end
    h(end+1) = plot3(xyz(1,:), xyz(2,:), xyz(3,:), '-', 'Color', col, 'LineWidth', 1.2);
end
end
