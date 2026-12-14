function tests = test_SYS049_lost_link_behavior
%TEST_SYS049 SYS-049: on loss of all command links, start a pre-planned
%   contingency (continue / return to marshal / divert) within 30 s, never
%   enter the carrier control zone without a JPALS solution and recovery
%   clearance, and ditch clear of the ship if neither recovery nor divert.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testAllBranchesCovered(tc)
    L = fulmar_contingency_logic(); T = L.table;
    resp = lower(strjoin(T.response(strcmp(T.fault,'link')), ' | '));
    for b = {'continue','return to marshal','divert','ditch clear of the ship'}
        tc.verifySubstring(resp, b{1}, sprintf('Lost-link logic has no "%s" branch.', b{1}));
    end
end
function testStartsWithin30s(tc)
    L = fulmar_contingency_logic();
    tc.verifyLessThanOrEqual(L.linkLossDetect_s + L.decisionLatency_s, 30);
end
function testCarrierControlZoneRule(tc)
    L = fulmar_contingency_logic();
    tc.verifyTrue(all(ismember({'valid JPALS solution','recovery clearance'}, L.ccz_entry_requires)));
    T = L.table;
    tc.verifyTrue(any(contains(T.response, 'hold outside carrier control zone')));
end
function testDivertFuelAvailable(tc)
    % Divert/return-to-marshal is only credible if the reserve is untouched at
    % the trap: the 10-min loiter and two passes must be inside mission fuel.
    p = perf_PSC(); types = [p.log.type];
    tc.verifyTrue(any(types == "loiter") && nnz(types == "landing") >= 2);
    tc.verifyGreaterThan(p.reserve, 0);
end
