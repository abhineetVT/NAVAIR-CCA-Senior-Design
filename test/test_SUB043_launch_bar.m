function tests = test_SUB043_launch_bar
%TEST_SUB043_LAUNCH_BAR  SUB-043: Launch bar and holdback. Nose gear with a launch bar and holdback fitting compatible with the C-13-2 catapult and EMALS shuttle.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Launch bar on the nose-gear drawing.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testLaunchBarInTitanium(testCase)
A = x2_airframe_baseline();
ti = A.materials(contains({A.materials.material}, 'Ti-6Al-4V'));
verifyTrue(testCase, contains(strjoin({ti.component}, ' '), 'launch bar'), 'No launch bar recorded');
end

function testCompatibleWithC13AndEMALS(testCase)
b = need(testCase, 'x2_carrier_baseline', 'launch_bar', 'launch bar and holdback not on the nose-gear drawing yet.');
verifyTrue(testCase, contains(b, 'C-13-2') && contains(b, 'EMALS') && contains(b, 'holdback'), 'Launch bar not shown compatible with C-13-2, EMALS and holdback');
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
