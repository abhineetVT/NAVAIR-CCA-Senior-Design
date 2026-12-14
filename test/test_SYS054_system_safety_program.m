function tests = test_SYS054_system_safety_program
%TEST_SYS054_SYSTEM_SAFETY_PROGRAM  SYS-054: System safety program. A system safety program per MIL-STD-882E shall run from concept through IOC, with a preliminary hazard list at CoDR and a hazard tracking log thereafter.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Preliminary hazard list presented at CoDR.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testPreliminaryHazardList(testCase)
H = need(testCase, 'hazards', 'no preliminary hazard list yet.');
verifyTrue(testCase, all(ismember([H.severity], 1:4)), 'A hazard has no MIL-STD-882E severity (1-4)');
verifyTrue(testCase, all(ismember([H.probability], 'A':'E')), 'A hazard has no MIL-STD-882E probability (A-E)');
verifyEqual(testCase, numel(unique({H.id})), numel(H), 'Hazard IDs are not unique');
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end
