function tests = test_SYS056_deck_handling
%TEST_SYS056_DECK_HANDLING  SYS-056: Deck and hangar handling. The aircraft shall be towed, tied down, spotted, fueled, armed and (if a wing fold is fitted) folded using existing CVN support equipment (tow tractors and tow bars, tie-down chains, weapons loaders, single-point refuel), with a steerable nose gear for autonomous deck taxi under director control.
%   Verification method in requirements.slreqx: Inspection, Demonstration.
%   Verification criteria: Support-equipment compatibility list; tie-down and tow fittings on the three-view.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testTowedWithExistingEquipment(testCase)
C = x2_carrier_baseline();
verifyTrue(testCase, any(contains(C.support_equipment, 'tow')), 'No towing with existing equipment');
verifySubstring(testCase, C.deck_taxi, 'taxi', 'No deck taxi under director control');
end

function testFullSupportEquipmentList(testCase)
C = x2_carrier_baseline();
want = ["tow", "tie-down", "weapons loader", "refuel"];
miss = want(~arrayfun(@(w) any(contains(C.support_equipment, w)), want));
if ~isempty(miss)
    assumeFail(testCase, "Incomplete: support-equipment list lacks: " + strjoin(miss, ", ") + ". Add them to C.support_equipment in x2_carrier_baseline.m.");
end
end

function testSteerableNoseGear(testCase)
s = need(testCase, 'x2_carrier_baseline', 'nose_gear_steering', 'nose-gear steering not stated yet.');
verifySubstring(testCase, s, 'steer');
end

function v = need(testCase, rec, path, what)
% Field of a design record (dotted path), or Incomplete if it is not set yet.
v = feval(rec);
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add %s.%s to %s.m.', what, upper(rec(4)), path, rec));
    end
    v = v.(parts{k});
end
end
