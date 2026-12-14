%STUDY_COMBAT_RADIUS Strike combat radius vs TOGW and tank fill (supports SYS-023,
%   SUB-014). Disciplines: mission analysis, weights (OEW growth with TOGW),
%   geometry (fixed 320 ft^2 wing sets tank volume). Selected: ~510 nm.
cruise_nm = 350:50:650;                 % each cruise leg; radius ~ cruise + 50 nm dash + climb
n = numel(cruise_nm); R = nan(1,n); TOGW = nan(1,n); fill = nan(1,n);
for k = 1:n
    jp = perf_variantJson(@(j) perf_setSegments(j, 'cruise', 'distance_nm', cruise_nm(k)), sprintf('cruise%03d', cruise_nm(k)));
    r = perf_size(jp);
    R(k) = r.radius_nm; TOGW(k) = r.W_TO; fill(k) = r.fuel_loaded / r.capacity;
end
res = table(R', TOGW', 100*fill', 'VariableNames', {'Radius_nm','TOGW_lb','TankFill_pct'});
disp(res)
figure('Name','Combat radius trade');
yyaxis left;  plot(R, TOGW, 'o-'); ylabel('TOGW (lb)');
yyaxis right; plot(R, 100*fill, 's-'); ylabel('Fuel loaded / tank capacity (%)'); yline(100,':');
xlabel('Strike combat radius (nm)'); grid on; title('PSC combat radius trade');
xline(500,'--','Threshold'); xline(700,'--','Objective');
% Decision: the PSC meets 500 nm; the fixed wing's tank fills before 700 nm, so
% the objective would need a larger fuselage tank and higher TOGW and cost.
