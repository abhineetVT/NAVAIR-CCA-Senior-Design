function tests = test_SUB055_FCC_redundancy
%TEST_SUB055_FCC_REDUNDANCY  SUB-055: flight-critical vehicle management at least dual-redundant with independent power and sensor paths; P(loss of control) <= 1e-6 per flight hour (TBR).
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testAtLeastDualRedundant(testCase)
B = x2_avionics_baseline();
verifyGreaterThanOrEqual(testCase, B.fcs.channels, 2);
end

function testIndependentPowerSources(testCase)
% generator, integrated power pack and batteries are separate sources (mass table, CoDR slide 35)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
src = {'SY_AMAD_Generator', 'SY_PowerPack', 'SY_Batteries'};
n = 0;
for k = 1:3
    n = n + any(strcmp(T.item, src{k}));
end
verifyGreaterThanOrEqual(testCase, n, 2);
end

function testLossOfControlProbability(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'fcs') || ~isfield(B.fcs, 'p_loss_per_fh')
    assumeFail(testCase, 'Incomplete: the reliability block diagram is not decided at CoDR. Add B.fcs.p_loss_per_fh to x2_avionics_baseline.m with its source.');
end
verifyLessThanOrEqual(testCase, B.fcs.p_loss_per_fh, 1e-6);
end
