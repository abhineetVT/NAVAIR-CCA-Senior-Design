function tests = test_SUB082_edge_alignment
%TEST_SUB082_EDGE_ALIGNMENT  SUB-082: Planform edge alignment. Wing, tail, inlet-lip and major panel edges shall be aligned to no more than two sweep-angle families (leading and trailing), each within +/-1 deg.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Planform edge-angle check on X-2 (LE 36.3 deg family, CoDR slide 23, and its TE family).
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testWingLEMatchesCoDR(testCase)
W = edges('Wing');
verifyEqual(testCase, mean(W.le), 36.3, 'AbsTol', 0.5, sprintf('Wing LE sweep %.1f deg is not the CoDR 36.3 deg family', mean(W.le)));
end

function testStabilatorOnWingFamilies(testCase)
W = edges('Wing'); S = edges('Stabilator');
verifyLessThanOrEqual(testCase, max(abs(S.le - mean(W.le))), 1, sprintf( ...
    'Stabilator LE %.1f deg is not within 1 deg of the wing LE family %.1f deg', mean(S.le), mean(W.le)));
verifyLessThanOrEqual(testCase, max(abs(S.te - mean(W.te))), 1, sprintf( ...
    'Stabilator TE %.1f deg is not within 1 deg of the wing TE family %.1f deg', mean(S.te), mean(W.te)));
end

function testLERXOnWingFamilies(testCase)
W = edges('Wing'); X = edges('LERX');
off = X.le(abs(X.le - mean(W.le)) > 1);
verifyEmpty(testCase, off, sprintf('LERX leading edges at %s deg are off the %.1f deg family', mat2str(unique(round(off)), 3), mean(W.le)));
end

function E = edges(name)
% leading- and trailing-edge sweeps (deg) of each section of one surface in the
% OpenVSP model src/disciplines/geometry/openvsp_X2/X2_V3.vsp3
L = readlines(proj_path('src', 'disciplines', 'geometry', 'openvsp_X2', 'X2_V3.vsp3'));
geoms = {'Wing', 'LERX', 'Stabilator', 'Fin', 'Fuselage', 'Inlet', 'Nozzle', 'EngineFacePlug', 'F414_envelope', ...
         'MainStrut', 'MainWheel', 'NoseStrut', 'NoseWheel', 'WeaponsBay_4xSDBII'};   % component names in the file
cur = ''; le = []; te = [];
for k = 1:numel(L)
    t = regexp(L(k), '<Name>([^<]*)</Name>', 'tokens', 'once');
    if ~isempty(t) && any(strcmp(char(t), geoms)), cur = char(t); end
    if strcmp(cur, name)
        v = regexp(L(k), '<InLESweep Value="([^"]+)"', 'tokens', 'once');
        if ~isempty(v), le(end+1) = str2double(v); end %#ok<AGROW>
        v = regexp(L(k), '<InTESweep Value="([^"]+)"', 'tokens', 'once');
        if ~isempty(v), te(end+1) = str2double(v); end %#ok<AGROW>
    end
end
E = struct('le', le, 'te', te);
end
