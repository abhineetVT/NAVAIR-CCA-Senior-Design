function tests = test_SYS047_level_of_autonomy
%TEST_SYS047 SYS-047: launch to recovery without continuous operator input;
%   operators task only at mission level (objectives, route, weapons
%   authorization, recovery clearance).
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testEveryPhaseAutonomous(tc)
    A = fulmar_autonomy_map();
    for ph = A.phases
        tc.verifyNotEmpty(A.autonomous.(ph{1}), sprintf('No autonomous functions in %s.', ph{1}));
    end
end
function testOperatorInputsMissionLevelOnly(tc)
    A = fulmar_autonomy_map();
    for ph = A.phases
        in = A.operatorInputs.(ph{1});
        tc.verifyTrue(all(ismember(in, A.missionLevelInputs)), sprintf('Non-mission-level input in %s.', ph{1}));
    end
end
function testWeaponsNeedHumanConsent(tc)
    A = fulmar_autonomy_map();
    tc.verifyTrue(ismember('weapons authorization', A.operatorInputs.engage));
end
