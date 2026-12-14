function tests = test_SUB046_tiedown_towing
%TEST_SUB046_TIEDOWN_TOWING  SUB-046: Deck tie-down and towing points. Tie-down fittings and tow points compatible with existing CVN tie-down chains and tow bars.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Fittings on the three-view.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testTiedownFittings(testCase)
p = need(testCase, 'x2_carrier_baseline', 'tiedown_points', 'tie-down fittings not on the three-view yet.');
verifyGreaterThanOrEqual(testCase, numel(p), 4, 'Fewer than four tie-down points');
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
