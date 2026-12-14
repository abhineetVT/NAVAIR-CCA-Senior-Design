function tests = test_SYS043_infrared_signature
%TEST_SYS043_INFRARED_SIGNATURE  SYS-043: Infrared signature. The engine face shall not be visible from the frontal sector and the hot nozzle shall be shielded from below in level flight, without afterburner use in cruise.
%   Verification method in requirements.slreqx: Inspection, Analysis.
%   Verification criteria: Line-of-sight check on the OpenVSP model (SUB-024); nozzle shielding shown on the three-view.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testEngineFaceHidden(testCase)
P = x2_propulsion_baseline();
verifySubstring(testCase, P.inlet.duct, 'S-duct', 'Engine face not hidden by an S-duct');
verifyTrue(testCase, x2_airframe_baseline().engine_face_hidden, 'Airframe record does not show the engine face hidden');
end

function testNoAfterburnerInCruise(testCase)
% afterburner only where the RFP asks for maximum thrust (A2A combat); never in cruise, climb or loiter
for c = {{'cca_requirements_x2.json', 'carrier_strike'}, {'cca_counter_air.json', 'counter_air'}}
    seg = segments(c{1}{1}, c{1}{2});
    for k = 1:numel(seg)
        if any(strcmp(seg{k}.type, {'cruise', 'climb', 'loiter'})) && ~(isfield(seg{k}, 'time_min') && seg{k}.time_min <= 5 && seg{k}.alt_ft == 10000 && seg{k}.mach > 0.6)
            verifyNotEqual(testCase, rating(seg{k}), "ab", sprintf('%s segment %d of %s uses afterburner', seg{k}.type, k, c{1}{2}));
        end
    end
end
end

function testNozzleShieldedFromBelow(testCase)
s = need(testCase, 'x2_propulsion_baseline', 'nozzle_shielding', 'nozzle shielding from below not on the three-view yet.');
verifyNotEmpty(testCase, s);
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
