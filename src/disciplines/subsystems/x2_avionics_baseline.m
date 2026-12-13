function B = x2_avionics_baseline()
%X2_AVIONICS_BASELINE  Avionics, flight-control and vehicle-systems design
%   baseline of X2 (Fulmar) as presented at CoDR. Only what the CoDR deck
%   states is here, with the slide it comes from. The test/ files for the
%   Avionics & Controls requirements read this struct.
%
%   A requirement whose design answer is not decided yet has no field here,
%   and its test reports Incomplete. When a decision is made, add the field
%   (with its source) and the test starts checking it. Fields the tests look
%   for, not yet decided:
%     B.e3_standard, B.swapc_reserve_md5, B.avionics_growth_margin, B.avionics_bay_volume_ft3,
%     B.ew.countermeasures, B.crypto, B.weapons_release_authority,
%     B.release_interlock, B.fcs.actuator_redundancy, B.fcs.p_loss_per_fh,
%     B.fcs.gain_margin_dB, B.fcs.phase_margin_deg, B.air_data_redundancy,
%     B.trl_min, B.high_speed_network, B.open_architecture, B.blos_link,
%     B.emcon, B.nav_drift_nm_per_hr, B.nav_aiding, B.bit_detect,
%     B.bit_isolate, B.generator_margin, B.emergency_power_min, B.store_interface,
%     B.fcs.glidepath_pitch_change_deg

%% flight control (CoDR slide 34)
B.fcs.channels = 3; % triplex fly-by-wire (slide 34, "Triplex fly-by-wire")
B.fcs.surfaces = {'stabilators', 'flaperons', 'rudders'}; % slide 34, fly-by-wire block
B.fcs.criticality = 'safety critical'; % slide 34 MESM colors (RFP 3.6 m)

%% data buses (CoDR slide 34)
B.bus.standard = 'MIL-STD-1553'; % slide 34, "Dual MIL-STD-1553 bus"
B.bus.count = 2;

%% datalinks and control stations (CoDR slide 34)
B.datalinks = {'MD-5 C2', 'Link 16', 'JPALS two-way'}; % slide 34, datalinks block
B.controllers = {'MD-5 control station', 'crewed lead (F-35 / F/A-18)', 'autonomous'}; % slide 34 off-board blocks; autonomy in the mission computer
B.lost_link = 'returns to the ship on its own'; % slide 27

%% mission computer and software (CoDR slides 27, 34)
B.mission_computer = {'autonomy', 'navigation', 'partitioned software'}; % slide 34
B.sw.standard = 'DO-178C'; % slide 27, "Assurance level follows the criticality ... (DO-178C)"
B.sw.level_safety_critical = 'A'; % DO-178C Level A is the level for catastrophic failure conditions
B.sw.partitioned = true; % slide 27, "Partitioning protects flight control from everything else"

%% sensors (CoDR slides 34, 35)
B.sensors = {'EO/IR', 'ESM', 'INS/GPS', 'radar'}; % slide 34 sensors block; radar antenna + electronics slide 35 item 7

%% criticality of each block (MESM, CoDR slide 34, RFP 3.6 m)
B.mesm.block = {'fly-by-wire', 'engine control', 'datalinks', 'mission computer', 'weapons bay', 'sensors'};
B.mesm.class = {'safety critical', 'safety critical', 'mission critical', 'mission critical', 'mission critical', 'mission essential'};

%% packaging (CoDR backup B13, internal packaging breakdown)
B.avionics_volume_packaged_ft3 = 25; % radar, nose and forward avionics bays (B13)

%% weapons (CoDR slide 34)
B.stores_management = '4x SDB-II'; % slide 34, weapons bay block
end
