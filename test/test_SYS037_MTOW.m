function tests = test_SYS037_MTOW
%TEST_SYS037_MTOW  SYS-037: Maximum takeoff gross weight. <=60,000 lb.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Converged TOGW of the heavier mission <= 60,000 lb.
%   Team Lead (C. Hughes). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testTakeoffWeightEveryMission(testCase)
% every saved X2 run (strike, and counter-air if present): the heavier one governs
d = dir(proj_path('src', 'sizing', 'results', '*X2*.mat'));
verifyNotEmpty(testCase, d, 'No X2 sizing results in src/sizing/results');
for k = 1:numel(d)
    S = load(fullfile(d(k).folder, d(k).name), 'out');
    verifyTrue(testCase, logical(S.out.sizing.converged), [d(k).name ': sizing did not converge']);
    verifyLessThanOrEqual(testCase, S.out.sizing.W_TO, 60000, [d(k).name ': takeoff weight above 60,000 lb']);
end
end
