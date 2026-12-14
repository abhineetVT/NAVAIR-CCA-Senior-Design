function tests = test_SUB013_weapons_bay_capacity
%TEST_SUB013_WEAPONS_BAY_CAPACITY  SUB-013: Internal bay accommodating either 2x AIM-120D (about 356 lb each) or 4x GBU-53/B (about 204 lb each, 70 x 7 in) with launcher hardware and clearances.
%   Verification method in requirements.slreqx: Inspection, Demonstration.
%   Verification criteria: Bay layout with both loads.
%   Checks the bay dimensions in cca_requirements_x2.json (the ones the sizing
%   code uses for bay weight) against each store's envelope plus a clearance.
%   Store dimensions:
%     GBU-53/B: 70 in long, 7 in diameter, wings folded (NAVAIR SDB II fact sheet).
%     AIM-120D: 143.9 in long, 7 in diameter (USAF AIM-120 fact sheet);
%               19.1 in clipped-fin span (AIM-120C/D); fins carried in an X,
%               so the square envelope is 19.1/sqrt(2) = 13.5 in.
%   Clearance: 1 in on every side and between stores (team assumption until a
%   rack and launcher are chosen; rack hardware itself is not modeled).
%   Airframe & Survivability (H. Murugavel). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testFourSDBIIFit(testCase)
% 2 long x 2 wide, as in x2_mass_table.csv (Store_SDBII_Fwd / _Aft)
s = sdb();
need = [2*s.len + 3*c(), 2*s.env + 3*c(), s.env + 2*c()];
checkFit(testCase, need, 'Four GBU-53/B (2 x 2)');
end

function testTwoAIM120DFit(testCase)
% side by side, full length
s = amraam();
need = [s.len + 2*c(), 2*s.env + 3*c(), s.env + 2*c()];
checkFit(testCase, need, 'Two AIM-120D (side by side)');
end

function testStoreWeightsMatchRequirement(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'), 'TextType', 'char');
W = sum(T.weight_lb(startsWith(T.item, 'Store_SDBII')));
verifyEqual(testCase, W, 4*204, 'AbsTol', 1, 'Strike stores in the mass table are not 4 x 204 lb');
end

% ---------------------------------------------------------------- helpers
function checkFit(testCase, need_in, what)
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
b = J.geometry.stores;
have_in = 12*[b.bay_length_ft, b.bay_width_ft, b.bay_depth_ft];
dims = {'length', 'width', 'depth'};
for k = 1:3
    verifyLessThanOrEqual(testCase, need_in(k), have_in(k), sprintf( ...
        '%s needs %.1f in of bay %s; bay has %.1f in', what, need_in(k), dims{k}, have_in(k)));
end
end

function s = sdb()
s.len = 70; s.env = 7; % in
end

function s = amraam()
s.len = 143.9; s.env = 19.1/sqrt(2); % in
end

function v = c()
v = 1; % in, clearance
end
