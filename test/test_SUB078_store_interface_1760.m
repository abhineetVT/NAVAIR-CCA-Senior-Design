function tests = test_SUB078_store_interface_1760
%TEST_SUB078_STORE_INTERFACE_1760  SUB-078: MIL-STD-1760 aircraft/store electrical interface for both weapon types.
%   Verification method in requirements.slreqx: Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testStoreInterface(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'store_interface')
    assumeFail(testCase, 'Incomplete: the store electrical interface is not decided at CoDR. Add B.store_interface to x2_avionics_baseline.m with its source.');
end
verifyEqual(testCase, B.store_interface, 'MIL-STD-1760');
end
