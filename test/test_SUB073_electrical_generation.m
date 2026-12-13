function tests = test_SUB073_electrical_generation
%TEST_SUB073_ELECTRICAL_GENERATION  SUB-073: generator capacity covers peak load with at least 25% margin, power quality per MIL-STD-704F.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testGeneratorFitted(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyTrue(testCase, any(strcmp(T.item, 'SY_AMAD_Generator')), 'No AMAD generator (CoDR slide 35 item 15)');
end

function testGeneratorMargin(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'generator_margin')
    assumeFail(testCase, 'Incomplete: the electrical load analysis is not decided at CoDR. Add B.generator_margin to x2_avionics_baseline.m with its source.');
end
verifyGreaterThanOrEqual(testCase, B.generator_margin, 0.25);
end
