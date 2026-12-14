function tests = test_SYS004_subsystem_TRL
%TEST_SYS004_SUBSYSTEM_TRL  SYS-004: Subsystem technology readiness level (TRL). TRL ≥ 6 for all subsystems (incl. avionics, mission systems) at design freeze.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Verification criteria: TRL table for every subsystem in the MESM (SYS-051); no baseline item below TRL 6.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testEngineTRL(testCase)
S = x2_systems_baseline();
verifyGreaterThanOrEqual(testCase, S.trl.engine_control, 6, 'Engine TRL below 6');
end

function testEveryMESMBlockHasTRL(testCase)
A = x2_avionics_baseline();
S = x2_systems_baseline();
names = matlab.lang.makeValidName(strrep(A.mesm.block, ' ', '_'));
missing = names(~isfield(S.trl, names));
if ~isempty(missing)
    assumeFail(testCase, ['Incomplete: no TRL yet for MESM blocks: ' strjoin(missing, ', ') '. Add them to S.trl in x2_systems_baseline.m.']);
end
trl = cellfun(@(n) S.trl.(n), names);
verifyGreaterThanOrEqual(testCase, trl, 6*ones(size(trl)), ['Below TRL 6: ' strjoin(names(trl < 6), ', ')]);
end
