function tests = test_SUB032_fuel_tank_fire_protection
%TEST_SUB032_FUEL_TANK_FIRE_PROTECTION  SUB-032: Fuel tank fire protection. Fuel tanks adjacent to the engine, weapons bay or inlet ducts shall have ullage inerting by an onboard inert gas generation system (OBIGGS).
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Tank layout with protection method.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testTanksNextToEngineAreInerted(testCase)
A = x2_airframe_baseline();
adjacent = A.fuel_tanks(contains(A.fuel_tanks, {'saddle', 'dorsal'}));   % saddle tank wraps the engine; dorsal sits over the inlet ducts
verifyNotEmpty(testCase, adjacent, 'No tank listed next to the engine or inlets');
p = need(testCase, 'fuel_inerting', 'no inerting method for the tanks next to the engine and inlets yet.');
verifySubstring(testCase, upper(p), 'OBIGGS', 'Tank inerting is not OBIGGS');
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
