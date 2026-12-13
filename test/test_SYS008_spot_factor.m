function tests = test_SYS008_spot_factor
%TEST_SYS008_SPOT_FACTOR  SYS-008: Stowed (wings-folded) planform spot factor. <= 0.8, where spot factor is measured relative to the F/A-18E/F Super Hornet reference planform per RFP 3.3.b.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Folded span x overall length / F/A-18E/F reference footprint <= 0.80 (unit test in test/).
%   Carrier Suitability (A. Chatterjee). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSavedSpotFactor(testCase)
R = x2Result();
verifyLessThanOrEqual(testCase, R.geometry.spot_factor, 0.80, 'Stowed spot factor above 0.80');
if R.geometry.spot_factor > 0.75
    log(testCase, sprintf('SYS-008 objective 0.75 not met: spot factor %.3f', R.geometry.spot_factor));
end
end

function testSpotFactorFromDimensions(testCase)
% folded span x overall length / F/A-18E/F reference footprint
R = x2Result();
J = x2Json();
L = J.geometry.overall_length_ft;
sf = R.geometry.b * J.geometry.fold_fraction * L / J.geometry.spot_reference_area_ft2;
verifyEqual(testCase, sf, R.geometry.spot_factor, 'AbsTol', 1e-3, 'Saved spot factor does not match span x length / reference');
verifyLessThanOrEqual(testCase, sf, 0.80);
end

function testGateRejectsOversizedDesign(testCase)
% spot_factor_check must stop (not resize) a design over the limit
txt = fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json'));
txt = regexprep(txt, '("spot_factor_max"\s*:\s*)[0-9.eE+-]+', '$1 0.05');
testCase.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
fid = fopen('x2_tight_spot.json', 'w'); fprintf(fid, '%s', txt); fclose(fid);
disc = cca_disciplines('x2_tight_spot.json', 15000, 60, 'carrier_strike');
R = x2Result();
disc.geom.S_ref = R.geometry.S_ref;
verifyError(testCase, @() spot_factor_check(disc.geom), 'spot_factor_check:Infeasible');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
