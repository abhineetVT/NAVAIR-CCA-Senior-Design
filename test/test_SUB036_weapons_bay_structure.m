function tests = test_SUB036_weapons_bay_structure
%TEST_SUB036_WEAPONS_BAY_STRUCTURE  SUB-036: Weapons bay structure and doors. Weapons bay cutout shall carry fuselage bending and torsion with doors open; doors shall open, close and hold at the dash speeds of SYS-022 and SYS-025.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Bay frame/longeron layout; door hinge loads at max q.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testDoorDesignPressureCoversDashQ(testCase)
% doors must open, close and hold at the dash speeds of SYS-022 (M0.8, 30,000 ft)
% and SYS-025 (M0.8, sea level); the sea-level dash sets the highest dynamic pressure
q = max([getfield(get_state(0, 0.8), 'q'), getfield(get_state(30000, 0.8), 'q')]);
p = need(testCase, 'bay.door_limit_psf', sprintf('no bay door design pressure yet (dash q = %.0f psf).', q));
verifyGreaterThanOrEqual(testCase, p, q, sprintf('Door design pressure %.0f psf below dash q %.0f psf', p, q));
end

function v = need(testCase, path, what)
% Field of x2_airframe_baseline.m (dotted path), or Incomplete if it is not set yet.
v = x2_airframe_baseline();
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add A.%s to x2_airframe_baseline.m.', what, path));
    end
    v = v.(parts{k});
end
end
