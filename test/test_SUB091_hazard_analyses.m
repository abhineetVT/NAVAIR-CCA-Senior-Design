function tests = test_SUB091_hazard_analyses
%TEST_SUB091_HAZARD_ANALYSES  SUB-091: Hazard analyses. Preliminary hazard analysis at CoDR, subsystem and system hazard analyses at PDR, per MIL-STD-882E.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: PHA delivered with CoDR package.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testPHACoversMainHazardSources(testCase)
H = need(testCase, 'hazards', 'no preliminary hazard analysis yet.');
txt = lower(strjoin(string({H.hazard}), ' '));
src = ["control", "link", "arrest", "weapon", "fire", "engine"];
have = arrayfun(@(s) contains(txt, s), src);
verifyTrue(testCase, all(have), "PHA misses hazard sources: " + strjoin(src(~have), ", "));
end

function testEveryHazardHasMitigation(testCase)
H = need(testCase, 'hazards', 'no preliminary hazard analysis yet.');
noMit = string({H(arrayfun(@(h) strlength(string(h.mitigation)) == 0, H)).id});
verifyEmpty(testCase, noMit, "Hazards without mitigation: " + strjoin(noMit, ", "));
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end
