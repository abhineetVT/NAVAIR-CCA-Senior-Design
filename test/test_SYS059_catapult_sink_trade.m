function tests = test_SYS059_catapult_sink_trade
%TEST_SYS059_CATAPULT_SINK_TRADE  SYS-059: Unmanned catapult-sink trade. A trade study shall show the performance gained by relaxing the 10 ft catapult CG-sink limit of SYS-012 for an unmanned aircraft; the baseline design holds 10 ft unless the customer accepts the relaxation.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Carpet of takeoff weight / wing area vs allowed sink (10, 15, 20 ft) before PDR.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testSinkTradeCarpet(testCase)
f = dir(proj_path('studies', '**', '*sink*'));
if isempty(f)
    assumeFail(testCase, 'Incomplete (due PDR): no carpet of TOGW / wing area vs allowed catapult sink (10, 15, 20 ft) in studies/.');
end
verifyNotEmpty(testCase, f);
end
