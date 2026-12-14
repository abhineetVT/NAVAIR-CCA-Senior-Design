function P = x2_te_plan()
%X2_TE_PLAN  Test and evaluation master plan of X2 (Fulmar). The
%   test_FT*.m files read this struct.
%
%   Same rule as x2_avionics_baseline.m: only what the team has decided is
%   set here. The team has not yet approved entry and exit criteria, so the
%   lines below are commented DRAFTS written with an AI assistant. The owner
%   of each test edits and uncomments its block; until then the tests report
%   Incomplete.
%
%   Results, added only when real data exists:
%     P.ft009.CLmax_takeoff, P.ft009.CLmax_landing, P.ft009.inlet_within_limits,
%     P.ft010.measured_frontal_median_m2

P = struct();

%% Entry-into-service timeline (CoDR slide 41, Flight Test (A. Osterhout))
% Decided at CoDR. end_year is the last year of the milestone.
P.eis = struct( ...
    'milestone', {'ATP and detailed design', 'prototype delivered', 'ground test', 'flight test', 'LRIP start', ...
                  'certification and first delivery (EIS)', 'IOC'}, ...
    'end_year',  {2026, 2028, 2029, 2032, 2033, 2034, 2035});
P.eis_program = struct('test_aircraft', 6, 'flight_hours', 4000, 'basis', 'F/A-18E/F test program');   % slide 41
% Not on the CoDR timeline yet (SYS-039 test reports Incomplete):
% P.eis_training = struct('deck_crew_year', ..., 'maintenance_crew_year', ...);   % crews trained before IOC

%% FT-001: Ground-test prerequisites to first flight (Flight Test (A. Osterhout))
% P.ft001.entry = 'Test article conforms to drawings; loads, sink speed and EMI procedures approved';
% P.ft001.exit  = 'All ground tests passed with no open safety-critical deficiency; reports signed';
% P.ft001.items = {'static limit load', 'gear drop', 'hook static', 'hook fatigue', 'engine ground run', 'iron bird', 'EMI/EMC'};
% P.ft001.static_nz_g = 5.0;
% P.ft001.drop_sink_fps = 22;
% P.ft001.hook_load_lbf = 200000;

%% FT-002: Flight-test instrumentation (Flight Test (A. Osterhout))
% P.ft002.entry = 'Instrumentation list and calibration procedures released';
% P.ft002.exit  = 'Every channel calibrated and verified end to end at the ground station';
% P.ft002.items = {'air data', 'inertial state', 'control surfaces', 'structural loads', 'gear and hook loads', 'engine', 'telemetry'};
% P.ft002.in_mission_allocation = false;

%% FT-003: Land-based envelope expansion (Flight Test (A. Osterhout))
% P.ft003.entry = 'FT-001 and FT-002 complete; flight clearance issued; FT-008 system checked';
% P.ft003.exit  = 'Envelope cleared to all planned points; safe separation shown';
% P.ft003.items = {'dash at 30,000 ft', 'dash at sea level', 'load factor', 'weapons separation'};
% P.ft003.dash_mach_30k = 0.8;
% P.ft003.dash_mach_sl = 0.8;
% P.ft003.max_nz_g = 5.0;

%% FT-004: Shore-based carrier suitability (Flight Test (A. Osterhout))
% P.ft004.entry = 'Approach and launch speeds cleared on land; hook and gear loads instrumented';
% P.ft004.exit  = 'Launch and recovery bulletins supported on both equipment sets';
% P.ft004.items = {'catapult launch', 'arrested landing'};
% P.ft004.max_launch_weight_lb = 18200;
% P.ft004.ambient_degF = 89.8;
% P.ft004.min_wod_kt = 0;
% P.ft004.recovery_wod_kt = 15;
% P.ft004.max_approach_kt = 145;
% P.ft004.max_engaging_kt = 153;
% P.ft004.equipment = {'C-13-2','Mk 7','EMALS','AAG'};

%% FT-005: Autonomous recovery demonstration (Flight Test (A. Osterhout))
% P.ft005.entry = 'JPALS and datalink integrated; flight termination system active';
% P.ft005.exit  = 'All CASE patterns and automatic landings demonstrated shore-based';
% P.ft005.items = {'JPALS autoland', 'CASE I', 'CASE II', 'CASE III', 'wave-off and bolter'};

%% FT-006: Shipboard trials (Flight Test (A. Osterhout))
% P.ft006.entry = 'FT-004 and FT-005 exit criteria met; ship interfaces certified';
% P.ft006.exit  = 'Envelopes set on both carrier classes; turnaround and stowage met';
% P.ft006.items = {'launch envelope', 'recovery envelope', 'crosswind and airwake', 'deck handling', 'turnaround', 'hangar stowage'};
% P.ft006.carriers = {'CVN-68','CVN-78'};
% P.ft006.crosswind_kt = 15;
% P.ft006.max_turnaround_min = 60;

%% FT-007: Lost-link and degraded-mode testing (Flight Test (A. Osterhout))
% P.ft007.entry = 'Contingency logic table baselined; HIL bench validated';
% P.ft007.exit  = 'Every branch passes in HIL, then in flight';
% P.ft007.items = {'lost link', 'degraded navigation', 'engine fault', 'fuel fault'};
% P.ft007.sequence = {'HIL','flight'};
% P.ft007.max_contingency_start_s = 30;

%% FT-008: Flight termination for test (Flight Test (A. Osterhout))
% P.ft008.entry = 'Range safety approves the design; ground end-to-end check passed';
% P.ft008.exit  = 'Removed only after autonomy and contingency logic is cleared (FT-007)';
% P.ft008.items = {'flight termination system'};
% P.ft008.standard = 'RCC 319';

%% FT-009: Aerodynamic test before PDR (Aerodynamics (H. Tracy))
% P.ft009.entry = 'Wind-tunnel model and test matrix match the current outer mold line';
% P.ft009.exit  = 'CLmax and inlet values confirmed, or sizing rerun with measured values';
% P.ft009.items = {'high-lift', 'inlet distortion'};
% P.ft009.milestone = 'PDR';

%% FT-010: Signature measurement (Airframe & Survivability (H. Murugavel))
% P.ft010.entry = 'Article matches the X2 geometry; range calibrated';
% P.ft010.exit  = 'Measurement compared with the RCS estimate';
% P.ft010.items = {'RCS measurement'};
% P.ft010.milestone = 'PDR';
% P.ft010.frequency_GHz = 10;
end
