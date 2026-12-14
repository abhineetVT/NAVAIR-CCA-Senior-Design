function tests = test_SYS003_material_availability
%TEST_SYS003_MATERIAL_AVAILABILITY  SYS-003: Material production availability. All primary structural/system materials currently available in production quantities.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Every primary structural and system material has a named production source.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testEveryMaterialHasProductionSource(testCase)
A = x2_airframe_baseline();
if ~isfield(A.materials, 'production_source') || any(arrayfun(@(m) isempty(m.production_source), A.materials))
    assumeFail(testCase, 'Incomplete: no production source named for each material. Add A.materials(k).production_source to x2_airframe_baseline.m.');
end
verifyTrue(testCase, all(arrayfun(@(m) ~isempty(m.production_source), A.materials)));
end
