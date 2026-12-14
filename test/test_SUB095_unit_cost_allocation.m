function tests = test_SUB095_unit_cost_allocation
%TEST_SUB095_UNIT_COST_ALLOCATION  SUB-095: Unit cost allocation. Unit recurring cost shall be allocated to airframe, engine (GFE: shown at $0, with its government-paid cost noted), avionics/mission systems, low-observable treatment and integration, each shown as a share of the SYS-040 cost with the capability it buys, and the allocations shall sum to no more than the SYS-040 threshold.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Cost breakdown chart by group, summing to <= $30M at 500 aircraft.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testAllocationByGroup(testCase)
C = need(testCase, 'cost_allocation', 'no unit cost allocation by group yet.');
if any(arrayfun(@(c) isempty(c.usd_m), C))
    assumeFail(testCase, 'Incomplete: unit cost allocation has empty groups. Fill S.cost_allocation.usd_m in x2_systems_baseline.m.');
end
groups = ["airframe", "engine", "avionics", "low-observable", "integration"];
have = arrayfun(@(g) any(contains(lower(string({C.group})), g)), groups);
verifyTrue(testCase, all(have), "Allocation misses: " + strjoin(groups(~have), ", "));
eng = C(contains(lower(string({C.group})), "engine"));
verifyEqual(testCase, eng.usd_m, 0, 'Engine is GFE and must be allocated $0');
verifyLessThanOrEqual(testCase, sum([C.usd_m]), 30, sprintf('Allocations sum to $%.1fM, above $30M', sum([C.usd_m])));
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end
