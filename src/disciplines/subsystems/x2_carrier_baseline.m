function C = x2_carrier_baseline()
%X2_CARRIER_BASELINE  Carrier-suitability design record for the X-2 PSC, as
%   presented at CoDR (Team_11_CoDR_Final.pptx). Carrier Suitability (A. Chatterjee).
%
%   The tests in test/ read this file. A field that is set is a CoDR decision
%   (slide cited). A field that is commented out has not been designed yet, and
%   the test that needs it reports Incomplete; uncomment it with a real value
%   and source when the analysis is done. Values marked "check" are suggestions
%   to review, not decisions.
%
%   Catapult and arresting-gear charts (RFP Section 5, Figs. 2 and 3): when
%   digitized, save them as
%     src/data/carrier/c13_2_launch_chart.csv       columns weight_lb, end_speed_kt
%       (end speed the C-13-2 can deliver at that weight)
%     src/data/carrier/mk7_mod3_recovery_chart.csv  columns weight_lb, max_engaging_kt
%   and the launch and recovery tests start checking against them.

C.height_ft = 11;                                               % slide 25 (length / height 36 / 11 ft)
C.support_equipment = {'existing tow bars and deck crew'};      % slide 31
C.deck_taxi = 'after landing a deck operator taxis and parks the CCA with a joystick';   % slide 31
C.nose_gear = 'forward-retracting';                             % slide 35, item 4
C.bring_back = 'full load';                                     % slide 8 (full load, 91 kt approach)

% ---- not designed yet (tests report Incomplete) ----------------------------------
% C.support_equipment = {'tow tractor and tow bar', 'tie-down chains', 'weapons loader', 'single-point refuel'};   (SYS-056)
% C.nose_gear_steering = 'steerable, commanded from the deck operator joystick';                                  (SYS-056)
% C.tiedown_points = {'...'};               % fittings on the three-view                                         (SUB-046)
% C.launch_bar = 'compatible with C-13-2 and EMALS shuttle; holdback fitting on nose gear';                        (SUB-043)
% C.gear = struct('design_W_lb', ..., 'design_Veng_kt', ..., 'design_sink_fps', 22, 'stroke_in', ...);            (SUB-011, SUB-041)
% C.hook = struct('hook_to_main_ft', ..., 'stroke_deg', ..., 'bounce_damper', true);                              (SUB-044)
% C.approach_aoa_deg = ...;  C.rotation_deg = ...;                                                                 (SUB-045)
% C.aag = struct('max_W_lb', ..., 'max_engaging_kt', ..., 'source', 'team judgment');                             (SYS-055)
% C.turnaround = struct('task', {'refuel','bay load','BIT'}, 'min', {...});                                       (SYS-065)
end
