function tests = test_SUB016_drag_divergence
%TEST_SUB016_DRAG_DIVERGENCE  SUB-016: Airframe/propulsion dash-speed capability. Sustains Mach 0.8 at 30,000 ft without exceeding structural/thermal limits, with drag-divergence Mach at 30,000 ft of at least 0.85.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Drag-divergence Mach of at least 0.85 at 30,000 ft (Korn/Lock in CcaGeom).
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testMddAt30kft(testCase)
R = x2Result();
verifyGreaterThanOrEqual(testCase, R.geometry.Mdd, 0.85, sprintf('Drag-divergence Mach %.3f is below 0.85', R.geometry.Mdd));
end

function testDashMarginOverMdd(testCase)
R = x2Result();
J = x2Json();
verifyGreaterThanOrEqual(testCase, R.geometry.dash_margin_actual, J.geometry.dash_margin_required, ...
    'Mdd margin over the dash Mach is below the margin required in the JSON');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
