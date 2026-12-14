function tests = test_SYS016_avionics_weight_A2A
%TEST_SYS016_AVIONICS_WEIGHT_A2A  SYS-016: 1,000 lb of mission avionics and sensors carried internally (air-to-air); vehicle-management computing is in the systems group.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testAvionicsWeight(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
W_av = sum(T.weight_lb(strcmp(T.group, 'Avionics')));
verifyEqual(testCase, W_av, 1000, 'AbsTol', 1, 'Avionics in the mass table do not add up to 1,000 lb');
end

function testSizingCarriesAvionics(testCase)
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
verifyEqual(testCase, J.weights.fixed_payload_lbf, 1000, 'Sizing code does not carry the 1,000 lb avionics payload');
end

function testCarriedInternally(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
av = strcmp(T.group, 'Avionics');
verifyTrue(testCase, all(T.volume_ft3(av) > 0), 'An avionics item has no internal volume in the OpenVSP layout');
end

function testVehicleManagementNotInAllowance(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyEqual(testCase, T.group(strcmp(T.item, 'SY_VMS_Autonomy')), {'Systems'}, 'Vehicle-management computers must be in the systems group');
end
