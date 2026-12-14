function tests = test_SUB071_software_assurance
%TEST_SUB071_SOFTWARE_ASSURANCE  SUB-071: flight- and safety-critical software to the highest MIL-HDBK-516D criticality (DO-178C Level A).
%   Verification method in requirements.slreqx: Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSafetyCriticalLevelA(testCase)
B = x2_avionics_baseline();
verifyEqual(testCase, B.sw.standard, 'DO-178C');
verifyEqual(testCase, B.sw.level_safety_critical, 'A');
verifyTrue(testCase, B.sw.partitioned, 'Flight control software is not partitioned (CoDR slide 27)');
end

function testFlyByWireIsSafetyCritical(testCase)
B = x2_avionics_baseline();
verifyEqual(testCase, B.mesm.class(strcmp(B.mesm.block, 'fly-by-wire')), {'safety critical'});
end

function testCostCarriesLevelA(testCase)
% the COCOMO II estimate must use the safety-critical effort multipliers
c = run_cocomo();
verifyEqual(testCase, c.RELY, 1.26, 'RELY must be rated very high for Level A software');
verifyGreaterThan(testCase, c.SW2, c.SW1);
end

function c = run_cocomo()
% runs src/disciplines/cost/softwareCostCOCOMO.m and returns what the test checks
softwareCostCOCOMO;
c.RELY = RELY; % effort multiplier, required reliability
c.SW1 = SW1; % $M, nominal effort multipliers
c.SW2 = SW2; % $M, safety-critical effort multipliers
end
