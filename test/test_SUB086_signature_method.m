function tests = test_SUB086_signature_method
%TEST_SUB086_SIGNATURE_METHOD  SUB-086: Signature evaluation method. All concepts and the X-47B comparator shall be evaluated with the same RCS tool, frequency, polarization and azimuth sweep.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: rcs_estimate.m settings recorded with results.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testSameSweepForAllConcepts(testCase)
f = @(c) readtable(proj_path('src', 'disciplines', 'survivability', 'rcs', [c '_rcs_results.csv']));
X1 = f('x1'); X2 = f('x2'); X3 = f('x3');
verifyEqual(testCase, X2.Azimuth_deg, X1.Azimuth_deg, 'X1 and X2 use different azimuth sweeps');
verifyEqual(testCase, X3.Azimuth_deg, X1.Azimuth_deg, 'X1 and X3 use different azimuth sweeps');
verifyEqual(testCase, [X1.Elevation_deg; X2.Elevation_deg; X3.Elevation_deg], zeros(3*height(X1), 1), 'Not all at 0 deg elevation');
end

function testX47BComparatorEvaluated(testCase)
c = proj_path('src', 'disciplines', 'survivability', 'rcs', 'x47b_rcs_results.csv');
if ~isfile(c)
    assumeFail(testCase, 'Incomplete: X-47B comparator not run through the same RCS tool yet. Add src/disciplines/survivability/rcs/x47b_rcs_results.csv.');
end
X = readtable(c);
X2 = readtable(proj_path('src', 'disciplines', 'survivability', 'rcs', 'x2_rcs_results.csv'));
verifyEqual(testCase, X.Azimuth_deg, X2.Azimuth_deg, 'X-47B uses a different azimuth sweep');
end

function testToolSettingsRecorded(testCase)
s = proj_path('src', 'disciplines', 'survivability', 'rcs', 'rcs_settings.json');
if ~isfile(s)
    assumeFail(testCase, 'Incomplete: RCS tool, frequency and polarization not recorded with the results. Add src/disciplines/survivability/rcs/rcs_settings.json.');
end
S = jsondecode(fileread(s));
verifyTrue(testCase, all(isfield(S, {'tool', 'frequency_GHz', 'polarization'})), 'Settings file misses tool, frequency or polarization');
end
