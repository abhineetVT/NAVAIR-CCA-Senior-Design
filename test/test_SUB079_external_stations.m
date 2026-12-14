function tests = test_SUB079_external_stations
%TEST_SUB079_EXTERNAL_STATIONS  SUB-079: External stations. At least two external stations, each rated at least 500 lb for 1,000 lb total, positioned inboard of any wing fold, for tanks, pods or additional stores.
%   Verification method in requirements.slreqx: Inspection, Analysis.
%   Verification criteria: Station locations and ratings on the three-view.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testTwoStationsOf500lb(testCase)
A = x2_airframe_baseline();
if isempty(A.external_stations)
    assumeFail(testCase, 'Incomplete: no external stations on the three-view yet. Add A.external_stations (station, rating_lb) to x2_airframe_baseline.m.');
end
r = [A.external_stations.rating_lb];
verifyGreaterThanOrEqual(testCase, numel(r), 2, 'Fewer than two external stations');
verifyGreaterThanOrEqual(testCase, min(r), 500, 'A station is rated below 500 lb');
verifyGreaterThanOrEqual(testCase, sum(r), 1000, 'External capacity below 1,000 lb');
end
