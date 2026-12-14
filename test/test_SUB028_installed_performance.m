function tests = test_SUB028_installed_performance
%TEST_SUB028_INSTALLED_PERFORMANCE  SUB-028: Installed thrust and fuel flow. By PDR, mission analysis shall use installed thrust and TSFC (inlet recovery, bleed, power extraction and nozzle losses included), not uninstalled engine-deck values. CoDR sizing used uninstalled values.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Installation loss factors documented in the sizing JSON.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testInstallationLossesInSizingJson(testCase)
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
f = {'inlet_recovery', 'bleed_fraction', 'power_extraction_hp', 'nozzle_loss'};
missing = f(~isfield(J.propulsion, f));
if ~isempty(missing)
    assumeFail(testCase, ['Incomplete (due PDR): CoDR sizing used uninstalled F414 thrust and TSFC. Add propulsion.' ...
        strjoin(missing, ', propulsion.') ' to cca_requirements_x2.json and apply them in CcaProp.']);
end
verifyLessThan(testCase, J.propulsion.inlet_recovery, 1, 'Inlet recovery of 1 means no installation loss');
end
