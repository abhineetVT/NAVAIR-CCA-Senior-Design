function tests = test_SUB058_glide_path_control
%TEST_SUB058_GLIDE_PATH_CONTROL  SUB-058: glide-path corrections by direct lift control or an integrated thrust/flap law, with a pitch-attitude change of 2 deg or less (TBR).
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testFlaperonsOnFbw(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.fcs.surfaces, 'flaperons')), 'Flaperons are not fly-by-wire surfaces (CoDR slide 34)');
end

function testFlaperonsGiveDirectLift(testCase)
% flaperons must change lift at constant AoA to correct the glide path
ac = cca_sc_inputs();
P = cca_mass_points(ac);
d_up = cca_aero_derivs(ac, P(4).x_cg, 0.15, 1.0, 0);
d_dn = cca_aero_derivs(ac, P(4).x_cg, 0.15, 1.0, ac.df_land);
verifyGreaterThan(testCase, d_dn.CL0 - d_up.CL0, 0);
end

function testPitchAttitudeChange(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'fcs') || ~isfield(B.fcs, 'glidepath_pitch_change_deg')
    assumeFail(testCase, 'Incomplete: the approach control law is PDR work. Add B.fcs.glidepath_pitch_change_deg to x2_avionics_baseline.m with its source.');
end
verifyLessThanOrEqual(testCase, B.fcs.glidepath_pitch_change_deg, 2);
end
