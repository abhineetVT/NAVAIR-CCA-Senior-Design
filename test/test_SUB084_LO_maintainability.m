function tests = test_SUB084_LO_maintainability
%TEST_SUB084_LO_MAINTAINABILITY  SUB-084: Low-observable maintainability. Low-observable treatments shall be restorable at organizational level aboard ship, without cure times longer than one turnaround (SYS-065) for routine access panels.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Access-panel list with LO restoration method.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testOnDeckRepairWithoutCure(testCase)
A = x2_airframe_baseline();
verifySubstring(testCase, A.lo_repair.on_deck, 'RAM mats', 'No organizational-level LO repair aboard ship');
verifySubstring(testCase, A.lo_repair.on_deck, 'no cure', 'On-deck LO repair needs a cure time');
verifySubstring(testCase, A.lo_repair.edges, 'swapped', 'Edge treatments are not replaceable in place');
end

function testAccessPanelRestorationList(testCase)
P = need(testCase, 'lo_panels', 'no access-panel list with LO restoration method yet.');
verifyTrue(testCase, all(arrayfun(@(p) strlength(string(p.restoration)) > 0, P)), 'An access panel has no LO restoration method');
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
