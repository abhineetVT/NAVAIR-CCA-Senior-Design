function tests = test_SYS009_reserved_SWAPC_MD5
%TEST_SYS009_RESERVED_SWAPC_MD5  SYS-009: reserved weight, power, volume and cooling for the MD-5 GCS and deck-handling interfaces as a named line item.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testMD5InterfaceInBaseline(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.datalinks, 'MD-5 C2')), 'No MD-5 C2 link in the baseline (CoDR slide 34)');
end

function testReservedSwapcLineItem(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'swapc_reserve_md5')
    assumeFail(testCase, 'Incomplete: the SWAP-C line item for the MD-5 and deck-handling interfaces is not decided at CoDR. Add B.swapc_reserve_md5 to x2_avionics_baseline.m with its source.');
end
verifyNotEmpty(testCase, B.swapc_reserve_md5);
end
