function tests = test_SUB090_health_monitoring
%TEST_SUB090_HEALTH_MONITORING  SUB-090: Health monitoring. Onboard health monitoring shall record engine, structural (hook and gear loads) and avionics data per sortie for condition-based maintenance.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Monitored-parameter list.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testMonitoredParameters(testCase)
p = lower(string(need(testCase, 'health_monitoring', 'no monitored-parameter list yet.')));
need4 = ["engine", "hook", "gear", "avionics"];
have = arrayfun(@(n) any(contains(p, n)), need4);
verifyTrue(testCase, all(have), "Health monitoring does not record: " + strjoin(need4(~have), ", "));
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end
