function tests = test_SYS039_IOC_capability
%TEST_SYS039_IOC_CAPABILITY  SYS-039: Initial operational capability (capability-based). IOC is declared when the first squadron is cleared to fly both the counter-air and strike missions from CVN-68 and CVN-78 class carriers, with NAVAIR flight clearance (SYS-038), carrier suitability testing (FT-004 to FT-006) complete, and deck and maintenance crews trained. Target year: 2035.
%   Verification method in requirements.slreqx: Demonstration, Inspection.
%   Verification criteria: Entry-into-service timeline showing each IOC condition met by 2035.
%   Flight Test (A. Osterhout). Run with runtests(proj_path("test")).
%   Design data: the EIS timeline in src/disciplines/subsystems/x2_te_plan.m (CoDR slide 41),
%   the FT-004 to FT-006 plan blocks and the airworthiness basis in x2_systems_baseline.m.
%   Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testIOCBy2035(testCase)
E = x2_te_plan().eis;
ioc = E(strcmp({E.milestone}, 'IOC'));
verifyNotEmpty(testCase, ioc, 'No IOC milestone on the EIS timeline');
verifyLessThanOrEqual(testCase, ioc.end_year, 2035, sprintf('IOC in %d, after 2035', ioc.end_year));
end

function testMilestonesInOrder(testCase)
% each milestone ends no later than the next one, so nothing sits after IOC
E = x2_te_plan().eis;
y = [E.end_year];
verifyTrue(testCase, all(diff(y) >= 0), 'EIS milestones are out of order');
verifyEqual(testCase, E(end).milestone, 'IOC', 'IOC is not the last milestone');
end

function testFlightTestAndClearanceBeforeIOC(testCase)
% carrier suitability testing (FT-004 to FT-006) sits in the flight-test phase,
% which must finish before certification and IOC; NAVAIR clearance is the SYS-038 basis
E = x2_te_plan().eis;
yr = @(m) E(strcmp({E.milestone}, m)).end_year;
verifyLessThan(testCase, yr('flight test'), yr('IOC'), 'Flight test does not finish before IOC');
verifyLessThan(testCase, yr('flight test'), yr('certification and first delivery (EIS)'), 'Certification before flight test ends');
S = x2_systems_baseline();
verifySubstring(testCase, S.airworthiness.flight_clearance, 'NAVAIR', 'No NAVAIR flight clearance basis (SYS-038)');
end

function testCarrierTestsPlannedOnBothClasses(testCase)
P = x2_te_plan();
missing = setdiff({'ft004', 'ft005', 'ft006'}, fieldnames(P));
if ~isempty(missing)
    assumeFail(testCase, ['Incomplete: carrier suitability tests not approved in x2_te_plan.m yet: P.' strjoin(missing, ', P.') '.']);
end
verifyEmpty(testCase, setdiff({'CVN-68', 'CVN-78'}, P.ft006.carriers), 'Shipboard trials do not cover both carrier classes');
verifyEmpty(testCase, setdiff({'C-13-2', 'Mk 7', 'EMALS', 'AAG'}, P.ft004.equipment), 'Shore tests do not cover both equipment sets');
end

function testCrewsTrainedBeforeIOC(testCase)
P = x2_te_plan();
if ~isfield(P, 'eis_training')
    assumeFail(testCase, 'Incomplete: deck and maintenance crew training is not on the EIS timeline yet. Add P.eis_training to x2_te_plan.m.');
end
E = P.eis;
ioc = E(strcmp({E.milestone}, 'IOC')).end_year;
verifyLessThanOrEqual(testCase, max([P.eis_training.deck_crew_year, P.eis_training.maintenance_crew_year]), ioc, ...
    'Crews trained after IOC');
end
