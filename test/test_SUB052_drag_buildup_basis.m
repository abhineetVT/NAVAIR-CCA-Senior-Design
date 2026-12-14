function tests = test_SUB052_drag_buildup_basis
%TEST_SUB052_DRAG_BUILDUP_BASIS  SUB-052: mission analysis uses a component drag build-up with wetted areas taken from the current OpenVSP model of each concept (CompGeom), not regression values.
%   Verification method in requirements.slreqx: Inspection.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testBuildUpHasEveryComponent(testCase)
D_ = x2_sized_design();
g = D_.disc.geom;
for a = [g.S_wet_wing, g.S_wet_fuselage, g.S_wet_nacelle, g.S_wet_ht, g.S_wet_vt]
    verifyGreaterThan(testCase, a, 0, 'A component has no wetted area in the build-up');
end
verifyEqual(testCase, g.S_wet_wing + g.S_wet_fuselage + g.S_wet_nacelle + g.S_wet_ht + g.S_wet_vt, g.S_wet, 'RelTol', 0.02, ...
    'Component wetted areas do not add up to the total');
end

function testMissionPolarUsesBuildUp(testCase)
D_ = x2_sized_design();
aero = D_.disc.aero;
st = get_state(30000, 0.7);
verifyGreaterThanOrEqual(testCase, aero.drag_polar(st).CD0 + 1e-9, aero.cd0_buildup(st), 'Mission polar CD0 is below the component build-up');
end

function testWettedAreasMatchOpenVSP(testCase)
f = proj_path('src', 'disciplines', 'geometry', 'openvsp_X2', 'X2_CompGeom.csv');
if ~isfile(f)
    assumeFail(testCase, ['Incomplete: no OpenVSP CompGeom output (X2_CompGeom.csv) is in the repo, and CcaGeom computes S_wet from parametric ' ...
        'formulas (Raymer Eq. 7.13 and exposed-area relations), not from CompGeom. Export CompGeom from X2_V3.vsp3, then compare the totals here.']);
end
T = readtable(f);
D_ = x2_sized_design();
verifyEqual(testCase, D_.disc.geom.S_wet, sum(T.Wet_Area), 'RelTol', 0.05, 'Wetted area differs from OpenVSP CompGeom by more than 5%');
end
