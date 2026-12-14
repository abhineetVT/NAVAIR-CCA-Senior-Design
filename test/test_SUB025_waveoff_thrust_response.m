function tests = test_SUB025_waveoff_thrust_response
%TEST_SUB025_WAVEOFF_THRUST_RESPONSE  SUB-025: Wave-off thrust response. Engine acceleration from approach power to intermediate thrust shall support a wave-off from V_app at the SYS-015 landing weight without touching the deck (time TBD).
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Wave-off trajectory using F414 spool-up data.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testSpoolUpWithinWaveoffTime(testCase)
% intermediate thrust available at approach speed and the SYS-015 landing weight, for the trajectory
[~, S, ~, CLland, fp] = design();
D = x2_sized_design();
W = fp.OEW + 0.5*fp.W_payload + fp.W_fuel_reserve;
V = 1.1*sqrt(2*W/(0.0023769*S*CLland))/1.68781;
TW = D.disc.prop.T_SL*D.disc.prop.thrust_lapse(get_state(0, V/661.47), "max")/W;
t = need(testCase, 'x2_propulsion_baseline', 'spool_up_s', sprintf('no F414 approach-to-intermediate spool-up time yet (V_app %.0f kt, intermediate T/W %.2f).', V, TW));
lim = need(testCase, 'x2_propulsion_baseline', 'waveoff_time_limit_s', 'wave-off time limit is still TBD in SUB-025.');
verifyLessThanOrEqual(testCase, t, lim, 'Spool-up slower than the wave-off limit');
end

function v = need(testCase, rec, path, what)
% Field of a design record (dotted path), or Incomplete if it is not set yet.
v = feval(rec);
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add %s.%s to %s.m.', what, upper(rec(4)), path, rec));
    end
    v = v.(parts{k});
end
end
function [W_TO, S, CLto, CLland, fp] = design()
% converged X-2 design (same source as the SYS-012/013 and SUB-018 tests)
D = x2_sized_design();
W_TO = D.result.W_TO;  S = D.disc.geom.S_ref;  fp = D.result.final_pass;
CLto = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'takeoff'));
CLland = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'landing'));
end
