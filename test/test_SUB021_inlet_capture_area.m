function tests = test_SUB021_inlet_capture_area
%TEST_SUB021_INLET_CAPTURE_AREA  SUB-021: Inlet capture area. Inlet capture area shall pass the engine corrected airflow at the dash condition (Mach 0.95, 30,000 ft) with no more than 10% spillage, and supply takeoff airflow at 0 kt WOD with auxiliary inlets if needed.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Inlet/engine matching chart for the X-2 side S-duct inlets.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testCaptureAreaAtDash(testCase)
% two side inlets (X2_V3.vsp3, mirrored) against the F414 airflow at M0.95, 30,000 ft
G = x2_vsp();
Ac = 2*superEllipseArea(G.Inlet.w(1), G.Inlet.h(1), G.Inlet.m(1));
Wc = need(testCase, 'x2_propulsion_baseline', 'airflow_corrected_lbs', sprintf('no F414 corrected airflow yet (capture area %.2f ft^2 from X2_V3.vsp3).', Ac));
s = get_state(30000, 0.95);
M = 0.95;  tr = 1 + 0.2*M^2;
mdot = Wc*(s.atm.P_atm/2116.22)*tr^3.5/sqrt((s.atm.T_atm/518.67)*tr);   % lb/s at the engine face
A0 = mdot/(s.rho*32.174*s.V);                                              % free-stream tube, ft^2
spill = 1 - A0/Ac;
log(testCase, sprintf('A0 = %.2f ft^2, Ac = %.2f ft^2, spillage %.0f%%', A0, Ac, 100*spill));
verifyLessThanOrEqual(testCase, A0, Ac, 'Inlets too small for the dash airflow');
verifyLessThanOrEqual(testCase, spill, 0.10, sprintf('Spillage %.0f%% at the dash is over 10%%', 100*spill));
end

function testTakeoffAirflowAtZeroWOD(testCase)
t = need(testCase, 'x2_propulsion_baseline', 'inlet.takeoff', 'no plan for takeoff airflow at 0 kt WOD (auxiliary inlets or lip sizing).');
verifyNotEmpty(testCase, t);
end

function v = need(testCase, rec, path, what)
% Field of a design record (dotted path), or Incomplete if it is not set yet.
v = feval(rec);
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add %s.%s to %s.m.', what, upper(rec(4)), path, rec));
    end
    v = v.(parts{k});
end
end
function A = superEllipseArea(w, h, m)
% area of an OpenVSP superellipse cross-section, width w, height h, exponent m
A = w*h*gamma(1 + 1/m)^2/gamma(1 + 2/m);
end
