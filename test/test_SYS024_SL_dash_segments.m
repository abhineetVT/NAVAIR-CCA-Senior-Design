function tests = test_SYS024_SL_dash_segments
%TEST_SYS024_SL_DASH_SEGMENTS  SYS-024: Sea-level ingress/egress dash distance & thrust setting (strike). 50 nm at intermediate (max non-afterburning) thrust.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Two 50 nm sea-level dash segments flown at intermediate (dry) thrust in the strike mission file.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testTwoFiftyMileSeaLevelDashes(testCase)
J = x2Json();
seg = J.missions.carrier_strike.segments;
if ~iscell(seg), seg = num2cell(seg); end
isDash = cellfun(@(s) strcmp(s.type, 'dash') && s.alt_ft == 0, seg);
verifyEqual(testCase, nnz(isDash), 2, 'Strike mission needs two sea-level dash segments (ingress and egress)');
for s = seg(isDash)
    verifyEqual(testCase, s{1}.distance_nm, 50, 'Sea-level dash is not 50 nm');
    verifyEqual(testCase, s{1}.rating, 'max', 'Sea-level dash is not at intermediate (dry, "max") thrust');
end
end

function testDashesFlownWithoutAfterburner(testCase)
R = x2Result();
L = R.final_pass.mission.log;
dash = string({L.type}) == "dash";
verifyEqual(testCase, nnz(dash), 2);
verifyFalse(testCase, any([L(dash).used_ab]), 'A sea-level dash used afterburner in the sized mission');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
