function tests = test_SUB068_GPS_denied_navigation
%TEST_SUB068_GPS_DENIED_NAVIGATION  SUB-068: navigation in GPS-denied conditions, INS drift <= 1 nm/h (TBR) plus a non-GPS aiding source.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testInertialNavigationFitted(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.sensors, 'INS/GPS')));
end

function testDriftAndAiding(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'nav_drift_nm_per_hr')
    assumeFail(testCase, 'Incomplete: the INS grade and aiding source is not decided at CoDR. Add B.nav_drift_nm_per_hr to x2_avionics_baseline.m with its source.');
end
verifyLessThanOrEqual(testCase, B.nav_drift_nm_per_hr, 1);
verifyNotEmpty(testCase, B.nav_aiding);
end
