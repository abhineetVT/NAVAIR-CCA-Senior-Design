function tests = test_SYS058_crosswind_airwake_recovery
%TEST_SYS058_CROSSWIND_AIRWAKE_RECOVERY  SYS-058: approach and arrestment with a 15 kt crosswind (TBR) and ship airwake.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testCrosswindControlPower(testCase)
assumeFail(testCase, ['Incomplete: crosswind control power is not part of the CoDR stability scope (CG shift and Dutch roll only). ' ...
    'The pre-CoDR run of the full stability code needed more than 100% rudder travel to hold a 30 kt crosswind, so the fins and rudders need resizing at PDR.']);
end
