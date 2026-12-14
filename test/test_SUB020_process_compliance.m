function tests = test_SUB020_process_compliance
%TEST_SUB020_PROCESS_COMPLIANCE  SUB-020: Design/verification process compliance. Follows NAVAIRINST 13034.1 flight-clearance review and MIL-HDBK-516D airworthiness criteria.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Flight clearance plan referencing NAVAIRINST 13034.1.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testFlightClearancePlan(testCase)
S = x2_systems_baseline();
verifyTrue(testCase, any(startsWith(S.airworthiness.standards, 'NAVAIRINST 13034.1')), 'Flight clearance basis is not NAVAIRINST 13034.1');
verifyTrue(testCase, any(startsWith(S.airworthiness.standards, 'MIL-HDBK-516')), 'Airworthiness criteria are not MIL-HDBK-516');
verifySubstring(testCase, S.airworthiness.flight_clearance, '13034.1', 'Flight clearance plan does not cite NAVAIRINST 13034.1');
end

function testClearanceBeforeFirstFlight(testCase)
S = x2_systems_baseline();
verifySubstring(testCase, lower(S.airworthiness.flight_clearance), 'before first flight', 'Flight clearance is not required before first flight');
end
