function tests = test_SUB080_safe_separation
%TEST_SUB080_SAFE_SEPARATION  SUB-080: Safe separation. Store separation from the bay and external stations shall be shown safe across the release envelope per MIL-HDBK-1763.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Separation analysis plan (CFD/wind tunnel, FT-003).
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testSeparationInTestPlan(testCase)
P = x2_te_plan();
if ~isfield(P, 'ft003') || ~isfield(P.ft003, 'items')
    assumeFail(testCase, 'Incomplete: land-based envelope expansion (FT-003) is not approved in x2_te_plan.m yet.');
end
verifyTrue(testCase, any(contains(P.ft003.items, 'separation')), 'FT-003 does not include weapons separation');
end

function testBaySizedForBothLoads(testCase)
A = x2_airframe_baseline();
verifyTrue(testCase, any(contains(A.bay.loads, 'AIM-120D')) && any(contains(A.bay.loads, 'GBU-53')), ...
    'Separation envelope must cover both bay loads');
end
