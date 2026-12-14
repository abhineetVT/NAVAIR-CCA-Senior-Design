function tests = test_SUB024_engine_face_line_of_sight
%TEST_SUB024_ENGINE_FACE_LINE_OF_SIGHT  SUB-024: Engine-face line of sight. No line of sight to the engine compressor face from the frontal sector (+/-30 deg azimuth, +/-15 deg elevation), using duct offset or a radar blocker.
%   Verification method in requirements.slreqx: Inspection, Analysis.
%   Verification criteria: Ray check through the duct on the OpenVSP model.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testFaceOffsetFromAperture(testCase)
% first-order check: looking straight down the duct, the engine face is fully
% offset from the inlet aperture (offset > lip half-width + face radius)
G = x2_vsp();
off = abs(G.Inlet.y - G.F414_envelope.y);
need_ = G.Inlet.w(1)/2 + G.F414_envelope.w(1)/2;
verifyGreaterThan(testCase, off, need_, sprintf('Duct offset %.2f ft is less than %.2f ft: engine face visible down the duct', off, need_));
end

function testRayCheckThroughDuct(testCase)
f = proj_path('src', 'disciplines', 'survivability', 'engine_face_los.csv');
if ~isfile(f)
    assumeFail(testCase, ['Incomplete: X2_V3.vsp3 has no duct interior, so the +/-30 deg azimuth, +/-15 deg elevation ray check cannot be run. ' ...
        'Model the duct, run the rays and save the hits as src/disciplines/survivability/engine_face_los.csv (columns az_deg, el_deg, hits_face).']);
end
R = readtable(f);
inside = abs(R.az_deg) <= 30 & abs(R.el_deg) <= 15;
verifyFalse(testCase, any(R.hits_face(inside) ~= 0), 'A ray in the frontal sector reaches the engine face');
end
