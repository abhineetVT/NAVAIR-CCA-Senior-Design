function tests = test_SUB023_fod_steam_ingestion
%TEST_SUB023_FOD_STEAM_INGESTION  SUB-023: Foreign object and steam ingestion. Inlet placement shall limit foreign-object and catapult steam ingestion on deck: inlet lips at least 3 ft above the deck at static ground line, away from nose-gear spray.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Inlet height on the side view.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testInletLipAtLeast3ftAboveDeck(testCase)
[zlow, ~] = inletLip();
G = x2_vsp();
h = zlow - G.ground_z;
verifyGreaterThanOrEqual(testCase, h, 3, sprintf('Inlet lip %.2f ft above the deck', h));
end

function testInletsClearOfNoseWheel(testCase)
% side inlets: the inboard edge of each lip sits outboard of the nose tire track
[~, inl] = inletLip();
G = x2_vsp();
gap = abs(inl.y) - inl.w(1)/2 - (abs(G.NoseWheel.y) + G.NoseWheel.b);
verifyGreaterThan(testCase, gap, 0, 'Inlet is in line with the nose wheel spray');
verifyGreaterThan(testCase, inl.x, G.NoseWheel.x, 'Inlet is ahead of the nose wheel');
end

function [zlow, inl] = inletLip()
% lowest point of the inlet lip (first cross-section, with the -10 deg roll)
G = x2_vsp();  inl = G.Inlet;
r = deg2rad(inl.roll_deg);
zlow = inl.z - hypot(inl.h(1)/2*cos(r), inl.w(1)/2*sin(r));
end
