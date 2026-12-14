function tests = test_SYS027_external_carriage
%TEST_SYS027_EXTERNAL_CARRIAGE  SYS-027: External store carriage capacity. ≥1,000 lb total; ≥400 lb per single station.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: External stations listed with rated loads (SUB-079).
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testExternalStationCapacity(testCase)
A = x2_airframe_baseline();
if isempty(A.external_stations)
    assumeFail(testCase, 'Incomplete: no external stations on the CAD yet. Add A.external_stations (station, rating_lb) to x2_airframe_baseline.m.');
end
r = [A.external_stations.rating_lb];
verifyGreaterThanOrEqual(testCase, sum(r), 1000, sprintf('External capacity %.0f lb below 1,000 lb', sum(r)));
verifyGreaterThanOrEqual(testCase, min(r), 400, 'A station is rated below 400 lb');
end
