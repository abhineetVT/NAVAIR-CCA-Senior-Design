function tests = test_FT010_signature_measurement
%TEST_FT010_SIGNATURE_MEASUREMENT  FT-010: Signature measurement. RCS measurement of a scale model or full-scale article to anchor the SYS-042 analysis before PDR.
%   Verification method in requirements.slreqx: Test.
%   Verification criteria: Test listed in the T&E master plan with entry and exit criteria.
%   Airframe & Survivability (H. Murugavel). Run with runtests("test").
%
%   Reads x2_te_plan.m; reports Incomplete until the plan block is filled in.
tests = functiontests(localfunctions);
end

function testListedInMasterPlan(testCase)
F = planBlock(testCase, {'entry', 'exit', 'items'});
verifyNotEmpty(testCase, F.entry, 'No entry criteria');
verifyNotEmpty(testCase, F.exit, 'No exit criteria');
missing = setdiff({'RCS measurement'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testEstimateReadyToAnchor(testCase)
[sigma, n] = frontalEstimate();
verifyGreaterThan(testCase, n, 10, 'Too few frontal-sector points in the RCS sweep');
log(testCase, sprintf('Estimated frontal-sector median RCS: %.2f m2', sigma));
end

function testScheduleAndFrequency(testCase)
F = planBlock(testCase, {'milestone', 'frequency_GHz'});
verifyEqual(testCase, F.milestone, 'PDR');
verifyEqual(testCase, F.frequency_GHz, 10, 'SYS-042 is defined at 10 GHz');
end

function testMeasurementMeetsLimit(testCase)
F = planBlock(testCase, {'measured_frontal_median_m2'});
verifyLessThanOrEqual(testCase, F.measured_frontal_median_m2, 1.5, 'Measured RCS is above the SYS-042 limit');
log(testCase, sprintf('Measured minus estimated: %.2f m2', F.measured_frontal_median_m2 - frontalEstimate()));
end

function F = planBlock(testCase, fields)
% FT-010 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft010') || ~all(isfield(P.ft010, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft010 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft010;
end

function [sigma, n] = frontalEstimate()
% same frontal sector as test_SYS042_radar_signature
T = readtable(proj_path('src', 'disciplines', 'survivability', 'rcs', 'x2_rcs_results.csv'));
az = mod(T.Azimuth_deg, 360);
frontal = (az <= 30 | az >= 330) & T.Elevation_deg == 0;
n = nnz(frontal);
sigma = median(T.RCS_m2(frontal));
end
