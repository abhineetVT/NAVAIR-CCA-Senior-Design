%STUDY_DASH_MACH Sea-level dash Mach trade for the PSC (supports SYS-024, SYS-025).
%   Disciplines: mission analysis (fuel, TOGW), propulsion (dry thrust lapse),
%   aerodynamics (drag polar + wave drag), survivability (time inside threat
%   radar coverage). Selected option: Mach 0.90 dash capability.
M = 0.80:0.025:0.95;
n = numel(M); TOGW = nan(1,n); dashFuel = nan(1,n); exposure_min = nan(1,n); TD = nan(1,n);
for k = 1:n
    jp = perf_variantJson(@(j) perf_setSegments(j, 'dash', 'mach', M(k)), sprintf('dashM%03d', round(100*M(k))));
    r = perf_size(jp);
    L = r.log; iD = [L.type] == "dash";
    TOGW(k) = r.W_TO; dashFuel(k) = sum([L(iD).fuel_burn_lbf]); exposure_min(k) = sum([L(iD).time_min]);
    [T, D] = perf_thrustDrag(r.disc, L(find(iD,1)).W_start, 0, M(k)); TD(k) = T/D;
end
res = table(M', TOGW', dashFuel', exposure_min', TD', 'VariableNames', ...
    {'DashMach','TOGW_lb','DashFuel_lb','Exposure_min','DryThrustOverDrag'});
disp(res)
figure('Name','Dash Mach trade');
yyaxis left;  plot(M, exposure_min, 'o-'); ylabel('Time in threat coverage, 100 nm (min)');
yyaxis right; plot(M, TOGW, 's-');         ylabel('TOGW (lb)');
xlabel('Sea-level dash Mach'); grid on; title('PSC dash Mach trade');
xline(0.80,'--','Threshold'); xline(0.90,'--','Objective / selected');
% Decision: M0.90 cuts exposure ~11% vs M0.80 for a small TOGW increase, with
% dry thrust still well above drag; above ~M0.93 wave drag grows quickly.
