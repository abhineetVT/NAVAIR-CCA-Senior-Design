function tests = test_SYS006_no_single_point_failure
%TEST_SYS006_NO_SINGLE_POINT_FAILURE  SYS-006: No single-point failure near the ship. No single failure in flight control, navigation, propulsion control or the command link shall cause loss of control inside the carrier control zone (5 nm radius, surface to 2,500 ft). Any failure that degrades recovery capability shall cause the aircraft to divert or ditch clear of the ship (SYS-049, SUB-005).
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: FMEA of flight-critical systems shows no single-point loss of control; HIL test of failure responses.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testFlightControlAndBusRedundant(testCase)
A = x2_avionics_baseline();
verifyGreaterThanOrEqual(testCase, A.fcs.channels, 2, 'Flight control computer is not redundant');
verifyGreaterThanOrEqual(testCase, A.bus.count, 2, 'Flight-critical data bus is not redundant');
end

function testFmeaShowsNoSinglePointLoss(testCase)
F = need(testCase, 'fmea', 'no FMEA of the flight-critical systems yet.');
need4 = ["flight control", "navigation", "engine control", "command link"];
covered = arrayfun(@(k) any(contains(lower(string({F.item})), extractBefore(need4(k) + " ", " "))), 1:numel(need4));
verifyTrue(testCase, all(covered), "FMEA does not cover: " + strjoin(need4(~covered), ", "));
lost = string({F([F.loss_of_control_in_ccz]).item});
verifyEmpty(testCase, lost, "Single failure causes loss of control in the carrier control zone: " + strjoin(lost, ", "));
end

function testHILTestPlanned(testCase)
P = x2_te_plan();
if ~isfield(P, 'ft007')
    assumeFail(testCase, 'Incomplete: the hardware-in-the-loop failure tests (FT-007) are not approved in x2_te_plan.m yet.');
end
verifyNotEmpty(testCase, P.ft007.items, 'FT-007 lists no failure-response tests');
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end
