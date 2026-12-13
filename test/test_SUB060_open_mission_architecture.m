function tests = test_SUB060_open_mission_architecture
%TEST_SUB060_OPEN_MISSION_ARCHITECTURE  SUB-060: open mission-system architecture (OMS / SOSA-aligned).
%   Verification method in requirements.slreqx: Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testOpenArchitecture(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'open_architecture')
    assumeFail(testCase, 'Incomplete: the open-architecture standard is not decided at CoDR. Add B.open_architecture to x2_avionics_baseline.m with its source.');
end
verifyNotEmpty(testCase, B.open_architecture);
end
