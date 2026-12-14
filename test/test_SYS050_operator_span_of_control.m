function tests = test_SYS050_operator_span_of_control
%TEST_SYS050 SYS-050: one operator controls a 4-CCA package. Operator task
%   model (TBR allocations) checked against a utilization limit; the engage
%   window uses the actual sea-level dash time from the mission analysis.
%   Verification method in requirements.slreqx: see requirement.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
    tests = functiontests(localfunctions);
end
function testUtilizationPerPhase(tc)
    A = fulmar_autonomy_map(); T = A.tasks; p = perf_PSC();
    iD = find([p.log.type] == "dash", 1);
    T.window_s(strcmp(T.phase,'engage')) = 60 * p.log(iD).time_min;   % dash-in time
    for ph = unique(T.phase)'
        rows = strcmp(T.phase, ph{1}) | strcmp(T.phase, 'any');
        busy = sum(T.perCCA(rows) .* T.time_s(rows)) * A.nCCA;
        u = busy / min(T.window_s(rows));
        fprintf('SYS-050: %s utilization %.0f%% for %d CCAs.\n', ph{1}, 100*u, A.nCCA);
        tc.verifyLessThanOrEqual(u, A.maxUtilization, sprintf('%s workload too high.', ph{1}));
    end
end
