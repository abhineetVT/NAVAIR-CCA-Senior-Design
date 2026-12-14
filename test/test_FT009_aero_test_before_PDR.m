function tests = test_FT009_aero_test_before_PDR
%TEST_FT009_AERO_TEST_BEFORE_PDR  FT-009: Aerodynamic test before PDR. Wind-tunnel test of high-lift configuration (SUB-049) and inlet distortion (SUB-022) before PDR, to confirm the CLmax and inlet values used in sizing.
%   Verification method in requirements.slreqx: Test.
%   Verification criteria: Test listed in the T&E master plan with entry and exit criteria.
%   Aerodynamics (H. Tracy). Run with runtests("test").
%
%   Reads x2_te_plan.m; reports Incomplete until the plan block is filled in.
tests = functiontests(localfunctions);
end

function testListedInMasterPlan(testCase)
F = planBlock(testCase, {'entry', 'exit', 'items'});
verifyNotEmpty(testCase, F.entry, 'No entry criteria');
verifyNotEmpty(testCase, F.exit, 'No exit criteria');
missing = setdiff({'high-lift', 'inlet distortion'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testScheduledBeforePDR(testCase)
F = planBlock(testCase, {'milestone'});
verifyEqual(testCase, F.milestone, 'PDR');
end

function testTunnelConfirmsSizing(testCase)
F = planBlock(testCase, {'CLmax_takeoff', 'CLmax_landing', 'inlet_within_limits'});
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
S = R.out.aero_summary;
verifyGreaterThanOrEqual(testCase, F.CLmax_takeoff, S.CLmax_takeoff, 'Measured takeoff CLmax is below the sizing value');
verifyGreaterThanOrEqual(testCase, F.CLmax_landing, S.CLmax_landing, 'Measured landing CLmax is below the sizing value');
verifyTrue(testCase, F.inlet_within_limits, 'Inlet distortion outside engine limits (SUB-022)');
end

function F = planBlock(testCase, fields)
% FT-009 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft009') || ~all(isfield(P.ft009, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft009 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft009;
end
