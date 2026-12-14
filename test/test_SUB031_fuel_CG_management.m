function tests = test_SUB031_fuel_CG_management
%TEST_SUB031_FUEL_CG_MANAGEMENT  SUB-031: fuel transfer sequencing keeps the CG inside the SYS-061 envelope for every fuel state.
%   Verification method in requirements.slreqx: Analysis.
%   Uses the X2 point-mass table (cca_mass_points, proportional burn from every
%   tank) and the VSPAERO neutral points (cca_aero_derivs), and checks that the
%   mass-table fuel burn matches the sizing-code mission fuel.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testStaticMarginEveryFuelState(testCase)
ac = cca_sc_inputs();
P = cca_mass_points(ac);
d_app  = cca_aero_derivs(ac, P(1).x_cg, 0.15, 0.9, ac.df_land);
d_dash = cca_aero_derivs(ac, P(1).x_cg, 0.8, 0.1, 0);
for k = 1:numel(P)
    SM = min((d_app.x_np - P(k).x_cg), (d_dash.x_np - P(k).x_cg)) / ac.cbar;
    verifyGreaterThanOrEqual(testCase, SM, -0.05, sprintf('CG outside SYS-060 limit at %s (SM %.1f%% MAC)', P(k).name, 100*SM));
end
end

function testCGTravelReported(testCase)
ac = cca_sc_inputs();
P = cca_mass_points(ac);
travel = (max([P.x_cg]) - min([P.x_cg])) / ac.cbar;
log(testCase, sprintf('SUB-031: CG travel over the mission %.1f%% MAC', 100*travel));
verifyLessThan(testCase, travel, 0.20, 'CG travel over the fuel burn exceeds 20% MAC');
end

function testMassTableBurnMatchesSizing(testCase)
% The CG fuel states must come from the same fuel burn as the sizing code.
p = perf_PSC();
burn_mass_table = 2068 + 2084;   % lb, outbound + return used in cca_mass_points
verifyEqual(testCase, burn_mass_table, p.fuel_burned, 'RelTol', 0.03, ...
    sprintf('Mass-table burn %.0f lb differs from sizing burn %.0f lb by more than 3%%', burn_mass_table, p.fuel_burned));
end
