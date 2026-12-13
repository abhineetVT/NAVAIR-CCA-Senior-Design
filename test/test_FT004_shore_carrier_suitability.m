function tests = test_FT004_shore_carrier_suitability
%TEST_FT004_SHORE_CARRIER_SUITABILITY  FT-004: Shore-based carrier suitability. Catapult launches and arrested landings at shore-based facilities (e.g., NAS Patuxent River, JB McGuire-Dix-Lakehurst) across launch weight and wind over deck, on both C-13-2/Mk 7 and EMALS/AAG equipment.
%   Verification method in requirements.slreqx: Test.
%   Verification criteria: Test listed in the T&E master plan with entry and exit criteria.
%   Flight Test (A. Osterhout). Run with runtests("test").
%
%   Reads x2_te_plan.m; reports Incomplete until the plan block is filled in.
tests = functiontests(localfunctions);
end

function testListedInMasterPlan(testCase)
F = planBlock(testCase, {'entry', 'exit', 'items'});
verifyNotEmpty(testCase, F.entry, 'No entry criteria');
verifyNotEmpty(testCase, F.exit, 'No exit criteria');
missing = setdiff({'catapult launch', 'arrested landing'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testLaunchCoversSizedAircraft(testCase)
F = planBlock(testCase, {'max_launch_weight_lb', 'ambient_degF', 'min_wod_kt'});
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
verifyGreaterThanOrEqual(testCase, F.max_launch_weight_lb, R.out.sizing.W_TO, 'Test weights stop short of the sized takeoff weight');
verifyGreaterThanOrEqual(testCase, F.ambient_degF, 89.8, 'SYS-011 hot day not covered');
verifyLessThanOrEqual(testCase, F.min_wod_kt, 0, 'SYS-028 zero wind over deck not covered');
end

function testRecoveryCoversApproachSpeed(testCase)
F = planBlock(testCase, {'recovery_wod_kt', 'max_approach_kt', 'max_engaging_kt'});
% approach speed at landing weight from the stability analysis
ac = cca_sc_inputs();
M = cca_mass_points(ac);
V = cca_approach_speed(ac, M(4).W, ac.rho_sl, M(4).x_cg) / ac.kt;
verifyGreaterThanOrEqual(testCase, F.max_approach_kt, V, sprintf('Test speeds stop short of V_app %.0f kt', V));
verifyGreaterThanOrEqual(testCase, F.max_engaging_kt, 1.05*V, 'SYS-013 engaging speed not covered');
verifyLessThanOrEqual(testCase, F.recovery_wod_kt, 15, 'SYS-029 wind over deck not covered');
end

function testBothEquipmentSets(testCase)
F = planBlock(testCase, {'equipment'});
missing = setdiff({'C-13-2', 'Mk 7', 'EMALS', 'AAG'}, F.equipment);
verifyEmpty(testCase, missing, sprintf('Equipment not tested: %s', strjoin(missing, ', ')));
end

function F = planBlock(testCase, fields)
% FT-004 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft004') || ~all(isfield(P.ft004, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft004 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft004;
end
