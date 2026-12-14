function tests = test_SUB087_LRU_replacement_time
%TEST_SUB087_LRU_REPLACEMENT_TIME  SUB-087: LRU replacement time. Any avionics LRU shall be replaceable in 30 min or less (TBR) at organizational level with common hand tools.
%   Verification method in requirements.slreqx: Analysis, Demonstration.
%   Verification criteria: Access-panel map with LRU locations.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testAccessMapWithLRULocations(testCase)
S = x2_systems_baseline();
verifyNotEmpty(testCase, S.lru_locations, 'No LRU locations recorded');
verifySubstring(testCase, S.lru_access, 'standing height', 'LRU access doors are not at standing height');
verifySubstring(testCase, S.lru_access, 'swap in place', 'LRUs cannot be swapped in place');
end

function testReplacementWithin30Min(testCase)
t = need(testCase, 'lru_replace_min', 'no LRU replacement time estimate yet (TBR 30 min).');
verifyLessThanOrEqual(testCase, t, 30, sprintf('LRU replacement %.0f min, above 30 min', t));
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end
