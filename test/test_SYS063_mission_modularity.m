function tests = test_SYS063_mission_modularity
%TEST_SYS063_MISSION_MODULARITY  SYS-063: payload-swap mission kits, each flying a 500 nm radius, at least 2 kits (A2A, strike).
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testBothKitsCloseAt500nm(testCase)
v = run_payload_trade();
verifyTrue(testCase, isfinite(v.W_thr) && v.W_thr > 0, 'Strike kit does not close at 500 nm');
verifyTrue(testCase, isfinite(v.W_swp) && v.W_swp > 0, 'EW kit does not close at 500 nm');
end

function testEwKitFitsStrikeAirframe(testCase)
% a kit swap needs no structural change: the EW kit must not need a heavier aircraft than the strike kit
v = run_payload_trade();
verifyLessThanOrEqual(testCase, v.W_swp, v.W_thr);
end

function v = run_payload_trade()
% runs studies/trade_payload.m and returns the two kit weights
set(0, 'DefaultFigureVisible', 'off');
trade_payload;
close all;
set(0, 'DefaultFigureVisible', 'on');
v.W_thr = W_thr; % lb, TOGW with the strike kit, 500 nm
v.W_swp = W_swp; % lb, TOGW with the EW kit in place of the bombs, 500 nm
end
