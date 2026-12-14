%STUDY_MISSION_STRIKE_VS_A2A  CCA trade study: Strike vs Air-to-Air.
%   Team 11, Navy CCA RFP (2026-2027). MATLAB version of missionanalysis.py.
%
%   Monte Carlo simulation that runs both missions through the F2T2EA kill
%   chain (Find, Fix, Track, Target, Engage, Assess) and scores them on the
%   team's 5 pillars.
%
%   The Pk's, threat numbers and weapon costs are placeholder values picked so
%   the simulation would run. They are NOT real data. Weapon loadouts are from
%   the RFP and the $30M unit cost is from the PRM 2 cost basis slide.
%
%   Run it with: study_mission_strike_vs_A2A
%   Saves 4 plots (1_ to 4_ .png) to studies/results (or this folder if the
%   project is not open). Needs only base MATLAB (no toolboxes); random draws
%   use MATLAB's generator, so numbers differ slightly from the Python run.

clear; close all;

%% Inputs
N_TRIALS      = 200000;   % how many packages are simulated per mission
PACKAGE_SIZE  = 4;        % number of CCA flying together
CAMPAIGN_DAYS = 30;       % length of the campaign for the sustainability calc
CCA_COST      = 30.0;     % $M per CCA (PRM 2 threshold number)

% Find, Fix and Track all depend on the sensors, and both missions use the
% same airframe and avionics, so they get the same values.
P_SENSOR = 0.87 * 0.85 * 0.83;

% Mission inputs. qty = number of weapons (RFP: 2x AIM-120D for A2A, 4x SDB-II
% for strike). pk = single-shot Pk. w_cost = $M per weapon. Target ID is easier
% for strike (fixed GPS target), but confirming the kill (assess) is easier for
% A2A. threats = average number of times the CCA is engaged; p_loss = chance
% each engagement shoots it down.
M(1) = struct('name', "Air-to-Air", 'qty', 2, 'pk', 0.75, 'w_cost', 1.20, ...
              'p_target', 0.85, 'p_assess', 0.90, 'threats', 1.4, 'p_loss', 0.15);
M(2) = struct('name', "Strike",     'qty', 4, 'pk', 0.85, 'w_cost', 0.15, ...
              'p_target', 0.92, 'p_assess', 0.85, 'threats', 2.2, 'p_loss', 0.10);

% How much each pillar matters (must add up to 1)
PILLARS = ["Lethality", "Survivability", "Sustainability", "Cost-Effectiveness", "Affordability"];
WEIGHTS = [0.30, 0.10, 0.20, 0.30, 0.10];
LOWER_IS_BETTER = [false, false, true, true, true];   % smaller number is better

C = struct('CCA_COST', CCA_COST, 'CAMPAIGN_DAYS', CAMPAIGN_DAYS, 'P_SENSOR', P_SENSOR);

rng(42);   % fixed seed so results repeat every run

% Output folder
outDir = fileparts(mfilename('fullpath'));
if exist('proj_path', 'file') == 2
    outDir = proj_path('studies', 'results');
end
if ~exist(outDir, 'dir'), mkdir(outDir); end

names  = [M.name];
colors = [0.12 0.47 0.71; 1.00 0.50 0.05];   % blue, orange

%% Monte Carlo for both missions
R = zeros(numel(M), numel(PILLARS));          % rows = missions, columns = pillars
for i = 1:numel(M)
    R(i, :) = simulate(M(i), PACKAGE_SIZE, N_TRIALS, C);
end

%% Plot 1: raw results for each pillar
units = ["P(package kill)", "Return rate", "Fleet for 30-day campaign", "$M per mission kill"];
f1 = figure('Position', [100 100 1500 400]);
tiledlayout(1, 4);
for j = 1:4
    nexttile;
    b = bar(categorical(names, names), R(:, j), 'FaceColor', 'flat');
    b.CData = colors;
    if R(1, j) < 2, fmt = '%.3f'; else, fmt = '%.1f'; end
    text(1:2, R(:, j), compose(fmt, R(:, j)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
    if LOWER_IS_BETTER(j), better = "lower"; else, better = "higher"; end
    title(sprintf('%s\n(%s is better)', PILLARS(j), better));
    ylabel(units(j));
end
sgtitle(sprintf('Pillar results, package of %d CCA at $%.0fM/unit', PACKAGE_SIZE, CCA_COST));
exportgraphics(f1, fullfile(outDir, '1_pillar_results.png'), 'Resolution', 150);

%% Plot 2: weighted score, stacked to show which pillar helps the most
S = score(R, WEIGHTS, LOWER_IS_BETTER);   % weighted score per mission and pillar
totals = sum(S, 2);
f2 = figure('Position', [100 100 700 500]);
bar(categorical(names, names), S, 'stacked');
hold on;
for i = 1:numel(names)
    text(i, totals(i) + 0.01, sprintf('%.3f', totals(i)), 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom', 'FontWeight', 'bold');
end
ylim([0 1.1]);
ylabel('Weighted score (1.0 = best on every pillar)');
title(sprintf('Weighted decision: margin %.3f', abs(totals(names == "Strike") - totals(names == "Air-to-Air"))));
legend(compose("%s (w=%.2f)", PILLARS', WEIGHTS'), 'Location', 'southoutside', 'NumColumns', 2, 'FontSize', 8);
exportgraphics(f2, fullfile(outDir, '2_weighted_decision.png'), 'Resolution', 150);

%% Plot 3: does strike still win with different weights?
% 10,000 random weight sets that add up to 1 (Dirichlet(1,...,1) sampled as
% normalized exponentials, so no toolbox is needed).
E = -log(rand(10000, numel(WEIGHTS)));
randomWeights = E ./ sum(E, 2);
scoreDiff = zeros(size(randomWeights, 1), 1);
for k = 1:size(randomWeights, 1)
    Sk = score(R, randomWeights(k, :), LOWER_IS_BETTER);
    scoreDiff(k) = sum(Sk(names == "Strike", :)) - sum(Sk(names == "Air-to-Air", :));
end
strikeWinPct = 100 * mean(scoreDiff > 0);

f3 = figure('Position', [100 100 700 450]);
histogram(scoreDiff, 60, 'FaceColor', colors(2, :), 'FaceAlpha', 0.8);
xline(0, 'k--');   % right of this line = strike wins
xlabel('Strike score minus Air-to-Air score');
ylabel('Number of random weightings');
title(sprintf('Weight sensitivity: Strike wins %.0f%% of 10,000 random weightings', strikeWinPct));
exportgraphics(f3, fullfile(outDir, '3_weight_sensitivity.png'), 'Resolution', 150);

%% Plot 4: how many CCA should be in a strike package?
sizes = 1:8;
pKills = zeros(size(sizes));
costPerKill = zeros(size(sizes));
strike = M([M.name] == "Strike");
for k = sizes
    r = simulate(strike, k, 50000, C);
    pKills(k) = r(1);
    costPerKill(k) = r(4);
end

f4 = figure('Position', [100 100 800 450]);
yyaxis left
plot(sizes, pKills, 'o-', 'Color', colors(2, :), 'DisplayName', 'P(package kill)');
yline(0.90, ':', 'Color', colors(2, :), 'HandleVisibility', 'off');   % 90% goal (placeholder)
ylabel('P(package achieves \geq1 kill)');
text(sizes, pKills, compose('%.2f', pKills), 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'bottom', 'FontSize', 8);
yyaxis right
plot(sizes, costPerKill, 's--', 'Color', [0.5 0.5 0.5], 'DisplayName', '$M per mission kill');
ylabel('$M per mission kill (lower is better)');
xlabel('Strike package size (# CCA)');
title('Strike package sizing: lethality gain vs cost per kill');
legend('Location', 'southeast');
exportgraphics(f4, fullfile(outDir, '4_strike_package_size.png'), 'Resolution', 150);

%% Print results
fprintf('Results for a %d-ship package:\n', PACKAGE_SIZE);
for i = 1:numel(M)
    fprintf('  %-11s P(kill)=%.3f  survival=%.3f  fleet=%.1f  $M/kill=%.1f  score=%.3f\n', ...
        names(i), R(i,1), R(i,2), R(i,3), R(i,4), totals(i));
end
fprintf('Strike wins %.1f%% of random weightings\n', strikeWinPct);
fprintf('\nStrike package size:\n');
for k = sizes
    fprintf('  %d-ship: P(kill)=%.3f  $M/kill=%.1f\n', k, pKills(k), costPerKill(k));
end

%% ------------------------------------------------------------------------
function r = simulate(m, packageSize, nTrials, C)
%SIMULATE One Monte Carlo run. Returns the 5 pillars in PILLARS order:
%   [Lethality, Survivability, Sustainability, Cost-Effectiveness, Affordability]
    sz = [nTrials, packageSize];   % each row is one package, each column one CCA

    % Find, Fix, Track, Target all have to work
    chainWorks = rand(sz) < C.P_SENSOR * m.p_target;

    % Engage: shoot-look-shoot. firstHit = shot number of the first hit
    % (geometric distribution, support 1, 2, ...), drawn by inverse transform.
    firstHit = ceil(log(rand(sz)) ./ log(1 - m.pk));
    firstHit = max(firstHit, 1);
    shotsFired = chainWorks .* min(firstHit, m.qty);

    % Assess: only a confirmed kill counts
    killed = chainWorks & (firstHit <= m.qty) & (rand(sz) < m.p_assess);

    % Survivability: Poisson number of engagements, any one can kill the CCA.
    % P(lost | n engagements) = 1 - (1 - p_loss)^n
    nEng = poissonDraw(m.threats, sz);
    lost = rand(sz) < 1 - (1 - m.p_loss) .^ nEng;

    pKill = mean(any(killed, 2));          % package succeeds if any CCA kills
    survival = 1 - mean(lost(:));

    % cost per kill = (weapons used + aircraft lost) / chance of a kill
    weaponsCost = mean(sum(shotsFired, 2)) * m.w_cost;
    attritionCost = mean(sum(lost, 2)) * C.CCA_COST;

    r = [pKill, ...
         survival, ...
         packageSize * (1 + (1 - survival) * C.CAMPAIGN_DAYS), ...   % fleet needed for 30 days
         (weaponsCost + attritionCost) / pKill, ...
         C.CCA_COST];                                                % same jet for both: always a tie
end

function S = score(R, w, lowerIsBetter)
%SCORE Divide each mission by the best one so the winner of each pillar gets
%   1.0, then multiply by the weight. R is missions x pillars.
    S = zeros(size(R));
    for j = 1:size(R, 2)
        if lowerIsBetter(j)
            S(:, j) = min(R(:, j)) ./ R(:, j) * w(j);
        else
            S(:, j) = R(:, j) ./ max(R(:, j)) * w(j);
        end
    end
end

function n = poissonDraw(lambda, sz)
%POISSONDRAW Poisson random numbers (Knuth's method), no toolbox needed.
    L = exp(-lambda);
    n = zeros(sz);
    p = rand(sz);
    active = p > L;
    while any(active(:))
        n(active) = n(active) + 1;
        p(active) = p(active) .* rand(nnz(active), 1);
        active = p > L;
    end
end
