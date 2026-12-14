function tests = test_SUB088_engine_removal
%TEST_SUB088_ENGINE_REMOVAL  SUB-088: Engine removal. Engine removal and installation aboard ship with existing carrier engine-handling equipment.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Engine removal path on the inboard profile.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testRemovalPath(testCase)
P = x2_propulsion_baseline();
verifySubstring(testCase, P.removal, 'rail', 'No engine removal path');
verifySubstring(testCase, P.removal, 'no wing or tail removal', 'Engine removal needs structure removed');
end

function testExistingHandlingEquipment(testCase)
e = need(testCase, 'x2_propulsion_baseline', 'removal_equipment', 'carrier engine-handling equipment not named yet.');
verifyNotEmpty(testCase, e);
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
