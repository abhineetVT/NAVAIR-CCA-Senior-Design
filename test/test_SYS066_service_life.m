function tests = test_SYS066_service_life
%TEST_SYS066_SERVICE_LIFE  SYS-066: Service life. Airframe service life of at least 10 years in the maritime environment, with a fatigue spectrum including catapult launches and arrested landings at the annual sortie rate of the ConOps (rate TBD).
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Fatigue analysis to 2x the design spectrum (SUB-038).
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testFatigueToTwiceSpectrum(testCase)
F = need(testCase, 'fatigue', 'no fatigue analysis yet, and the annual sortie rate in SYS-066 is still TBD.');
verifyGreaterThanOrEqual(testCase, F.spectrum_factor, 2, 'Fatigue analysis covers less than 2x the design spectrum');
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
