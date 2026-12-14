function tests = test_SYS040_unit_flyaway_cost
%TEST_SYS040_UNIT_FLYAWAY_COST  SYS-040: Unit recurring flyaway cost. Unit recurring flyaway cost for a 500-aircraft production run shall not exceed $30M (threshold), with the engine as government-furnished equipment (GFE) and excluded.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: DAPCA IV estimate with learning curve, stated in constant-year dollars, <= $30M.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
%
%   Design data: src/disciplines/subsystems/x2_systems_baseline.m. Items not yet
%   decided report Incomplete; a design that misses the requirement fails.
tests = functiontests(localfunctions);
end

function testUnitCostUnder30M(testCase)
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');  R = R.out;
We   = R.final_pass.OEW;                           % current sized empty weight
Wav  = R.requirements.weights.fixed_payload_lbf;   % 1,000 lb mission avionics
V    = 595;                                        % kt, Mach 0.90 sea-level dash (report III.H)
Q    = 500;  QD = 4;
% Engine is GFE and excluded: zero the DAPCA engine term by choosing inputs that make P_eng = 0.
TR0  = 2228/0.969;
UC = unitCostDAPCA(We, 0, 0, TR0, Wav, V, Q, QD);
% UC spreads RDT&E over the 500 aircraft, so it is an upper bound on recurring flyaway cost.
testCase.log(sprintf('X2 empty weight %.0f lb -> average unit cost incl. RDT&E, engine excluded: $%.1fM (FY2024)', We, UC));
verifyLessThanOrEqual(testCase, UC, 30, sprintf('Unit cost $%.1fM above the $30M threshold', UC));
end

function testCostRisesWithEmptyWeight(testCase)
% the cost model must respond to the sizing: +10% empty weight costs more
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');  R = R.out;
We = R.final_pass.OEW;  Wav = R.requirements.weights.fixed_payload_lbf;  TR0 = 2228/0.969;
UC1 = unitCostDAPCA(We,     0, 0, TR0, Wav, 595, 500, 4);
UC2 = unitCostDAPCA(1.1*We, 0, 0, TR0, Wav, 595, 500, 4);
verifyGreaterThan(testCase, UC2, UC1);
verifyLessThanOrEqual(testCase, UC2, 30, 'A 10% empty-weight growth would break the $30M threshold');
end
