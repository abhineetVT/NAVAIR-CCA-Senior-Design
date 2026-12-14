function tests = test_SYS014_approach_speed
%TEST_SYS014_APPROACH_SPEED  SYS-014: Approach airspeed. >10% above stall speed, and <=145 kt.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: V_app = 1.10 x V_stall at the SYS-015 landing weight <= 145 kt (unit test in test/).
%   Carrier Suitability (A. Chatterjee). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testApproachSpeedAtLandingWeight(testCase)
R = x2Result();
J = x2Json();
W = sys015LandingWeight(R, J);
rho0 = 0.0023769;   % slug/ft^3, sea level
Vs = sqrt(2*W / (rho0 * R.geometry.S_ref * R.aero_summary.CLmax_landing)) / 1.68781;   % kt
V_app = 1.10 * Vs;
verifyLessThanOrEqual(testCase, V_app, 145, sprintf('V_app = %.1f kt at the SYS-015 landing weight of %.0f lb', V_app, W));
end

function testDesignWingLoadingInsideLandingCap(testCase)
% matching-diagram landing cap (145 kt, 1.1 V_stall); 0.05% is the sizing loop's own tolerance
R = x2Result();
WS = R.sizing.W_TO / R.geometry.S_ref;
verifyLessThanOrEqual(testCase, WS, 1.0005 * R.matching.WS_max_landing, 'Design W/S is over the 145 kt approach-speed cap');
end

function W = sys015LandingWeight(R, J)
% OEW + mission avionics + 50% of stores + 25% of maximum fuel + fuel for
% the 10 min loiter at 10,000 ft and the two landing attempts (SYS-015)
stores = J.geometry.stores.n_stores * J.weights.store_weight_each_lbf;
log_ = R.final_pass.mission.log;
types = string({log_.type});
fuelPattern = sum([log_(types == "loiter" | types == "landing").fuel_burn_lbf]);
W = R.final_pass.OEW + J.weights.fixed_payload_lbf + 0.5*stores ...
    + 0.25*R.geometry.fuel_capacity_lb + fuelPattern;
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
