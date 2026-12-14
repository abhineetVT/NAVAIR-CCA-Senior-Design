function G = x2_vsp()
%X2_VSP  Components of the X-2 OpenVSP model, read from
%   src/disciplines/geometry/openvsp_X2/X2_V3.vsp3 (all locations absolute, ft).
%   G.<name> has x, y, z, roll_deg (X_Rel_Rotation), span (TotalSpan, wing-type
%   components, both sides), length (fuselage-type), the width, height and
%   superellipse exponent of each cross-section (w, h, m), and the ellipsoid
%   radii a, b, c (wheels). G.ground_z is the static ground line (bottom of the
%   wheels, gear extended).
%   Used by the propulsion and carrier-suitability tests in test/.
txt = fileread(proj_path('src', 'disciplines', 'geometry', 'openvsp_X2', 'X2_V3.vsp3'));
% top-level <Geom> blocks only (each one holds a nested <Geom> sub-element, so match on the indent)
blocks = regexp(txt, '\n    <Geom>.*?\n    </Geom>', 'match');
G = struct();
for k = 1:numel(blocks)
    b = blocks{k};
    name = regexp(b, '<Name>([^<]*)</Name>', 'tokens', 'once');
    s = struct();
    s.x = one(b, 'X_Location');  s.y = one(b, 'Y_Location');  s.z = one(b, 'Z_Location');
    s.roll_deg = one(b, 'X_Rel_Rotation');
    s.span = one(b, 'TotalSpan');
    s.length = one(b, 'Length');
    s.w = all_(b, 'Super_Width');  s.h = all_(b, 'Super_Height');  s.m = all_(b, 'Super_M');
    s.a = one(b, 'A_Radius');  s.b = one(b, 'B_Radius');  s.c = one(b, 'C_Radius');
    G.(matlab.lang.makeValidName(name{1})) = s;
end
G.ground_z = min([G.NoseWheel.z - G.NoseWheel.c, G.MainWheel.z - G.MainWheel.c]);
end

function v = one(b, p)
t = regexp(b, ['<' p ' Value="([^"]+)"'], 'tokens', 'once');
if isempty(t), v = NaN; else, v = str2double(t{1}); end
end

function v = all_(b, p)
t = regexp(b, ['<' p ' Value="([^"]+)"'], 'tokens');
v = cellfun(@(c) str2double(c{1}), t);
end
