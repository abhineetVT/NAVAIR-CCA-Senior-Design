function tests = test_SYS025_SL_dash_speed
%TEST_SYS025_SL_DASH_SPEED  SYS-025: Sea-level dash speed (strike). >= Mach 0.8. (Mach 0.90 desirable - MoM.)
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Dry thrust >= drag at Mach 0.8, sea level, dash-start weight (unit test in test/).
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testDryThrustCoversDragAtMach08(testCase)
[margin, D, T] = slDashMargin(0.80);
verifyGreaterThanOrEqual(testCase, margin, 0, sprintf('Drag %.0f lbf exceeds dry thrust %.0f lbf at M0.80, sea level', D, T));
end

function testObjectiveMach090(testCase)
margin = slDashMargin(0.90);
if margin < 0
    log(testCase, sprintf('SYS-025 objective M0.90 not met: dry thrust short by %.0f lbf', -margin));
end
end

function [margin, D, T] = slDashMargin(mach)
% Dry (intermediate) thrust minus drag at sea level, at the weight the first dash starts at.
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');  R = R.out;
L = R.final_pass.mission.log;
k = find(string({L.type}) == "dash", 1);
W = L(k).W_start;
disc = cca_disciplines(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json'), 15000, 60, 'carrier_strike');
disc.geom.S_ref = R.geometry.S_ref;
state = get_state(0, mach);
con = struct('n_stores_present', L(k).n_stores_present, 'stores_present', L(k).n_stores_present > 0, 'rating', "max");
CL = W / (state.q * disc.geom.S_ref);
D = disc.aero.compute_CD_at(state, CL, con) * state.q * disc.geom.S_ref;
T = disc.prop.thrust_ratio(state, con) * disc.prop.T_SL;
margin = T - D;
end
