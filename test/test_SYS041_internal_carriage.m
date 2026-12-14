function tests = test_SYS041_internal_carriage
%TEST_SYS041_INTERNAL_CARRIAGE  SYS-041: Both design weapon loads (2x AIM-120D; 4x GBU-53/B) shall be carried in an internal weapons bay.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Bay drawing with both loads fitted, including clearances and launcher hardware (SUB-077).
%   Checks that the sizing input, the saved sizing run and the mass table all
%   carry the stores internally. Whether both loads physically fit the bay is
%   checked in test_SUB013_weapons_bay_capacity.
%   Airframe & Survivability (H. Murugavel). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSizingInputIsInternal(testCase)
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
verifyEqual(testCase, char(J.geometry.stores.configuration), 'internal', ...
    'cca_requirements_x2.json does not carry the stores internally');
end

function testSavedRunIsInternal(testCase)
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
verifyEqual(testCase, char(S.out.requirements.geometry.stores.configuration), 'internal', ...
    'The saved X2 sizing run was not made with internal carriage');
end

function testStoresInsideFuselage(testCase)
% every store sits on the fuselage centerline region, inside the body, with a
% packaging volume, and no pylon items exist in the mass table
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'), 'TextType', 'char');
st = startsWith(T.item, 'Store_');
verifyNotEmpty(testCase, find(st), 'No stores in the mass table');
verifyTrue(testCase, all(T.volume_ft3(st) > 0), 'A store has no packaging volume');
verifyTrue(testCase, all(abs(T.y_cg_ft(st)) < 3.0), 'A store is outboard of the fuselage (|y| >= 3 ft, X-2 body is 6 ft wide)');
verifyFalse(testCase, any(contains(lower(T.item), 'pylon')), 'Mass table contains pylons');
end
