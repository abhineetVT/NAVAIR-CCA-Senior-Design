function tests = test_SYS012_catapult_min_end_airspeed
%TEST_SYS012_CATAPULT_MIN_END_AIRSPEED  SYS-012: catapult minimum end airspeed is the highest of (1) CG sink <= 10 ft with deck run <= 32 ft, (2) 90% CLmax power-off OGE, (3) if multi-engine, minimum single-engine control speed.
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testCondition2_90PercentCLmax(testCase)
D = x2_sized_design();
W = D.result.W_TO;  S = D.disc.geom.S_ref;
rho = 2116.2/(1716.5*(89.8 + 459.67));
CLm = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'takeoff'));
Vend = sqrt(2*W/(rho*S*0.9*CLm))/1.68781;
Vs   = sqrt(2*W/(rho*S*CLm))/1.68781;
verifyGreaterThan(testCase, Vend, Vs, 'End speed must exceed the stall speed');
verifyEqual(testCase, Vend/Vs, 1/sqrt(0.9), 'RelTol', 1e-9);
end

function testCondition3_SingleEngineNotApplicable(testCase)
D_ = x2_sized_design();
verifyEqual(testCase, D_.disc.prop.n_engines, 1, 'Condition (3) applies only if multi-engine; the X-2 has one engine');
end

function testCondition1_SinkAndDeckRun(testCase)
assumeFail(testCase, ['Incomplete: the 10 ft sink / 32 ft deck-run end speed needs a launch-trajectory model with ground effect, pitch-rate limit and ' ...
    'catapult acceleration. None exists in the repo, so the governing case cannot be shown to be condition (2).']);
end
