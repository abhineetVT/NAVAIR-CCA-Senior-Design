function tests = test_SYS057_air_wing_recovery
%TEST_SYS057 SYS-057: CASE I/II/III, marshal stack, wave-off and bolter handled;
%   fuel for the marshal loiter and two passes is carried in the mission.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testProceduresImplemented(tc)
    A = fulmar_autonomy_map();
    need = {'CASE I','CASE II','CASE III','marshal stack','wave-off','bolter'};
    tc.verifyTrue(all(ismember(need, A.carrierProcedures)));
end
function testMarshalAndPassFuel(tc)
    p = perf_PSC(); L = p.log; t = [L.type];
    iL = find(t == "loiter", 1);
    tc.verifyNotEmpty(iL, 'No marshal loiter segment.');
    tc.verifyGreaterThanOrEqual(L(iL).time_min, 10 - 1e-6);
    tc.verifyGreaterThanOrEqual(nnz(t == "landing"), 2, 'Fewer than two landing passes.');
end
