function tests = test_SUB083_apertures_antennas
%TEST_SUB083_APERTURES_ANTENNAS  SUB-083: Apertures and antennas. Antennas shall be conformal or internal, and bay doors and access panels shall have aligned or serrated edges.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Aperture list on the three-view.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testAntennasConformal(testCase)
A = x2_airframe_baseline();
verifyTrue(testCase, any(strcmp(A.antennas, {'conformal', 'internal'})), 'Antennas are not conformal or internal');
end

function testDoorAndPanelEdges(testCase)
e = need(testCase, 'door_edges', 'bay door and access panel edge treatment not on the three-view yet.');
verifyTrue(testCase, contains(e, {'serrat', 'align'}), 'Door and panel edges are neither serrated nor aligned');
end

function v = need(testCase, path, what)
% Field of x2_airframe_baseline.m (dotted path), or Incomplete if it is not set yet.
v = x2_airframe_baseline();
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add A.%s to x2_airframe_baseline.m.', what, path));
    end
    v = v.(parts{k});
end
end
