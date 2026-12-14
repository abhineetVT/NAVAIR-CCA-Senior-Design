function tests = test_SYS005_ship_residual_risk
%TEST_SYS005_SHIP_RESIDUAL_RISK  SYS-005: Residual risk to the host carrier. Every identified hazard whose worst credible outcome is damage to the ship or injury to deck crew shall carry a residual risk of "Low" or better on the MIL-STD-882E risk matrix (catastrophic hazards: probability level E, Improbable), no worse than the current F/A-18E/F air wing baseline.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Preliminary hazard analysis lists ship-affecting hazards with mitigations; none above Low residual risk.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testShipHazardsHaveMitigations(testCase)
H = need(testCase, 'hazards', 'no preliminary hazard list yet.');
ship = H([H.affects_ship]);
verifyNotEmpty(testCase, ship, 'No hazard that affects the ship or deck crew is listed');
verifyTrue(testCase, all(arrayfun(@(h) strlength(string(h.mitigation)) > 0, ship)), 'A ship-affecting hazard has no mitigation');
end

function testShipHazardsResidualRiskLow(testCase)
H = need(testCase, 'hazards', 'no preliminary hazard list yet.');
ship = H([H.affects_ship]);
r = string(arrayfun(@(h) risk882(h.severity, h.probability), ship, 'UniformOutput', false));
% requirement: Low or better; catastrophic hazards at probability E are accepted
ok = r == "Low" | ([ship.severity] == 1 & [ship.probability] == 'E');
bad = string({ship(~ok).id}) + " (" + r(~ok) + ")";
verifyTrue(testCase, all(ok), "Residual risk above Low: " + strjoin(bad, ", "));
end

function v = need(testCase, field, what)
% Field of x2_systems_baseline.m, or Incomplete if it is not filled in yet.
S = x2_systems_baseline();
if ~isfield(S, field) || isempty(S.(field))
    assumeFail(testCase, sprintf('Incomplete: %s Add S.%s to x2_systems_baseline.m.', what, field));
end
v = S.(field);
end

function r = risk882(severity, probability)
% MIL-STD-882E risk assessment matrix (Table III): severity 1-4, probability A-E.
M = ["High"    "High"    "High"    "Serious" "Medium"
     "High"    "High"    "Serious" "Medium"  "Medium"
     "Serious" "Medium"  "Medium"  "Low"     "Low"
     "Medium"  "Low"     "Low"     "Low"     "Low"];
r = M(severity, double(char(probability)) - double('A') + 1);
end
