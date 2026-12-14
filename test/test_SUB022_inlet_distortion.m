function tests = test_SUB022_inlet_distortion
%TEST_SUB022_INLET_DISTORTION  SUB-022: Inlet distortion. Total-pressure distortion at the engine face shall stay within the engine limits (SAE ARP1420 descriptors) across the flight envelope, including high angle of attack on approach and catapult launch.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Duct offset and diffuser angle within design guidance; CFD before PDR.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testDuctIsOffset(testCase)
G = x2_vsp();
L = G.F414_envelope.x - G.Inlet.x;
dy = hypot(G.Inlet.y - G.F414_envelope.y, G.Inlet.z - G.F414_envelope.z);
log(testCase, sprintf('Duct %.1f ft long, centreline offset %.2f ft (offset/length %.2f)', L, dy, dy/L));
verifyGreaterThan(testCase, L, 0, 'Engine face is ahead of the inlet lip');
verifyGreaterThan(testCase, dy, 0, 'Duct is straight');
end

function testDuctWithinDesignGuidance(testCase)
G = x2_vsp();
L = G.F414_envelope.x - G.Inlet.x;
dy = hypot(G.Inlet.y - G.F414_envelope.y, G.Inlet.z - G.F414_envelope.z);
g = need(testCase, 'x2_propulsion_baseline', 'inlet.guidance', sprintf('no duct design guidance chosen yet (offset/length = %.2f from X2_V3.vsp3); CFD before PDR.', dy/L));
verifyLessThanOrEqual(testCase, dy/L, g.offset_ratio_max, 'Duct offset/length above the design guidance');
end

function v = need(testCase, rec, path, what)
% Field of a design record (dotted path), or Incomplete if it is not set yet.
v = feval(rec);
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add %s.%s to %s.m.', what, upper(rec(4)), path, rec));
    end
    v = v.(parts{k});
end
end
