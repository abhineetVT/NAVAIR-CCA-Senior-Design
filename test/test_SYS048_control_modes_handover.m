function tests = test_SYS048_control_modes_handover
%TEST_SYS048_CONTROL_MODES_HANDOVER  SYS-048: control from the MD-5 GCS, a crewed aircraft, or autonomously, with in-flight handover.
%   Verification method in requirements.slreqx: Demonstration.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testThreeControlModes(testCase)
B = x2_avionics_baseline();
verifyEqual(testCase, numel(B.controllers), 3);
verifyTrue(testCase, any(strcmp(B.datalinks, 'MD-5 C2')), 'No link to the MD-5 station');
verifyTrue(testCase, any(strcmp(B.datalinks, 'Link 16')), 'No link to the crewed lead');
verifyTrue(testCase, any(strcmp(B.mission_computer, 'autonomy')), 'No autonomy function in the mission computer');
end
