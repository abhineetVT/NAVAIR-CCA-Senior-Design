function tests = test_SUB030_single_point_refuel
%TEST_SUB030 SUB-030: single-point pressure refuel, full load in <= 15 min (TBR).
%   Computes the flow rate the receptacle must accept for the PSC tank
%   capacity. Incomplete until the receptacle rated flow is selected.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testRequiredFlowRate(tc)
    p = perf_PSC();
    gal = p.capacity / 6.7;   % JP-5 density per SUB-029 (6.7 lb/gal)
    req_gpm = gal / 15;
    fprintf('SUB-030: %.0f gal full load requires >= %.0f gal/min for 15 min.\n', gal, req_gpm);
    receptacle_gpm = NaN;   % set when the refuel receptacle is selected
    tc.assumeFalse(isnan(receptacle_gpm), 'TBR: refuel receptacle flow rating not selected yet.');
    tc.verifyGreaterThanOrEqual(receptacle_gpm, req_gpm);
end
