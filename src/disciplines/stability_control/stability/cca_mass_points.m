function P = cca_mass_points(ac)
%CCA_MASS_POINTS  Weight and CG of X2 at each point of the strike mission,
%   from the point-mass table src/data/aircraft/x2_mass_table.csv.
%
%   P(k).name, P(k).W (lb), P(k).x_cg (ft from the nose), P(k).cg_mac (fraction of MAC)
%
%   Fuel is burned from every tank in proportion to its load. The fuel burns
%   are the ones used for the CoDR slide 30 CG chart: 2,068 lb outbound and
%   2,084 lb on the return, which leaves 1,364 lb (close to the 1,379 lb
%   reserve on CoDR slide 50).

T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
W = T.weight_lb;
x = T.x_cg_ft;
fuel = startsWith(T.item, 'Fuel_');
store = startsWith(T.item, 'Store_');
W_fuel = sum(W(fuel)); % 5,516 lb (CoDR slide 50)

burn_out = 2068; % lb, outbound fuel (slide 30 chart)
burn_back = 2084; % lb, return fuel (slide 30 chart)

% gear extended for landing: strut stations of the gear geoms in X2_V3.vsp3
x_gear = x;
x_gear(strcmp(T.item, 'LG_NoseGear')) = 6.6; % ft, retracted 6.26
x_gear(strcmp(T.item, 'LG_MainGear')) = 22.63; % ft, retracted 23.18

names = {'Takeoff', 'Before release', 'After release', 'Landing', 'Bring-back'};
f_left = [1, 1 - burn_out/W_fuel, 1 - burn_out/W_fuel, 1 - (burn_out + burn_back)/W_fuel, 1 - (burn_out + burn_back)/W_fuel]; % fraction of fuel left
stores_on = [1, 1, 0, 0, 1];
gear_down = [0, 0, 0, 1, 1];

for k = 1:5
    w = W;
    w(fuel) = W(fuel)*f_left(k);
    w(store) = W(store)*stores_on(k);
    xk = x;
    if gear_down(k) == 1
        xk = x_gear;
    end
    P(k).name = names{k};
    P(k).W = sum(w);
    P(k).x_cg = sum(w.*xk)/sum(w);
    P(k).cg_mac = (P(k).x_cg - ac.x_mac_LE)/ac.cbar;
end
end
