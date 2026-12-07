function fig = plot_matching_diagram(WS_vec, TW_curves, names, WS_max_landing, WS_design, TW_design, opts)
%PLOT_MATCHING_DIAGRAM  T/W (SL static) vs W/S matching diagram: the
%   constraint curves, the landing W/S cap (vertical line), the feasible
%   region (shaded: above every curve and left of the cap) and the design
%   point.
%
%   fig = plot_matching_diagram(WS_vec, TW_curves, names, WS_max_landing, ...
%                               WS_design, TW_design, opts)
%
%   WS_design, TW_design  the red star. run_demo.m passes the aircraft's
%                         actual wing loading and the T/W the constraints
%                         require there (a point on the feasible boundary).
%   opts (all optional)
%     .TW_avail       installed engine T/W; drawn as a dotted line if it fits
%                     on the axes, otherwise as an arrow + "(off scale)" label
%     .engine_label   name for that label (default 'Installed engine')
%     .point_label    legend text for the star (default 'Design point')
%     .landing_label  legend text for the cap (default 'Landing W/S cap')
%     .title          plot title (default: none)

    arguments
        WS_vec (1,:) double
        TW_curves cell
        names (1,:) cell
        WS_max_landing (1,1) double
        WS_design (1,1) double
        TW_design (1,1) double
        opts struct = struct()
    end

    TW_avail  = optget(opts, 'TW_avail', NaN);
    eng_label = optget(opts, 'engine_label', 'Installed engine');
    pt_label  = optget(opts, 'point_label', 'Design point');
    ld_label  = optget(opts, 'landing_label', 'Landing W/S cap');
    ttl       = optget(opts, 'title', '');

    stacked = zeros(numel(TW_curves), numel(WS_vec));
    for k = 1:numel(TW_curves), stacked(k,:) = TW_curves{k}(:)'; end
    TW_env = max(stacked, [], 1);

    % y range from the constraint curves (installed T/W can be off scale)
    y_top = 1.25*max([stacked(:); TW_design]);
    y_top = ceil(y_top/0.05)*0.05;

    fig = figure('Name', 'Matching Diagram', 'Color', 'w', 'Position', [100 100 900 520]);
    ax = gca;  hold(ax, 'on');
    set(ax, 'FontSize', 11, 'Box', 'off', 'XGrid', 'on', 'YGrid', 'on', ...
        'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, 'Layer', 'top', 'TickDir', 'out');

    h = gobjects(0);  lab = {};

    % feasible region: above every curve and left of the landing cap
    feas = WS_vec <= WS_max_landing;
    xf = WS_vec(feas);  yf = min(TW_env(feas), y_top);
    h(end+1) = fill([xf, fliplr(xf)], [yf, y_top*ones(size(yf))], [0.85 0.93 0.85], ...
        'FaceAlpha', 0.6, 'EdgeColor', 'none');
    lab{end+1} = 'Feasible region';

    for k = 1:numel(TW_curves)
        h(end+1) = plot(WS_vec, TW_curves{k}, '-', 'LineWidth', 2.2, ...
            'Color', curve_color(names{k}, k)); %#ok<AGROW>
        lab{end+1} = char(names{k}); %#ok<AGROW>
    end

    h(end+1) = plot([WS_max_landing WS_max_landing], [0 y_top], '--', ...
        'Color', [0.2 0.2 0.2], 'LineWidth', 2);
    lab{end+1} = ld_label;

    % installed engine T/W: a line if on scale, an arrow if off scale
    if isfinite(TW_avail)
        if TW_avail <= y_top
            plot([WS_vec(1) WS_vec(end)], [TW_avail TW_avail], ':', ...
                'Color', [0.3 0.3 0.3], 'LineWidth', 1.6, 'HandleVisibility', 'off');
            text(WS_vec(1) + 0.02*(WS_vec(end) - WS_vec(1)), TW_avail, ...
                sprintf('%s installed T/W = %.2f', eng_label, TW_avail), ...
                'VerticalAlignment', 'bottom', 'FontSize', 11, 'Color', [0.2 0.2 0.2]);
        else
            y0 = TW_design + 0.04*y_top;  y1 = 0.97*y_top;
            plot([WS_design WS_design], [y0 y1], '-', 'Color', [0.2 0.2 0.2], ...
                'LineWidth', 1.3, 'HandleVisibility', 'off');
            plot(WS_design, y1, '^', 'MarkerSize', 7, 'MarkerFaceColor', [0.2 0.2 0.2], ...
                'MarkerEdgeColor', [0.2 0.2 0.2], 'HandleVisibility', 'off');
            text(WS_design + 0.012*(WS_vec(end) - WS_vec(1)), 0.95*y_top, ...
                sprintf('%s installed T/W = %.2f (off scale)', eng_label, TW_avail), ...
                'VerticalAlignment', 'top', 'FontSize', 11, 'Color', [0.2 0.2 0.2]);
        end
    end

    h(end+1) = plot(WS_design, TW_design, 'p', 'MarkerSize', 18, ...
        'MarkerFaceColor', [0.95 0.05 0.05], 'MarkerEdgeColor', [0.95 0.05 0.05]);
    lab{end+1} = pt_label;

    xlim([WS_vec(1) WS_vec(end)]);  ylim([0 y_top]);
    xlabel('Wing loading, W/S [lbf/ft^2]');
    ylabel('Thrust-to-weight, T/W (sea-level static)');
    if ~isempty(ttl), title(ttl, 'Interpreter', 'none'); end
    legend(h, lab, 'Location', 'northoutside', 'NumColumns', 3, ...
        'Interpreter', 'none', 'FontSize', 10);
    hold(ax, 'off');
end

function c = curve_color(name, k)
%CURVE_COLOR  Fixed color per constraint so plots match across aircraft.
    switch char(name)
        case 'cruise_30kft',              c = [0.15 0.40 0.70];
        case 'dash_M0p8_SL_strike',       c = [0.50 0.20 0.75];
        case 'climb_SL',                  c = [0.20 0.60 0.20];
        case 'catapult_takeoff',          c = [0.20 0.70 0.90];
        case 'dash_M0p8_30kft_RFP',       c = [0.85 0.33 0.10];
        case 'dash_M0p85_30kft_teamgoal', c = [0.93 0.69 0.13];
        otherwise
            cl = lines(max(k, 7));  c = cl(k,:);
    end
end

function v = optget(s, f, d)
    if isfield(s, f) && ~isempty(s.(f)), v = s.(f); else, v = d; end
end
