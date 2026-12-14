function tests = test_SUB005_lost_link_failsafe
%TEST_SUB005 SUB-005: automatic return-to-marshal or safe-ditch with no deck
%   intervention.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testAutomaticResponses(tc)
    T = fulmar_contingency_logic().table;
    link = T(strcmp(T.fault, 'link'), :);
    tc.verifyFalse(any(link.needsOperator), 'Lost-link response requires operator input.');
    r = lower(strjoin(link.response, ' | '));
    tc.verifySubstring(r, 'return to marshal');
    tc.verifySubstring(r, 'ditch clear of the ship');
end
