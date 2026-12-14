function P = x2_propulsion_baseline()
%X2_PROPULSION_BASELINE  Propulsion and installation design record for the X-2 PSC,
%   as presented at CoDR (Team_11_CoDR_Final.pptx). Propulsion (A. Viselli).
%
%   The tests in test/ read this file. A field that is set is a CoDR decision
%   (slide cited). A field that is commented out has not been designed yet, and
%   the test that needs it reports Incomplete; uncomment it with a real value
%   and source when the analysis is done. Values marked "check" are suggestions
%   to review, not decisions.

P.engine = 'F414-GE-400';                                        % slide 29
P.inlet.type = 'side';                                           % slide 29, slide 16 configuration table
P.inlet.duct = 'two S-ducts merge into one circular duct ahead of the engine, blocking line of sight to the engine face';   % slide 29
P.start_system = 'integrated power pack (APU / starter)';        % slide 35, item 17
P.accessory_drive = 'engine gearbox (AMAD) + generator';         % slide 35, item 15
P.thermal = {'avionics cooling / ECS pack', 'thermal management heat exchanger'};   % slide 35, items 20-21
P.removal = 'engine drops out the bottom through engine-bay doors on a rail; no wing or tail removal';   % slide 36
P.repair = 'carrier AIMD, from Super Hornet F414 stock';         % slide 36
P.installation_note = 'CoDR thrust and TSFC are uninstalled; inlet and bleed losses estimated at 5-10% (slide 29 notes)';

% ---- not designed yet (tests report Incomplete) ----------------------------------
% P.airflow_corrected_lbs = 170;            % F414 corrected airflow at max dry, lb/s (check: GE data sheet)   (SUB-021)
% P.inlet.takeoff = 'auxiliary inlet doors'; % how 0 kt WOD takeoff airflow is met                              (SUB-021)
% P.inlet.guidance = struct('offset_ratio_max', ..., 'diffuser_halfangle_max_deg', ..., 'source', '...');   (SUB-022)
% P.time_limits = struct('intermediate_min', Inf, 'max_ab_min', ...);   % F414 rating time limits          (SUB-015)
% P.nozzle_shielding = '...';               % how the hot nozzle is hidden from below in level flight          (SYS-043)
% P.spool_up_s = ...;                       % approach power to intermediate, F414 data                         (SUB-025)
% P.waveoff_time_limit_s = ...;             % TBD in SUB-025                                                   (SUB-025)
% P.extraction = struct('condition', {'idle','cruise','dash'}, 'shaft_hp', ..., 'bleed_lbs', ..., ...
%                       'shaft_limit_hp', ..., 'bleed_limit_lbs', ...);                                        (SUB-026)
% P.thermal_budget = struct('condition', {'deck idle 89.8 F','dash'}, 'heat_kW', ..., 'sink_kW', ...);         (SUB-075)
% P.removal_equipment = 'Super Hornet F414 engine trailer and hoist (check)';                                  (SUB-088)
end
