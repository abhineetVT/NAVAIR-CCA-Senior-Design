function tests = test_SUB002_structural_materials
%TEST_SUB002_STRUCTURAL_MATERIALS  SUB-002: Structural materials and corrosion protection. Primary structure shall use MMPDS-qualified metallics (e.g., 7075-T7351 aluminum, Ti-6Al-4V) and/or qualified carbon/epoxy composites, with galvanic isolation at every carbon-to-aluminum joint and salt-fog resistance shown per ASTM B117.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Verification criteria: Material callouts by component with corrosion-protection method.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testQualifiedMaterialFamilies(testCase)
A = x2_airframe_baseline();
ok = arrayfun(@(m) contains(m.material, {'Ti-6Al-4V', '7075', '2024', 'carbon-epoxy', 'IM7', 'BMI'}), A.materials);
verifyTrue(testCase, all(ok), ['Not an MMPDS metallic or qualified composite: ' strjoin({A.materials(~ok).material}, ', ')]);
end

function testGalvanicIsolationAtCarbonAluminumJoints(testCase)
A = x2_airframe_baseline();
p = lower(A.corrosion_protection);
verifyTrue(testCase, contains(p, 'aluminum') && contains(p, 'isolat'), 'No galvanic isolation stated for carbon-to-aluminum joints');
end

function testSaltFogPerASTMB117(testCase)
A = x2_airframe_baseline();
if ~isfield(A.materials, 'astm_b117') || any(arrayfun(@(m) isempty(m.astm_b117), A.materials))
    assumeFail(testCase, 'Incomplete: no ASTM B117 salt-fog data cited for each material. Add A.materials(k).astm_b117 to x2_airframe_baseline.m.');
end
verifyTrue(testCase, all(arrayfun(@(m) ~isempty(m.astm_b117), A.materials)));
end
