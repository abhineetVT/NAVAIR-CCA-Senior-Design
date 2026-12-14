function tests = test_SYS018_avionics_weight_strike
%TEST_SYS018_AVIONICS_WEIGHT_STRIKE  SYS-018: 1,000 lb of mission avionics and sensors carried internally (strike), common with SYS-016.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testAvionicsWeight(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
W_av = sum(T.weight_lb(strcmp(T.group, 'Avionics')));
verifyEqual(testCase, W_av, 1000, 'AbsTol', 1);
end

function testStrikeTakeoffWeightIncludesAvionics(testCase)
% the strike takeoff point of the CG analysis carries the avionics and the 4 SDB-II
ac = cca_sc_inputs();
P = cca_mass_points(ac);
verifyEqual(testCase, P(1).W, 17218, 'AbsTol', 1, 'Takeoff weight differs from CoDR slide 50');
end

function testCarriedInternally(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyTrue(testCase, all(T.volume_ft3(strcmp(T.group, 'Avionics')) > 0));
end
