function tests = test_SUB056_control_loop_margins
%TEST_SUB056_CONTROL_LOOP_MARGINS  SUB-056: flight-control loops with at least 6 dB gain margin and 45 deg phase margin.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testStabilityMargins(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'fcs') || ~isfield(B.fcs, 'gain_margin_dB')
    assumeFail(testCase, 'Incomplete: the control-law design (PDR) is not decided at CoDR. Add B.fcs.gain_margin_dB to x2_avionics_baseline.m with its source.');
end
verifyGreaterThanOrEqual(testCase, B.fcs.gain_margin_dB, 6);
verifyGreaterThanOrEqual(testCase, B.fcs.phase_margin_deg, 45);
end
