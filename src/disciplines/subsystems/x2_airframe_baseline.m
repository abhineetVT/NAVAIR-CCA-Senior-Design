function A = x2_airframe_baseline()
%X2_AIRFRAME_BASELINE  Airframe & Survivability design record of X2 (Fulmar).
%   Read by the Airframe & Survivability tests (SYS-002, -003, -026, -027,
%   -053, -061, -066; SUB-002, -017, -032, -034, -035, -036, -038, -077,
%   -079, -080, -082, -083, -084, -085, -086, -089).
%
%   Same rule as x2_avionics_baseline.m and x2_systems_baseline.m: only what
%   the team decided or presented is set, each with its source. Fields that
%   are not set yet make the tests that read them report Incomplete; add
%   them as the design matures (format in the comments).
%
%   Drafted with an AI assistant from the CoDR deck for the Airframe &
%   Survivability lead (H. Murugavel) to review.

A = struct();

%% Materials (CoDR slide 36)
A.materials = struct( ...
    'component', {'spars, ribs and frames', ...
                  'keel, arresting hook, launch bar, gear attach points, engine-bay firewall', ...
                  'skin panels', 'skin around the engine bay and exhaust'}, ...
    'material',  {'IM7/977-3 carbon-epoxy, co-cured', 'Ti-6Al-4V', 'carbon-epoxy', 'carbon-BMI'});
A.corrosion_protection = 'Composites and titanium resist salt spray; a glass ply isolates carbon from any aluminum fittings';
% Per material, add when cited:
%   A.materials(k).astm_b117 = '<salt-fog / humidity data source>';      (SYS-002, SUB-002)
%   A.materials(k).production_source = '<supplier / product line>';     (SYS-003)

%% Maintenance and inspection access (CoDR slide 36)
A.access = {'engine: drops out the bottom through engine-bay doors on a rail', ...
            'avionics: hinged side doors on the nose and forward bays at standing height', ...
            'fuel: quick-release lower-skin panels over each tank', ...
            'gear and hook: inspected and serviced through the open wheel wells', ...
            'power, hydraulics and ECS: one ventral door aft of the weapons bay'};
A.lo_repair = struct('on_deck', 'Bolted composite patches and new RAM mats (no cure)', ...
                     'edges', 'Radar-absorbent edge treatments are swapped, not resprayed', ...
                     'depot', 'Bonded scarf repairs to primary structure');
% A.drainage_plan = '<drainage paths and low points, and how each is inspected>';   (SUB-089)

%% Signature (CoDR slides 29, 35, 36)
A.antennas = 'conformal';                     % "Conformal EW / datalink antennas", slide 35
A.engine_face_hidden = true;                  % S-ducts, slide 29
% A.door_edges = 'serrated';                  % bay doors and access panels (SUB-083)

%% Weapons bay and stores (CoDR slides 17, B12)
A.bay.volume_ft3 = 114;
A.bay.loads = {'2x AIM-120D', '4x GBU-53/B'};
A.external_stations = struct('station', {}, 'rating_lb', {});   % none on the CAD yet (SYS-027, SUB-079)
% A.bay.door_limit_psf = [];                  % door and hinge design pressure (SUB-036)
% A.bay.release_time_s = [];                  % door open-to-release time (SUB-077)
% A.bay.launchers = {'AIM-120D: <ejection launcher>', 'GBU-53/B: <bomb rack>'};

%% Fuel tanks (CoDR slide 35)
A.fuel_tanks = {'fuselage side tanks (x4)', 'dorsal tank', 'engine saddle tank', 'wing tanks (x2)'};
% A.fuel_inerting = 'OBIGGS';                 % tanks next to engine, bay or inlets (SUB-032)

%% Structural loads (not analyzed yet; H. Murugavel)
% A.loads.n_limit_pos = 5.0;  A.loads.n_limit_neg = -1.0;  A.loads.ultimate_factor = 1.5;
% A.loads.W_design_lb = [];   A.loads.hook_limit_lbf = 200000;
% A.loads.members = struct('member', {...}, 'margin', {...});      (SUB-017)
% A.loads.carrier_paths = {'gear -> keel', 'hook -> keel', 'launch bar -> keel'};   (SUB-035)
% A.fatigue.spectrum_factor = 2;  A.fatigue.items = {'hook fitting', 'gear attach'};  (SUB-038, SYS-066)

%% Shipboard environment and vulnerability (not presented yet)
% A.environment = struct('lru_class', {...}, 'methods', {...});   MIL-STD-810H methods (SYS-053)
% A.vulnerability = {'engine-bay fire detection and extinguishing', 'fuel-tank inerting', 'safe-ditch logic'};  (SUB-085)
end
