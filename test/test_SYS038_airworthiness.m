function tests = test_SYS038_airworthiness
%TEST_SYS038_AIRWORTHINESS  SYS-038: Airworthiness certification compliance. Meets NAVAIR airworthiness requirements (NAVAIRINST 13034.1 flight clearance; MIL-HDBK-516D criteria).
%   Verification method in requirements.slreqx: Inspection, Analysis.
%   Verification criteria: MIL-HDBK-516D criteria applicability matrix completed and compliance approach stated for each.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testAirworthinessBasisNamed(testCase)
S = x2_systems_baseline();
verifyTrue(testCase, any(startsWith(S.airworthiness.standards, 'NAVAIRINST 13034.1')), 'NAVAIRINST 13034.1 not named');
verifyTrue(testCase, any(startsWith(S.airworthiness.standards, 'MIL-HDBK-516')), 'MIL-HDBK-516 not named');
end

function testApplicabilityMatrix(testCase)
S = x2_systems_baseline();
if ~isfield(S.airworthiness, 'matrix')
    assumeFail(testCase, 'Incomplete: no MIL-HDBK-516D applicability matrix yet. Add S.airworthiness.matrix to x2_systems_baseline.m.');
end
M = S.airworthiness.matrix;
app = M([M.applicable]);
verifyNotEmpty(testCase, app, 'No applicable MIL-HDBK-516D sections');
verifyTrue(testCase, all(arrayfun(@(m) strlength(string(m.approach)) > 0, app)), 'An applicable section has no compliance approach');
need = ["Structures", "Flight technology", "Propulsion", "Software", "System safety"];
have = arrayfun(@(n) any(contains(string({M.section}), n)), need);
verifyTrue(testCase, all(have), "Matrix misses: " + strjoin(need(~have), ", "));
end
