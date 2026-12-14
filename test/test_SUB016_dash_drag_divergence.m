function tests = test_SUB016_dash_drag_divergence
%TEST_SUB016_DASH_DRAG_DIVERGENCE  SUB-016: sustains Mach 0.8 at 30,000 ft with drag-divergence Mach at 30,000 ft of at least 0.85.
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testMddAt30kftAtLeast085(testCase)
% Korn equation (Mason Eq. 7-4) at the 30 kft Mach 0.8 lift coefficient for TOGW (heaviest case).
D = x2_sized_design();  g = D.disc.geom;
st = get_state(30000, 0.8);
CL = (D.result.W_TO/g.S_ref)/st.q;
c = cosd(g.sweep_c4_deg);
Mdd = g.kappaA/c - g.tc_mean/c^2 - CL/(10*c^3);
verifyGreaterThanOrEqual(testCase, Mdd, 0.85, sprintf('Mdd %.3f at CL %.2f is below 0.85', Mdd, CL));
end

function testGeometryDashMarginFlag(testCase)
D_ = x2_sized_design();
g = D_.disc.geom;
verifyTrue(testCase, g.dash_feasible, sprintf('Mdd %.3f does not clear dash Mach %.2f by %.3f', g.Mdd, g.dash_mach, g.dash_margin_required));
end

function testNoWaveDragAtMach08(testCase)
D = x2_sized_design();  g = D.disc.geom;
st = get_state(30000, 0.8);
CL = (D.result.W_TO/g.S_ref)/st.q;
verifyEqual(testCase, D.disc.aero.wave_drag(st, CL), 0, 'Wave drag is not zero at Mach 0.8, 30 kft');
end
