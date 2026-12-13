function tests = test_SUB062_avionics_growth_margin
%TEST_SUB062_AVIONICS_GROWTH_MARGIN  SUB-062: at least 15% growth margin on avionics weight, power, cooling and bus capacity.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testGrowthMargin(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'avionics_growth_margin')
    assumeFail(testCase, 'Incomplete: the avionics SWAP-C budget is not decided at CoDR. Add B.avionics_growth_margin to x2_avionics_baseline.m with its source. The 1,000 lb allowance is fully allocated in x2_mass_table.csv, so weight margin has to come from the item estimates.');
end
verifyGreaterThanOrEqual(testCase, B.avionics_growth_margin, 0.15);
end
