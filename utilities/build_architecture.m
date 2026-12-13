%BUILD_ARCHITECTURE  Builds the Team 11 RFLP architecture from the sizing code.
%
%   Run with team11_main.prj OPEN (the script refuses otherwise):
%       run utilities/build_architecture.m
%
%   Builds, in platform/:
%     GobbleworksProfile.xml  stereotypes (mass, concept metrics, engine data, aero data)
%     functional_arch.slx     F: six functions as a mission thread, linked to SYS requirements
%     top_level_arch.slx      L+P: X1/X2/X3 concept variant; X2 split into
%                             Aerodynamics, Airframe, Propulsion, Avionics,
%                             Mission and autonomy, with options as variants;
%                             SUB requirements linked to the parts
%                             typed interfaces (fuel, power, commands,
%                             telemetry, store control) between the parts
%     F_to_P.mldatx           allocation of functions to X2's parts
%
%   Numbers come from the sizing code's saved results
%   (src/sizing/results/cca_requirements_X1/X2/X3.mat), the engine trade
%   inputs (src/data/aircraft/cca_requirements_<engine>.json) and the RCS
%   results (src/disciplines/survivability/rcs). Rerun sizing, then rerun
%   this script, and the model follows. Values not produced by code
%   (unit cost, decision score) are labeled with their CoDR slide.
%
%   It replaces any existing model, profile and allocation files after
%   asking. Problems are listed at the end; nothing is saved if the
%   stereotypes failed to apply.

%% Preconditions
try
    pj = currentProject;
catch
    error('Open team11_main.prj first, then run this script.');
end
platDir = proj_path('platform');
if ~contains(path, platDir)
    error('platform/ is not on the path. Open team11_main.prj, then run again.');
end

files = {'top_level_arch.slx','top_level_arch~mdl.slmx','functional_arch.slx', ...
         'functional_arch~mdl.slmx','F_to_P.mldatx','GobbleworksProfile.xml'};
existing = files(cellfun(@(f) isfile(fullfile(platDir, f)), files));
if ~isempty(existing)
    fprintf('These files in platform/ will be replaced:\n'); fprintf('  %s\n', existing{:});
    if ~strcmpi(input('Continue? (y/n): ', 's'), 'y'), disp('Stopped. Nothing changed.'); return, end
end
for m = {'top_level_arch','functional_arch'}
    if bdIsLoaded(m{1}), close_system(m{1}, 0); end
end
try, systemcomposer.allocation.AllocationSet.closeAll; catch, end
try, systemcomposer.profile.Profile.closeAll; catch, end
for k = 1:numel(existing), delete(fullfile(platDir, existing{k})); end
% Unload old link sets still held in memory (they point at deleted blocks
% and would be reused by the new model). requirements.slreqx is reloaded below.
slreq.clear;

global ARCH_LOG
ARCH_LOG = {};
oldDir = cd(platDir);
restoreDir = onCleanup(@() cd(oldDir));

%% Data from the code
R  = proj_path('src', 'sizing', 'results');
X1 = getfield(load(fullfile(R, 'cca_requirements_X1.mat')), 'out');
X2 = getfield(load(fullfile(R, 'cca_requirements_X2.mat')), 'out');
X3 = getfield(load(fullfile(R, 'cca_requirements_X3.mat')), 'out');
rcsDir = proj_path('src', 'disciplines', 'survivability', 'rcs');
rcs = struct('x1', rcsStats(fullfile(rcsDir, 'x1_rcs_results.csv')), ...
             'x2', rcsStats(fullfile(rcsDir, 'x2_rcs_results.csv')), ...
             'x3', rcsStats(fullfile(rcsDir, 'x3_rcs_results.csv')));
rs = slreq.load(proj_path('requirements', 'requirements.slreqx'));

%% Profile
prof = 'GobbleworksProfile';
P = systemcomposer.profile.Profile.createProfile(prof);
st = addStereotype(P, 'PhysicalComponent', 'AppliesTo', 'Component');
addProperty(st, 'Mass_lb',    'Type', 'double', 'DefaultValue', '0');
addProperty(st, 'Status',     'Type', 'string', 'DefaultValue', '""');
addProperty(st, 'Source',     'Type', 'string', 'DefaultValue', '""');
addProperty(st, 'TradeStudy', 'Type', 'string', 'DefaultValue', '""');
st = addStereotype(P, 'ConceptOption', 'AppliesTo', 'Component');
for nm = {'TOGW_lb','EmptyWeight_lb','MissionFuel_lb','StrikeRadius_nm','SpotFactor','TSFC_used_per_hr', ...
          'RCS_mean_dBsm','RCS_frontal_median_m2','UnitCost_USDM','DecisionScore'}
    addProperty(st, nm{1}, 'Type', 'double', 'DefaultValue', '0');
end
addProperty(st, 'SizingRun', 'Type', 'string', 'DefaultValue', '""');
st = addStereotype(P, 'EngineOption', 'AppliesTo', 'Component');
for nm = {'Thrust_SL_dry_lbf','TSFC_dry_per_hr','EngineTW','DryWeight_lb'}
    addProperty(st, nm{1}, 'Type', 'double', 'DefaultValue', '0');
end
addProperty(st, 'HasAfterburner', 'Type', 'string', 'DefaultValue', '""');
st = addStereotype(P, 'AeroData', 'AppliesTo', 'Component');
for nm = {'WingArea_ft2','AspectRatio','Span_ft','CD0','LDmax','CLmax_landing','Mdd'}
    addProperty(st, nm{1}, 'Type', 'double', 'DefaultValue', '0');
end
st = addStereotype(P, 'Function', 'AppliesTo', 'Component');
addProperty(st, 'KPR', 'Type', 'string', 'DefaultValue', '""');
save(P, platDir);

%% ================= Physical / logical model =================
phys = systemcomposer.createModel('top_level_arch');
applyProfile(phys, prof);
top = phys.Architecture;

% --- Concept variant (L), metrics from the sizing results
conc = addVariantComponent(top, 'AirVehicle');
cc = addChoices(conc, {'X1_Conventional', 'X2_Fulmar', 'X3_EdgeAligned'});
describe(conc, ['Concept down-select (CoDR slides 15-21). All three sized by the same code to the 500 nm strike mission. ' ...
    'Selected: X2_Fulmar. Trade studies: studies/excel/MoM_weights.xlsx; src/sizing/run_demo.m']);
linkStudy(conc, 'studies/excel/MoM_weights.xlsx', 'Concept MoM weights');
linkStudy(conc, 'src/sizing/run_demo.m', 'Concept sizing');
outs = {X1, X2, X3}; keys = {'x1','x2','x3'};
cost  = [17.7 17.0 18.6];   % CoDR slide 18 (cost model, not sizing code)
score = [4.00 4.14 3.77];   % CoDR slide 19 decision matrix
stat  = {'Not selected','Selected (PSC)','Not selected'};
for k = 1:3
    o = outs{k}; fp = o.final_pass;
    stamp(cc(k), prof, 'ConceptOption', {'TOGW_lb', fp.W_TO}, {'EmptyWeight_lb', fp.OEW}, ...
        {'MissionFuel_lb', fp.W_fuel_total}, {'StrikeRadius_nm', fp.radius_nm}, ...
        {'SpotFactor', fp.spot_factor}, {'TSFC_used_per_hr', o.requirements.propulsion.TSFC_sl_dry_per_hr}, ...
        {'RCS_mean_dBsm', rcs.(keys{k}).meanDb}, {'RCS_frontal_median_m2', rcs.(keys{k}).frontMed}, ...
        {'UnitCost_USDM', cost(k)}, {'DecisionScore', score(k)}, ...
        {'SizingRun', sprintf('%s, %s', o.meta.json_name, o.meta.run_time)});
    stamp(cc(k), prof, 'PhysicalComponent', {'Mass_lb', fp.OEW}, {'Status', stat{k}}, ...
        {'Source','Sizing results .mat; RCS csv; unit cost CoDR slide 18; score CoDR slide 19'});
end
if X1.requirements.propulsion.TSFC_sl_dry_per_hr ~= X2.requirements.propulsion.TSFC_sl_dry_per_hr
    note('X1 sizing result', MException('a:b', ...
        'X1 was sized with TSFC %.2f, X2 with %.2f. Rerun X1 for a fair comparison.', ...
        X1.requirements.propulsion.TSFC_sl_dry_per_hr, X2.requirements.propulsion.TSFC_sl_dry_per_hr));
end
x2 = cc(2);
setActive(conc, x2);
describe(x2, sprintf('XMQ-28 Fulmar. Sized %s: TOGW %.0f lb, OEW %.0f lb, radius %.0f nm.', ...
    X2.meta.run_time, X2.final_pass.W_TO, X2.final_pass.OEW, X2.final_pass.radius_nm));

% --- X2 parameters, from the sizing result
fp = X2.final_pass; g = X2.geometry; A = x2.Architecture;
addParam(A, 'TOGW',          fp.W_TO,                 'lbm');
addParam(A, 'EmptyWeight',   fp.OEW,                  'lbm');
addParam(A, 'MissionFuel',   fp.W_fuel_total,         'lbm');
addParam(A, 'ReserveFuel',   fp.W_fuel_reserve,       'lbm');
addParam(A, 'FuelCapacity',  fp.fuel_capacity_lb,     'lbm');
addParam(A, 'LandingWeight', fp.mission.W_land,       'lbm');
addParam(A, 'Payload',       fp.W_payload,            'lbm');
addParam(A, 'StrikeRadius',  fp.radius_nm,            'nmi');
addParam(A, 'SpotFactor',    fp.spot_factor,          '');
addParam(A, 'WingArea',      g.S_ref,                 'ft^2');
addParam(A, 'Span',          g.b,                     'ft');
addParam(A, 'ThrustSL',      fp.T_SL,                 'lbf');
addParam(A, 'ThrustRequired',fp.T_SL_required,        'lbf');

% --- Five groups (P)
grp = addComponent(A, {'Aerodynamics','Airframe','Propulsion','Avionics','MissionAndAutonomy'});
[aero, afr, prop, avi, mna] = deal(grp(1), grp(2), grp(3), grp(4), grp(5));
b = X2.oew_breakdown; as = X2.aero_summary;

% Aerodynamics
describe(aero, 'Lifting and control surfaces. Their structural mass is inside Airframe/Structure (the sizing code uses one structure fraction).');
stamp(aero, prof, 'AeroData', {'WingArea_ft2', g.S_ref}, {'AspectRatio', g.AR}, {'Span_ft', g.b}, ...
      {'CD0', as.CD0}, {'LDmax', as.LD_max}, {'CLmax_landing', as.CLmax_landing}, {'Mdd', g.Mdd});
c = addComponent(aero.Architecture, {'Wing','HighLiftFlaps'});
part(c(1), prof, 0, 'Sizing code geometry (S_ref, AR)', 'studies/aero_range_sweep.m');
part(c(2), prof, 0, sprintf('CLmax %.2f takeoff/landing (sizing code)', as.CLmax_landing), '');
linkStudy(c(1), 'studies/aero_range_sweep.m', 'Wing sweep / aero range trade');
linkReqs(c(1), rs, {'SUB-010','SUB-016','SUB-052','SUB-082','SUB-050'});
linkReqs(c(2), rs, {'SUB-049'});
v = variant(aero.Architecture, 'Empennage', {'VTail','Conventional_TwinCanted','Tailless_DiffDrag'}, 2, prof, ...
    'Twin canted fins and stabilators (CoDR slide 14).', 'CoDR slide 14 (qualitative)');
linkReqs(v, rs, {'SUB-057'});

% Airframe (incl. carrier suitability)
c = addComponent(afr.Architecture, {'Structure','LandingGearAndHook'});
part(c(1), prof, b.structure, sprintf('Sizing code: %.2f x TOGW; includes wing, fuselage, tail, gear and hook', ...
     X2.requirements.weights.structure_frac_of_WTO), '');
describe(c(1), 'All primary structure. The sizing code does not split wing, fuselage, tail and gear.');
part(c(2), prof, 0, 'Mass inside Structure (sizing code)', '');
describe(c(2), 'Carrier suitability: main and nose gear with launch bar, 200,000 lbf arresting hook.');
linkReqs(c(1), rs, {'SUB-017','SUB-034','SUB-035','SUB-038','SUB-039','SUB-085'});
linkReqs(c(2), rs, {'SUB-011','SUB-018','SUB-041','SUB-042','SUB-043','SUB-044','SUB-045','SUB-046'});
linkReqs(afr, rs, {'SUB-083','SUB-084','SUB-086'});
v = variant(afr.Architecture, 'WeaponsCarriage', {'ExternalPylons','Hybrid','InternalBay'}, 3, prof, ...
    'Internal bay: lightest closed design and lowest RCS (CoDR slide 17).', ...
    'studies/stores_carriage_cost.m; studies/EWtrade.m (study 1)');
stamp(choice(v, 3), prof, 'PhysicalComponent', {'Mass_lb', b.store_hardware}, {'Source','Sizing code: bay structure'});
linkReqs(v, rs, {'SUB-013','SUB-036','SUB-077','SUB-078','SUB-079','SUB-080'});
linkStudy(v, 'studies/stores_carriage_cost.m', 'Stores carriage cost trade');
linkStudy(v, 'studies/EWtrade.m', 'Carriage trade (study 1)');
v = variant(afr.Architecture, 'PrimaryMaterial', {'Aluminum','Titanium','CFRP_with_Ti_hot_and_high_load'}, 3, prof, ...
    'Carbon-epoxy primary structure; titanium in hot and high-load areas (CoDR slide 36).', 'CoDR slide 36 (qualitative)');
linkReqs(v, rs, {'SUB-002','SUB-089'});
v = variant(afr.Architecture, 'WingFold', {'NoFold','OutboardHinge','MidSpanHinge'}, 1, prof, ...
    sprintf('No fold: %.0f ft span is under the 35 ft limit (CoDR slide 14).', g.b), 'CoDR slide 14 (qualitative)');
linkReqs(v, rs, {'SUB-006','SUB-037','SUB-051'});

% Propulsion
eng = {'F100_PW_100','F100-PW-100'; 'F100_PW_220U','F100-PW-220U'; 'F110_GE_129','F110-GE-129'; 'F414','F414-GE-100'};
v = addVariantComponent(prop.Architecture, 'Engine');
ec = addChoices(v, eng(:,1)');
describe(v, ['One F414 (CoDR slides 14, 24). Selected: F414. Option data from the engine trade inputs ' ...
    '(src/data/aircraft/cca_requirements_<engine>.json); trade study studies/Propulsion_Graphs.m']);
for k = 1:4
    J = jsondecode(fileread(proj_path('src','data','aircraft',['cca_requirements_' eng{k,2} '.json'])));
    p = J.propulsion;
    stamp(ec(k), prof, 'EngineOption', {'Thrust_SL_dry_lbf', p.T_SL_each_lbf}, {'TSFC_dry_per_hr', p.TSFC_sl_dry_per_hr}, ...
        {'EngineTW', p.engine_TW_ratio}, {'DryWeight_lb', p.T_SL_each_lbf / p.engine_TW_ratio}, ...
        {'HasAfterburner', mat2str(logical(p.has_afterburner))});
    stamp(ec(k), prof, 'PhysicalComponent', {'Status', ternary(k == 4, 'Selected', 'Considered')}, {'TradeStudy', 'studies/Propulsion_Graphs.m'}, ...
        {'Source', ['src/data/aircraft/cca_requirements_' eng{k,2} '.json']});
end
stamp(ec(4), prof, 'PhysicalComponent', {'Mass_lb', b.engines}, ...
    {'Source', sprintf('Mass from X2 sizing (TSFC %.2f); trade file uses TSFC 0.81', X2.requirements.propulsion.TSFC_sl_dry_per_hr)});
setActive(v, ec(4));
linkReqs(v, rs, {'SUB-001','SUB-015','SUB-019','SUB-025','SUB-026','SUB-027','SUB-028','SUB-088'});
linkStudy(v, 'studies/Propulsion_Graphs.m', 'TOGW vs radius and TSFC');
v = variant(prop.Architecture, 'Inlet', {'Bottom','TopLowProfile','Side_SDuct'}, 3, prof, ...
    'Twin side S-duct inlets, no line of sight to the fan (CoDR slides 14, 29).', 'CoDR slide 14 (qualitative)');
linkReqs(v, rs, {'SUB-021','SUB-022','SUB-023','SUB-024'});
c = addComponent(prop.Architecture, 'FuelSystem');
part(c, prof, b.fuel_system, sprintf('Sizing code: %.3f x TOGW; capacity %.0f lb', ...
     X2.requirements.weights.fuel_system_frac_of_WTO, fp.fuel_capacity_lb), '');
linkReqs(c, rs, {'SUB-014','SUB-029','SUB-030','SUB-031','SUB-032'});

% Avionics
c = addComponent(avi.Architecture, {'VehicleSystems','MissionAvionics'});
part(c(1), prof, b.systems, sprintf('Sizing code: %.2f x TOGW (flight controls, power, hydraulics, ECS, autonomy computing)', ...
     X2.requirements.weights.systems_frac_of_WTO), '');
part(c(2), prof, X2.requirements.weights.fixed_payload_lbf, 'Sizing code fixed payload (RFP 1,000 lb allowance)', '');
describe(c(2), 'Mission avionics and sensors. Counted as payload, not empty weight: OEW = Structure + VehicleSystems + Engine + FuelSystem + bay hardware.');
linkReqs(c(1), rs, {'SUB-009','SUB-059','SUB-063','SUB-068','SUB-073','SUB-074','SUB-075','SUB-076','SUB-090'});
linkReqs(c(2), rs, {'SUB-003','SUB-008','SUB-012','SUB-060','SUB-061','SUB-062','SUB-064','SUB-065','SUB-066','SUB-067','SUB-087','SUB-093'});
v = variant(c(1).Architecture, 'FlightComputer', {'Duplex','Triplex'}, 2, prof, ...
    'Triplex fly-by-wire; duplex still open pending hazard analysis (CoDR slide 34).', 'CoDR slide 34 (qualitative)');
linkReqs(v, rs, {'SUB-004','SUB-055','SUB-056','SUB-058','SUB-071'});

% Mission and autonomy
c = addComponent(mna.Architecture, {'AutonomySoftware','OperatorControl_MD5'});
part(c(1), prof, 0, 'CoDR slide 27 (software; computing mass in VehicleSystems)', '');
part(c(2), prof, 0, 'CoDR slides 5, 27', '');
linkReqs(c(1), rs, {'SUB-005','SUB-069','SUB-070','SUB-072'});
linkReqs(c(2), rs, {'SUB-094'});

% Whole-aircraft requirements with no single function
linkReqs(x2, rs, {'SYS-002','SYS-003','SYS-004','SYS-005','SYS-006','SYS-009','SYS-026','SYS-038','SYS-039', ...
    'SYS-040','SYS-047','SYS-048','SYS-049','SYS-050','SYS-051','SYS-052','SYS-053','SYS-054','SYS-060', ...
    'SYS-061','SYS-064','SYS-066','SUB-020','SUB-091','SUB-092','SUB-095'});

%% ================= Interfaces =================
% Typed connections between X2's parts (agreed set, CoDR depth).
I = phys.InterfaceDictionary;
iface = struct();
iface.Fuel              = mkIface(I, 'Fuel',              {'FlowRate','double','lbm/s'; 'Pressure','double','psi'});
iface.ElectricalPower   = mkIface(I, 'ElectricalPower',   {'Voltage','double','V'; 'Current','double','A'});
iface.HydraulicPower    = mkIface(I, 'HydraulicPower',    {'Pressure','double','psi'; 'FlowRate','double','gal/min'});
iface.SurfaceCommands   = mkIface(I, 'SurfaceCommands',   {'DeflectionCmd','double','deg'});
iface.ThrottleCommand   = mkIface(I, 'ThrottleCommand',   {'ThrottleSetting','double',''});
iface.CommandAndTelemetry = mkIface(I, 'CommandAndTelemetry', {'MessageRate','double','Hz'; 'Latency','double','s'});
iface.StoreControl      = mkIface(I, 'StoreControl',      {'StationSelect','uint8',''; 'ReleaseConsent','boolean',''});

B = 'top_level_arch/AirVehicle/X2_Fulmar/';
Pth = @(s) lookup(phys, 'Path', [B s]);
% 1. Fuel: FuelSystem -> Engine (inside Propulsion)
wire(Pth('Propulsion/FuelSystem'), 'Fuel', Pth('Propulsion/Engine'), 'Fuel', iface.Fuel);
% Engine-driven power and FADEC, brought out to the Propulsion boundary
up(Pth('Propulsion/Engine'), Pth('Propulsion'), 'ElectricalPower', 'out', iface.ElectricalPower);
up(Pth('Propulsion/Engine'), Pth('Propulsion'), 'HydraulicPower',  'out', iface.HydraulicPower);
up(Pth('Propulsion/Engine'), Pth('Propulsion'), 'ThrottleCommand', 'in',  iface.ThrottleCommand);
% VehicleSystems and MissionAvionics, brought out to the Avionics boundary
up(Pth('Avionics/VehicleSystems'),  Pth('Avionics'), 'ElectricalPower', 'in',  iface.ElectricalPower);
up(Pth('Avionics/VehicleSystems'),  Pth('Avionics'), 'SurfaceCommands', 'out', iface.SurfaceCommands);
up(Pth('Avionics/VehicleSystems'),  Pth('Avionics'), 'ThrottleCommand', 'out', iface.ThrottleCommand);
up(Pth('Avionics/MissionAvionics'), Pth('Avionics'), 'Commands',        'in',  iface.CommandAndTelemetry);
up(Pth('Avionics/MissionAvionics'), Pth('Avionics'), 'Telemetry',       'out', iface.CommandAndTelemetry);
up(Pth('Avionics/MissionAvionics'), Pth('Avionics'), 'StoreControl',    'out', iface.StoreControl);
% Weapons carriage receives store control at the Airframe boundary
up(Pth('Airframe/WeaponsCarriage'), Pth('Airframe'), 'StoreControl', 'in', iface.StoreControl);
% 2-7. Group-to-group connections at the X2 level
wire(Pth('Propulsion'), 'ElectricalPower', Pth('Avionics'), 'ElectricalPower', iface.ElectricalPower);
wire(Pth('Propulsion'), 'HydraulicPower',  Pth('Aerodynamics'), 'HydraulicPower', iface.HydraulicPower);
wire(Pth('Avionics'),   'SurfaceCommands', Pth('Aerodynamics'), 'SurfaceCommands', iface.SurfaceCommands);
wire(Pth('Avionics'),   'ThrottleCommand', Pth('Propulsion'), 'ThrottleCommand', iface.ThrottleCommand);
wire(Pth('MissionAndAutonomy'), 'Commands', Pth('Avionics'), 'Commands', iface.CommandAndTelemetry);
wire(Pth('Avionics'),   'Telemetry',       Pth('MissionAndAutonomy'), 'Telemetry', iface.CommandAndTelemetry);
wire(Pth('Avionics'),   'StoreControl',    Pth('Airframe'), 'StoreControl', iface.StoreControl);

%% ================= Functional model =================
func = systemcomposer.createModel('functional_arch');
applyProfile(func, prof);
F = {
 'LaunchFromCarrier',       'KPR-2', {'SYS-007','SYS-011','SYS-012','SYS-028','SYS-055','SYS-059'}, {'Airframe/LandingGearAndHook','Propulsion','Aerodynamics'};
 'FlyTheMission',           'KPR-4', {'SYS-001','SYS-020','SYS-021','SYS-022','SYS-023','SYS-024','SYS-025','SYS-037','SYS-067'}, {'Aerodynamics','Propulsion','Propulsion/FuelSystem','Avionics/VehicleSystems','MissionAndAutonomy'};
 'CarryAndReleaseWeapons',  'KPR-5', {'SYS-016','SYS-017','SYS-018','SYS-019','SYS-027','SYS-041','SYS-046','SYS-062','SYS-063'}, {'Airframe/WeaponsCarriage','Avionics/MissionAvionics','MissionAndAutonomy'};
 'RecoverAboardShip',       'KPR-3', {'SYS-010','SYS-013','SYS-014','SYS-015','SYS-029','SYS-036','SYS-057','SYS-058'}, {'Airframe/LandingGearAndHook','Avionics','Aerodynamics','MissionAndAutonomy','Propulsion'};
 'StowOnDeck',              'KPR-1', {'SYS-008','SYS-032','SYS-033','SYS-034','SYS-035','SYS-056','SYS-065'}, {'Airframe/WingFold','Aerodynamics','Airframe/LandingGearAndHook'};
 'SurviveTheThreat',        '',      {'SYS-042','SYS-043','SYS-044','SYS-045'}, {'Airframe','Airframe/WeaponsCarriage','Propulsion/Inlet','Avionics/MissionAvionics'}};
fc = addComponent(func.Architecture, F(:,1)');
for k = 1:size(F,1)
    stamp(fc(k), prof, 'Function', {'KPR', F{k,2}});
    linkReqs(fc(k), rs, F{k,3});
end

% Mission thread: Launch -> Fly -> Weapons -> Recover -> Stow; Survive alongside Fly
FI = func.InterfaceDictionary;
ms = mkIface(FI, 'MissionState', {'Phase','uint8',''});
wire(fc(1), 'Out', fc(2), 'In', ms);
wire(fc(2), 'Out', fc(3), 'In', ms);
wire(fc(3), 'Out', fc(4), 'In', ms);
wire(fc(4), 'Out', fc(5), 'In', ms);
wire(fc(2), 'ThreatExposure', fc(6), 'In', ms);

%% Check stereotypes before anything is saved
bad = {};
for c = [x2, aero, ec(4), fc(1)]
    s = getStereotypes(c);
    if isempty(s) || any(contains(s, 'MISSING')), bad{end+1} = c.Name; end %#ok<AGROW>
end
if ~isempty(bad)
    error(['Stereotypes did not apply to: %s. Nothing saved. Check that ' ...
           'GobbleworksProfile is loaded (team11_main.prj open).'], strjoin(bad, ', '));
end
arrangeAll('top_level_arch'); arrangeAll('functional_arch');
save(phys); save(func);

%% Allocation F -> P
try
    aset = systemcomposer.allocation.createAllocationSet('F_to_P', 'functional_arch', 'top_level_arch');
    sc = aset.getScenario('Scenario 1');
    base = 'top_level_arch/AirVehicle/X2_Fulmar/';
    for k = 1:size(F,1)
        for t = F{k,4}
            tgt = lookup(phys, 'Path', [base t{1}]);
            if isempty(tgt), note('allocation', MException('a:b', '%s not found', t{1})); continue, end
            allocate(sc, fc(k), tgt);
        end
    end
    save(aset);
catch e
    note('allocation set', e);
end

%% Study links need the saved model
flushStudies(phys);
save(phys);
try, slreq.saveAll; catch e, note('save links', e); end

%% Register with the project
for f = dir(platDir)'
    if any(endsWith(f.name, {'.slx','.slmx','.mldatx','.xml'}))
        try, addFile(pj, fullfile(platDir, f.name)); catch, end
    end
end

systemcomposer.openModel('functional_arch');
systemcomposer.openModel('top_level_arch');
fprintf('\nBuilt from: X1 %s | X2 %s | X3 %s\n', X1.meta.run_time, X2.meta.run_time, X3.meta.run_time);
if isempty(ARCH_LOG), fprintf('No problems.\n');
else, fprintf('%d item(s) need a look:\n', numel(ARCH_LOG)); fprintf('  - %s\n', ARCH_LOG{:}); end
fprintf('Commit everything in platform/ (and resources/project if it changed).\n');
clear restoreDir

%% ======================= helpers =======================
function note(what, e)
    global ARCH_LOG
    ARCH_LOG{end+1} = sprintf('%s: %s', what, e.message);
end

function r = rcsStats(csv)
    r = struct('meanDb', NaN, 'frontMed', NaN);
    try
        T = readtable(csv);
        az = mod(T.Azimuth_deg, 360);
        r.meanDb = 10*log10(mean(T.RCS_m2));
        r.frontMed = median(T.RCS_m2(az <= 30 | az >= 330));
    catch e
        note(['RCS ' csv], e);
    end
end

function describe(c, txt)
    try, set_param(c.SimulinkHandle, 'Description', txt);
    catch e, note(['description ' c.Name], e); end
end

function stamp(c, prof, st, varargin)
    full = [prof '.' st];
    try
        if ~any(strcmp(getStereotypes(c), full)), applyStereotype(c, full); end
    catch e, note(['stereotype ' full ' on ' c.Name], e); return
    end
    for k = 1:numel(varargin)
        nm = varargin{k}{1}; val = varargin{k}{2};
        if ischar(val) || isstring(val), expr = ['"' strrep(char(val), '"', '''') '"'];
        elseif abs(val) >= 100, expr = num2str(round(val));
        else, expr = num2str(round(val, 4, 'significant')); end
        try, setProperty(c, [full '.' nm], expr);
        catch e, note(['property ' nm ' on ' c.Name], e); end
    end
end

function part(c, prof, mass, src, study)
    stamp(c, prof, 'PhysicalComponent', {'Mass_lb', mass}, {'Status','Selected'}, {'Source', src}, {'TradeStudy', study});
end

function v = variant(arch, name, choices, active, prof, desc, study)
    v = addVariantComponent(arch, name);
    ch = addChoices(v, choices);
    % Stereotypes can't go on a variant block itself, so its status lives in
    % the description and on the choices.
    describe(v, sprintf('%s Selected: %s. Basis: %s', desc, choices{active}, study));
    for k = 1:numel(ch)
        stamp(ch(k), prof, 'PhysicalComponent', {'Status', ternary(k == active, 'Selected', 'Considered')}, {'TradeStudy', study});
    end
    setActive(v, ch(active));
end

function ch = addChoices(v, names)
    % addVariantComponent starts with a default 'Component' choice; remove
    % anything that is not one of the options we asked for
    ch = addChoice(v, names);
    cs = getChoices(v);
    for i = 1:numel(cs)
        x = cs(i);
        if ~any(strcmp(x.Name, names))
            try, destroy(x); catch e, note(['remove default choice in ' v.Name], e); end
        end
    end
end

function c = choice(v, k)
    ch = getChoices(v); c = ch(k);
end

function setActive(v, ch)
    try, setActiveChoice(v, ch); catch e, note(['active choice ' v.Name], e); end
end

function addParam(arch, name, value, units)
    try
        p = addParameter(arch, name);
        if ~isempty(units), t = p.Type; t.Units = units; end
        p.Value = num2str(value, 8);
    catch e, note(['parameter ' name], e); end
end

function linkReqs(c, rs, ids)
    for k = 1:numel(ids)
        r = find(rs, 'Type', 'Requirement', 'Id', ids{k});
        if isempty(r), note(['link ' c.Name], MException('a:b', '%s not in requirements', ids{k})); continue, end
        st = getAttribute(r, 'Status');
        if any(strcmp(st, {'Not applicable', 'Superseded'}))
            note(['link ' c.Name], MException('a:b', '%s skipped (status: %s)', ids{k}, st)); continue
        end
        try, L = slreq.createLink(c, r); L.Type = 'Implement';
        catch e, note(['link ' c.Name ' -> ' ids{k}], e); end
    end
end

function linkStudy(c, relPath, label)
    % queued: study links are made after the first save (they need the model file)
    q = ARCH_STUDIES();
    q(end+1, :) = {c, relPath, label};
    ARCH_STUDIES(q);
end

function q = ARCH_STUDIES(newQ)
    persistent Q
    if isempty(Q), Q = cell(0, 3); end
    if nargin, Q = newQ; end
    q = Q;
end

function flushStudies(~)
    q = ARCH_STUDIES();
    for k = 1:size(q, 1)
        [c, relPath, label] = q{k, :};
        if ~isfile(proj_path(relPath))
            note(['study link ' c.Name], MException('a:b', '%s not found', relPath)); continue
        end
        try
            req = rmi('createempty');
            req.reqsys = 'other';
            req.doc = fullfile('..', strrep(relPath, '/', filesep));
            req.description = ['Trade study: ' label];
            rmi('cat', c.SimulinkHandle, req);
        catch e, note(['study link ' c.Name ' -> ' relPath], e); end
    end
    ARCH_STUDIES(cell(0, 3));
end

function arrangeAll(mdl)
    % auto-layout every level, including inactive variant choices
    p = [{mdl}; find_system(mdl, 'LookUnderMasks', 'all', 'MatchFilter', @Simulink.match.allVariants, 'BlockType', 'SubSystem')];
    for k = 1:numel(p)
        try, Simulink.BlockDiagram.arrangeSystem(p{k}); catch, end
    end
end

function ifc = mkIface(dict, name, elems)
    ifc = [];
    try
        ifc = addInterface(dict, name);
        for k = 1:size(elems, 1)
            args = {'Type', elems{k,2}};
            if ~isempty(elems{k,3}), args = [args, {'Units', elems{k,3}}]; end %#ok<AGROW>
            addElement(ifc, elems{k,1}, args{:});
        end
    catch e, note(['interface ' name], e); end
end

function cp = port(comp, name, dir, ifc)
    % component port on comp (created if missing); on a variant the port is
    % also added to every choice, since choices connect by port name
    cp = safePort(comp, name);
    if ~isempty(cp), return, end
    try
        ap = addPort(comp.Architecture, name, dir);
        if ~isempty(ifc), setInterface(ap, ifc); end
        if isa(comp, 'systemcomposer.arch.VariantComponent')
            cs = getChoices(comp);
            for i = 1:numel(cs)
                if isempty(safePort(cs(i), name))
                    cap = addPort(cs(i).Architecture, name, dir);
                    if ~isempty(ifc), setInterface(cap, ifc); end
                end
            end
        end
        cp = safePort(comp, name);
    catch e, note(['port ' name ' on ' comp.Name], e); cp = [];
    end
end

function cp = safePort(comp, name)
    try, cp = getPort(comp, name); catch, cp = []; end
end

function wire(src, sname, dst, dname, ifc)
    % connect two sibling components
    a = port(src, sname, 'out', ifc);
    b = port(dst, dname, 'in', ifc);
    if isempty(a) || isempty(b), return, end
    try, connect(a, b);
    catch e, note(sprintf('connect %s.%s -> %s.%s', src.Name, sname, dst.Name, dname), e); end
end

function up(child, parent, name, dir, ifc)
    % carry a child's port out to its parent's boundary
    cp = port(child, name, dir, ifc);
    pp = port(parent, name, dir, ifc);
    if isempty(cp) || isempty(pp), return, end
    try
        ps = parent.Architecture.Ports;
        bp = ps(strcmp({ps.Name}, name));
        if strcmp(dir, 'out'), connect(cp, bp); else, connect(bp, cp); end
    catch e, note(sprintf('route %s.%s to %s boundary', child.Name, name, parent.Name), e); end
end

function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
