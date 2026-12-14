function tests = test_SYS025_sea_level_dash_speed
%TEST_SYS025_SEA_LEVEL_DASH_SPEED  SYS-025: sea-level dash speed of at least Mach 0.8 at intermediate (maximum non-afterburning) thrust; Mach 0.90 desirable (MoM).
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testThresholdMach08(testCase)
[T, D] = thrust_and_drag(0.8);
verifyGreaterThanOrEqual(testCase, T, D, sprintf('Dry thrust %.0f lbf is below drag %.0f lbf at Mach 0.8, sea level', T, D));
end

function testObjectiveMach090(testCase)
[T, D] = thrust_and_drag(0.9);
assumeTrue(testCase, T >= D, sprintf('Objective not met: dry thrust %.0f lbf < drag %.0f lbf at Mach 0.9', T, D));
verifyGreaterThanOrEqual(testCase, T, D);
end

function testMissionDashSegmentsAtLeastMach08(testCase)
D_ = x2_sized_design();
ms = D_.disc.missions;
isDash = arrayfun(@(s) strcmpi(string(s.type), "dash"), ms);
verifyTrue(testCase, any(isDash), 'No dash segment in the mission');
verifyGreaterThanOrEqual(testCase, min(arrayfun(@(s) s.mach, ms(isDash))), 0.8 - 1e-9, 'A mission dash segment is below Mach 0.8');
end

function testGeometryDashMachCoversMissionDash(testCase)
D = x2_sized_design();  ms = D.disc.missions;
isDash = arrayfun(@(s) strcmpi(string(s.type), "dash"), ms);
verifyGreaterThanOrEqual(testCase, D.disc.geom.dash_mach, max(arrayfun(@(s) s.mach, ms(isDash))) - 1e-9, ...
    'geom.dash_mach is slower than the fastest mission dash, so the Mdd check is not at the mission speed');
end

function [T, D] = thrust_and_drag(M)
Dd = x2_sized_design();  g = Dd.disc.geom;
st = get_state(0, M);
CL = Dd.result.W_TO/(st.q*g.S_ref);                           % TOGW, conservative
con = struct('stores_present', true, 'rating', "max");
D = Dd.disc.aero.compute_CD_at(st, CL, con)*st.q*g.S_ref;
T = Dd.disc.prop.thrust_ratio(st, con)*Dd.disc.prop.T_SL;
end
