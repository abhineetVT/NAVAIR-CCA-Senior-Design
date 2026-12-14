function tests = test_SYS064_maintenance_burden
%TEST_SYS064_MAINTENANCE_BURDEN  SYS-064: Maintenance burden. Maintenance man-hours per flight hour shall not exceed the F/A-18E/F value, with all scheduled and unscheduled maintenance aboard ship done at organizational level.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Maintainability estimate vs published F/A-18E/F MMH/FH.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testMMHFHAtMostSuperHornet(testCase)
x = need(testCase, 'mmh_per_fh', 'no X2 maintenance man-hours per flight hour estimate yet.');
ref = need(testCase, 'f18ef_mmh_per_fh', 'no published F/A-18E/F MMH/FH value yet (requirement is TBR).');
verifyLessThanOrEqual(testCase, x, ref, sprintf('X2 %.1f MMH/FH above F/A-18E/F %.1f', x, ref));
end

function testEveryCriticalSystemHasAccess(testCase)
% organizational-level maintenance needs door access to each serviced system (CoDR slide 36)
S = x2_systems_baseline();
routes = lower(string(S.access));
need4 = ["engine", "avionics", "fuel", "gear", "hydraulics"];
have = arrayfun(@(n) any(contains(routes, n)), need4);
verifyTrue(testCase, all(have), "No access route recorded for: " + strjoin(need4(~have), ", "));
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end
