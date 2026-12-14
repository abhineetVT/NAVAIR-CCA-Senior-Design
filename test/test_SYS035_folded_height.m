function tests = test_SYS035_folded_height
%TEST_SYS035_FOLDED_HEIGHT  SYS-035: Overall height, wings folded. ≤18.5 ft.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Folded height on gear (static, full fuel) from the CAD/OpenVSP model <= 18.5 ft.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testHeightFromModel(testCase)
% tallest point on gear: fin tip (canted fins) or a folded outer wing panel
G = x2_vsp();
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
z = G.Fin.z + G.Fin.span/2*sind(G.Fin.roll_deg);
if J.geometry.fold_fraction < 1
    z = max(z, G.Wing.z + G.Wing.span/2*(1 - J.geometry.fold_fraction));
end
h = z - G.ground_z;
log(testCase, sprintf('Height on gear %.1f ft (CoDR slide 25: %.0f ft)', h, x2_carrier_baseline().height_ft));
verifyLessThanOrEqual(testCase, h, 18.5, sprintf('Height %.1f ft above 18.5 ft', h));
end
