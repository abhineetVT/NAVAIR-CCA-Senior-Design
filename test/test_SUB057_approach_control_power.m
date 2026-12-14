function tests = test_SUB057_approach_control_power
%TEST_SUB057_APPROACH_CONTROL_POWER  SUB-057: pitch and roll control power at V_app with 20% deflection in reserve (TBR).
%   Verification method in requirements.slreqx: Analysis, Test.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testControlPowerReserve(testCase)
assumeFail(testCase, ['Incomplete: control power is not part of the CoDR stability scope (CG shift and Dutch roll only). ' ...
    'The pre-CoDR run of the full stability code used 43% stabilator travel to trim the approach but more than 100% rudder in a 30 kt crosswind.']);
end
