function tests = test_SUB045_tail_down_clearance
%TEST_SUB045_TAIL_DOWN_CLEARANCE  SUB-045: Tail-down clearance. Tail-down angle about the main wheels shall exceed the approach angle of attack plus 2 deg and the catapult rotation angle.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Side-view clearance check on X-2.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testTailDownAngle(testCase)
% angle about the main wheels to the lowest aft point (nozzle exit) on X2_V3.vsp3
G = x2_vsp();
x_aft = G.Nozzle.x + G.Nozzle.length;
z_aft = G.Nozzle.z - G.Nozzle.h(end)/2;
td = atand((z_aft - G.ground_z)/(x_aft - G.MainWheel.x));
aoa = need(testCase, 'x2_carrier_baseline', 'approach_aoa_deg', sprintf('no approach angle of attack or rotation angle yet (tail-down angle %.1f deg).', td));
rot = need(testCase, 'x2_carrier_baseline', 'rotation_deg', 'no catapult rotation angle yet.');
verifyGreaterThan(testCase, td, aoa + 2, sprintf('Tail-down %.1f deg not above approach AoA + 2', td));
verifyGreaterThan(testCase, td, rot, sprintf('Tail-down %.1f deg not above the rotation angle', td));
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
