function tests = test_SUB027_engine_start
%TEST_SUB027_ENGINE_START  SUB-027: Engine start. Engine start on deck using an onboard starter (APU or jet fuel starter) or existing deck start equipment, with no aircraft-unique support equipment.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Start system named in the propulsion description.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testOnboardStarter(testCase)
P = x2_propulsion_baseline();
verifyTrue(testCase, contains(P.start_system, {'APU', 'starter'}), 'No onboard start system');
end
