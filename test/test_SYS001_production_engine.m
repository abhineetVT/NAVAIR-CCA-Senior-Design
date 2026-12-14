function tests = test_SYS001_production_engine
%TEST_SYS001_PRODUCTION_ENGINE  SYS-001: Engine production/qualification status. Engine(s) shall be an existing, currently-in-production design.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Selected engine is in current production for a fielded DoD aircraft (all concepts: F414-GE-400 class).
%   Propulsion (A. Viselli). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSingleProductionEngine(testCase)
J = x2Json();
verifyEqual(testCase, J.propulsion.n_engines, 1, 'X2 is a single-engine design');
verifyEqual(testCase, J.propulsion.engine_mode, 'fixed', 'Sizing must use a fixed (existing) engine, not a rubber engine');
end

function testEngineNamed(testCase)
J = x2Json();
if ~isfield(J.propulsion, 'engine_name')
    assumeFail(testCase, 'Incomplete: add propulsion.engine_name (e.g. "F414-GE-400") to cca_requirements_x2.json so the selected engine is recorded with the sizing inputs.');
end
inProduction = {'F414-GE-400', 'F414-GE-402', 'F414-GE-100', 'F414-GE-39E'};
verifyTrue(testCase, any(strcmpi(J.propulsion.engine_name, inProduction)), ...
    sprintf('%s is not on the list of in-production F414 variants', J.propulsion.engine_name));
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
