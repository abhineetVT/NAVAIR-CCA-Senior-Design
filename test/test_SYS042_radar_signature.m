function tests = test_SYS042_radar_signature
%TEST_SYS042_RADAR_SIGNATURE  SYS-042: Radar signature. Frontal-sector (+/-30 deg azimuth) median radar cross section, computed with the team geometric estimator (rcs_estimate.m) at 10 GHz, shall not exceed 1.5 m2.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: rcs_estimate.m polar for the PSC; frontal-sector median at most 1.5 m2.
%   Airframe & Survivability (H. Murugavel). Run with runtests("test").
%
%   Reads x2_rcs_results.csv written by rcs_calculation.m (10 GHz, VV, physical optics).
tests = functiontests(localfunctions);
end

function testFrontalMedianRCS(testCase)
T = readtable(proj_path('src', 'disciplines', 'survivability', 'rcs', 'x2_rcs_results.csv'));
az = mod(T.Azimuth_deg, 360);
frontal = (az <= 30 | az >= 330) & T.Elevation_deg == 0;
verifyGreaterThan(testCase, nnz(frontal), 10, 'Too few frontal-sector points in the RCS sweep');
sigma = median(T.RCS_m2(frontal));
verifyLessThanOrEqual(testCase, sigma, 1.5, sprintf('Frontal-sector median RCS %.2f m2 is above 1.5 m2', sigma));
end
