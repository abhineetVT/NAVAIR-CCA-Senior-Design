function tests = test_SYS022_dash_30kft
%TEST_SYS022_DASH_30KFT  SYS-022: Dash speed at 30,000 ft (A2A). >= Mach 0.8. (Mach 0.95 desirable - MoM.)
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Thrust available >= drag at Mach 0.8, 30,000 ft, mid-mission weight (unit test in test/).
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testThrustCoversDragAtMach08(testCase)
[margin, D, T] = dashMargin(0.80, "ab");
verifyGreaterThanOrEqual(testCase, margin, 0, sprintf('Drag %.0f lbf exceeds available thrust %.0f lbf at M0.80, 30,000 ft', D, T));
end

function testObjectiveMach095(testCase)
margin = dashMargin(0.95, "ab");
if margin < 0
    log(testCase, sprintf('SYS-022 objective M0.95 not met: thrust short by %.0f lbf', -margin));
end
end

function [margin, D, T] = dashMargin(mach, rating)
% Thrust available minus drag at 30,000 ft, mid-mission weight, stores on.
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');  R = R.out;
disc = cca_disciplines(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json'), 15000, 60, 'carrier_strike');
disc.geom.S_ref = R.geometry.S_ref;
W = R.sizing.W_TO - 0.5*R.final_pass.W_fuel_burned;            % mid-mission weight
state = get_state(30000, mach);
con = struct('n_stores_present', disc.geom.n_stores, 'stores_present', true, 'rating', rating);
CL = W / (state.q * disc.geom.S_ref);
D = disc.aero.compute_CD_at(state, CL, con) * state.q * disc.geom.S_ref;
T = disc.prop.thrust_ratio(state, con) * disc.prop.T_SL;
margin = T - D;
end
