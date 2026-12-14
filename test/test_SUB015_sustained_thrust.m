function tests = test_SUB015_sustained_thrust
%TEST_SUB015_SUSTAINED_THRUST  SUB-015: Sustained thrust duration capability. Sustains max (A2A) / intermediate (strike) thrust for the required combat-persistence durations without exceeding thermal/fuel-flow limits.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Mission segments at max (A2A) and intermediate (strike) thrust within engine time limits.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testStrikeDashWithinIntermediateLimit(testCase)
% two 50 nm sea-level dashes at intermediate thrust (RFP strike mission)
seg = segments('cca_requirements_x2.json', 'carrier_strike');
t = 0;
for k = 1:numel(seg)
    if strcmp(seg{k}.type, 'dash') && seg{k}.alt_ft == 0
        t = t + 60*seg{k}.distance_nm/(seg{k}.mach*661.47);   % min, sea-level speed of sound 661.47 kt
    end
end
L = need(testCase, 'x2_propulsion_baseline', 'time_limits', sprintf('no F414 rating time limits yet (strike needs %.1f min at intermediate).', t));
verifyLessThanOrEqual(testCase, t, L.intermediate_min, sprintf('%.1f min at intermediate exceeds the engine limit', t));
end

function testA2ACombatModeledAtMaxThrust(testCase)
% RFP: at least 2 min of combat at maximum thrust at 10,000 ft
seg = segments('cca_counter_air.json', 'counter_air');
ok = cellfun(@(s) isfield(s, 'time_min') && s.time_min >= 2 && isfield(s, 'alt_ft') && s.alt_ft == 10000 && rating(s) == "ab", seg);
verifyTrue(testCase, any(ok), 'Counter-air combat is not flown at maximum (afterburner) thrust: it is modeled as a 2 min loiter');
end

function testA2ACombatWithinMaxLimit(testCase)
L = need(testCase, 'x2_propulsion_baseline', 'time_limits', 'no F414 afterburner time limit yet (A2A combat is 2 min, 5 min desired).');
verifyGreaterThanOrEqual(testCase, L.max_ab_min, 2, 'Afterburner limit below the 2 min combat');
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
function seg = segments(file, mission)
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', file)));
seg = J.missions.(mission).segments;
if ~iscell(seg), seg = num2cell(seg); end
end

function r = rating(s)
if isfield(s, 'rating'), r = string(s.rating); else, r = ""; end
end
