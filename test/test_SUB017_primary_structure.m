function tests = test_SUB017_primary_structure
%TEST_SUB017_PRIMARY_STRUCTURE  SUB-017: Primary structure (wing/fuselage/hook fitting) design condition. Primary structure (wing, fuselage, hook fitting) designed to a 5 g limit load at mid-mission weight; hook fitting reacts at least 200,000 lbf; within the 60,000 lb MTOW ceiling (SYS-037).
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Load cases and sizing margins for each primary member.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testWithinMTOWCeiling(testCase)
D = x2_sized_design();
verifyLessThanOrEqual(testCase, D.result.W_TO, 60000, sprintf('TOGW %.0f lb above the 60,000 lb ceiling', D.result.W_TO));
end

function testMemberMargins(testCase)
M = need(testCase, 'loads.members', 'no load cases or sizing margins by member yet.');
L = need(testCase, 'loads', 'no loads analysis yet.');
verifyGreaterThanOrEqual(testCase, L.n_limit_pos, 5, 'Limit load factor below 5 g');
verifyGreaterThanOrEqual(testCase, L.hook_limit_lbf, 200000, 'Hook fitting below 200,000 lbf');
neg = {M([M.margin] < 0).member};
verifyEmpty(testCase, neg, ['Negative margin: ' strjoin(neg, ', ')]);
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
