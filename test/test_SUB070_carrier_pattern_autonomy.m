function tests = test_SUB070_carrier_pattern_autonomy
%TEST_SUB070 SUB-070: autonomy flies marshal, CASE I/II/III, wave-off and bolter.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testRecoveryPhaseFunctions(tc)
    A = fulmar_autonomy_map();
    r = A.autonomous.recover;
    for f = {'marshal stack','JPALS automatic landing','wave-off','bolter'}
        tc.verifyTrue(ismember(f{1}, r), sprintf('Recovery autonomy lacks %s.', f{1}));
    end
    tc.verifyTrue(any(contains(r, 'CASE I/II/III')));
end
