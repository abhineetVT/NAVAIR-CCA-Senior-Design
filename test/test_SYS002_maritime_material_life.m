function tests = test_SYS002_maritime_material_life
%TEST_SYS002_MARITIME_MATERIAL_LIFE  SYS-002: Structural material qualified service life in a maritime environment. ≥10 years, with demonstrated resistance to moisture intrusion and salt spray.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Material allowables and ASTM B117 salt-fog / humidity data cited for every primary-structure material.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testCorrosionProtectionStated(testCase)
A = x2_airframe_baseline();
verifyNotEmpty(testCase, A.materials, 'No primary-structure materials recorded');
verifySubstring(testCase, lower(A.corrosion_protection), 'isolat', 'No galvanic isolation between carbon and aluminum');
end

function testSaltFogDataPerMaterial(testCase)
A = x2_airframe_baseline();
if ~isfield(A.materials, 'astm_b117') || any(arrayfun(@(m) isempty(m.astm_b117), A.materials))
    assumeFail(testCase, 'Incomplete: no ASTM B117 salt-fog / humidity data cited for each material. Add A.materials(k).astm_b117 to x2_airframe_baseline.m.');
end
verifyTrue(testCase, all(arrayfun(@(m) ~isempty(m.astm_b117), A.materials)));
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
