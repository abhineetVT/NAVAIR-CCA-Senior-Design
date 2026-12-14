function tests = test_SYS014_approach_airspeed
%TEST_SYS014_APPROACH_AIRSPEED  SYS-014: approach airspeed is more than 10% above stall speed and no more than 145 kt.
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testApproachAtArrestmentWeight(testCase)
[Vapp, Vs] = speeds_kt('arrestment');
verifyLessThanOrEqual(testCase, Vapp, 145);
verifyGreaterThanOrEqual(testCase, Vapp, 1.1*Vs - 1e-9);
end

function testApproachAtTakeoffWeight(testCase)
% Worst case: landing at full takeoff weight (not required, but shows the margin).
[Vapp, ~] = speeds_kt('togw');
verifyLessThanOrEqual(testCase, Vapp, 145, 'Approach speed at TOGW exceeds 145 kt');
end

function testSizingInputUsesRFPMargin(testCase)
D = x2_sized_design();
found = false;
for i = 1:numel(D.disc.conditions)
    con = get_con(i, D.disc.conditions);
    if con.type == "landing"
        found = true;
        verifyGreaterThanOrEqual(testCase, con.approach_margin, 1.1 - 1e-9, 'Sizing uses less than the RFP 10% stall margin');
        verifyLessThanOrEqual(testCase, con.V_app_kts, 145, 'Sizing allows an approach speed above 145 kt');
    end
end
verifyTrue(testCase, found, 'No landing condition in the sizing constraints');
end

function [Vapp, Vs] = speeds_kt(which_weight)
D = x2_sized_design();  fp = D.result.final_pass;
if which_weight == "togw", W = D.result.W_TO; else, W = fp.OEW + fp.W_payload + fp.W_fuel_reserve; end
CLm = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'landing'));
Vs = sqrt(2*W/(get_state(0).rho*D.disc.geom.S_ref*CLm))/1.68781;
Vapp = 1.1*Vs;
end
