function tests = test_SUB069_contingency_management
%TEST_SUB069 SUB-069: engine, fuel, link, navigation and weapons-bay faults each
%   have a pre-planned response selected without operator input.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testEveryFaultClassCovered(tc)
    T = fulmar_contingency_logic().table;
    for f = {'engine','fuel','link','navigation','weapons-bay'}
        tc.verifyTrue(any(strcmp(T.fault, f{1})), sprintf('No response for %s faults.', f{1}));
    end
end
function testNoOperatorInputNeeded(tc)
    T = fulmar_contingency_logic().table;
    tc.verifyFalse(any(T.needsOperator));
end
