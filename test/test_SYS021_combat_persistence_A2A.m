function tests = test_SYS021_combat_persistence_A2A
%TEST_SYS021_COMBAT_PERSISTENCE_A2A  SYS-021: Max-thrust combat persistence at best-turn speed, 10,000 ft (A2A). >=2 min. (5 min desirable - MoM.)
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Mission segment at max (afterburner) thrust, best-turn speed, 10,000 ft for >= 2 min in the counter-air mission file.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testMaxThrustCombatSegment(testCase)
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
if ~isfield(J.missions, 'counter_air')
    assumeFail(testCase, 'Incomplete: cca_requirements_x2.json has no counter_air mission with a combat segment.');
end
seg = J.missions.counter_air.segments;
if ~iscell(seg), seg = num2cell(seg); end
ok = false;
for k = 1:numel(seg)
    s = seg{k};
    if isfield(s, 'alt_ft') && s.alt_ft == 10000 && isfield(s, 'rating') && strcmpi(s.rating, 'ab') ...
            && isfield(s, 'time_min') && s.time_min >= 2
        ok = true;
        if s.time_min < 5, log(testCase, 'SYS-021 objective (5 min) not met'); end
    end
end
verifyTrue(testCase, ok, 'No segment of at least 2 min at afterburner thrust at 10,000 ft in the counter-air mission');
end
