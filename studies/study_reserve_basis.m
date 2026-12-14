%STUDY_RESERVE_BASIS Recovery reserve basis (supports SYS-015, SUB-014, SYS-062).
%   Compares the team basis (25% of loaded fuel) with the strict RFP reading
%   (25% of maximum fuel weight) and finds the TOGW cost of the strict basis.
base = perf_PSC();
target = 0.25 * base.capacity;
f = [0.25 0.26 0.27 0.28 0.29];
n = numel(f); res = nan(n,4);
for k = 1:n
    jp = perf_variantJson(@(j) setfield(j, 'weights', setfield(j.weights, 'reserve_fuel_frac_of_loaded', f(k))), ...
        sprintf('res%02d', round(100*f(k))));   %#ok<SFLD>
    r = perf_size(jp);
    res(k,:) = [f(k), r.reserve, r.W_TO, r.radius_nm];
end
T = array2table(res, 'VariableNames', {'ReserveFracOfLoaded','Reserve_lb','TOGW_lb','Radius_nm'});
disp(T)
k = find(T.Reserve_lb >= target, 1);
fprintf('25%% of max fuel = %.0f lb. Smallest fraction meeting it: %.2f -> TOGW %.0f lb (+%.0f lb).\n', ...
    target, T.ReserveFracOfLoaded(k), T.TOGW_lb(k), T.TOGW_lb(k) - base.W_TO);
