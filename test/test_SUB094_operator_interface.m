function tests = test_SUB094_operator_interface
%TEST_SUB094 SUB-094: mission-level presentation with alerts by exception so one
%   operator supervises a 4-ship package.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testNoContinuousTasks(tc)
    A = fulmar_autonomy_map();
    tc.verifyTrue(all(A.tasks.time_s <= 60), 'A task requires continuous attention (> 60 s).');
end
function testAlertsByException(tc)
    A = fulmar_autonomy_map();
    tc.verifyTrue(any(contains(A.tasks.task, 'exception')));
    tc.verifyEmpty(A.operatorInputs.transit, 'Transit should need no operator input.');
end
