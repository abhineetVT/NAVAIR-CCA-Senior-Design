function tests = test_SYS051_MESM
%TEST_SYS051_MESM  SYS-051: Mission Essential Subsystem Matrix. Every subsystem shall be classified in a MESM as mission critical, mission essential, non-mission essential and/or safety critical, and the classification shall set its redundancy level (SUB-055) and software criticality (SUB-071).
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: MESM table covers every SUB container; each safety-critical item traces to a redundancy requirement.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testClassesAreMESMCategories(testCase)
A = x2_avionics_baseline();
allowed = {'mission critical', 'mission essential', 'non-mission essential', 'safety critical'};
verifyNotEmpty(testCase, A.mesm.block, 'No MESM recorded');
verifyTrue(testCase, all(ismember(A.mesm.class, allowed)), 'A block has a class outside the four MESM categories');
end

function testSafetyCriticalItemsRedundant(testCase)
A = x2_avionics_baseline();
crit = A.mesm.block(strcmp(A.mesm.class, 'safety critical'));
if ismember('fly-by-wire', crit)
    verifyGreaterThanOrEqual(testCase, A.fcs.channels, 2, 'Safety-critical fly-by-wire is not redundant (SUB-055)');
end
if ismember('engine control', crit)
    S = x2_systems_baseline();
    if ~isfield(S, 'fmea') || ~any(contains(lower(string({S.fmea.item})), 'engine control'))
        assumeFail(testCase, 'Incomplete: engine control is safety critical but its redundancy is not recorded. Add it to S.fmea in x2_systems_baseline.m.');
    end
end
end

function testCoversEverySubsystemGroup(testCase)
% every system that can be classified must appear in the MESM (SUB 01-14 containers)
A = x2_avionics_baseline();
groups = ["engine control", "fuel", "landing gear", "fly-by-wire", "navigation", "datalinks", ...
          "mission computer", "electrical power", "weapons bay", "sensors"];
have = arrayfun(@(g) any(contains(lower(string(A.mesm.block)), extractBefore(g + " ", " "))), groups);
verifyTrue(testCase, all(have), "MESM does not classify: " + strjoin(groups(~have), ", "));
end
