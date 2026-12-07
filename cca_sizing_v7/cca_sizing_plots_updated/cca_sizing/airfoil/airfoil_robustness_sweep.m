function [table_out, curves] = airfoil_robustness_sweep(sections, plot_it)
%AIRFOIL_ROBUSTNESS_SWEEP  Compare several NACA 4-digit sections' Cl_alpha,
%   alpha0 and Cm_c4, as a robustness cross-check on the thickness/camber
%   assumption CcaGeom/CcaAero make for the (actual, transonic supercritical)
%   wing section.
%
%   table_out = airfoil_robustness_sweep(sections, plot_it)
%
%   sections   cellstr/string array of 4-digit designations, e.g.
%              ["0008","0010","0012","2410","2412","4412"]. Default spans
%              a thickness range bracketing a typical transonic root/tip
%              t/c (6-12%) at zero and moderate camber.
%   plot_it    true to also plot CL vs alpha for every section. Default true.
%
%   Returns a table with one row per section: CLa_per_rad, alpha0_deg,
%   Cm_c4_mean, max_CL_CP_mismatch_pct (the validity flag for that case).
%
%   WHY THIS MATTERS FOR THE SIZING CODE: CcaAero assumes a small camber
%   (m~0.02, p~0.4) thin-airfoil-equivalent section when it builds the VLM
%   mesh, standing in for the real transonic supercritical airfoil (whose
%   exact camber/thickness is proprietary/undetermined at this stage). This
%   sweep shows how much Cl_alpha, alpha0 and Cm_c4 actually move across a
%   reasonable family of 4-digit sections, i.e. how sensitive the whole
%   sizing result is to that stand-in assumption.

    arguments
        sections = ["0006","0008","0010","0012","2408","2410","2412","4412"]
        plot_it (1,1) logical = true
    end

    n = numel(sections);
    curves = table();     % long-form CL vs alpha per section (data behind the plot)
    CLa = zeros(n,1); a0 = zeros(n,1); Cmc4 = zeros(n,1); mism = zeros(n,1);

    if plot_it
        figure('Name', 'Airfoil robustness sweep', 'Color', 'w', 'Position', [100 100 1150 460]);
        ax1 = subplot(1,2,1);  hold(ax1, 'on');
        % color by camber (00xx blue, 24xx green, 44xx red), lighter = thinner
        base = containers.Map({'0','2','4'}, {[0.15 0.40 0.70], [0.20 0.60 0.20], [0.80 0.20 0.20]});
        styles = {'-', '--', ':', '-.'};
    end

    for i = 1:n
        r = naca_panel_method(sections(i), -6:1:10, 160, false);
        CLa(i)  = r.CLa_per_rad;
        a0(i)   = r.alpha0_deg;
        Cmc4(i) = r.Cm_c4_mean;
        mism(i) = r.max_CL_CP_mismatch_pct;
        curves = [curves; table(repmat(string(sections(i)), numel(r.alpha_deg), 1), r.alpha_deg(:), r.CL_kj(:), ...
            'VariableNames', {'section','alpha_deg','CL_kj'})]; %#ok<AGROW>

        if plot_it
            sec = char(sections(i));
            if isKey(base, sec(1)), c = base(sec(1)); else, c = [0.4 0.4 0.4]; end
            fam = find(cellfun(@(z) z(1) == sec(1), cellstr(string(sections(1:i)))));
            lstyle = styles{mod(numel(fam) - 1, numel(styles)) + 1};
            plot(ax1, r.alpha_deg, r.CL_kj, lstyle, 'Color', c, 'LineWidth', 1.8, ...
                'DisplayName', ['NACA ' sec]);
        end
    end

    if plot_it
        set(ax1, 'FontSize', 10, 'Box', 'off', 'XGrid', 'on', 'YGrid', 'on', ...
            'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, 'TickDir', 'out');
        xlabel(ax1, '\alpha [deg]'); ylabel(ax1, 'C_L (incompressible, inviscid)');
        title(ax1, 'Lift curves, NACA 4-digit panel method');
        legend(ax1, 'Location', 'northwest', 'FontSize', 8);
        hold(ax1, 'off');

        % summary: how much each section moves the lift slope and zero-lift angle
        ax2 = subplot(1,2,2);
        yyaxis(ax2, 'left');
        bar(ax2, 1:n, CLa, 0.55, 'FaceColor', [0.55 0.75 0.90], 'EdgeColor', 'none');
        ylabel(ax2, 'Lift-curve slope C_{L\alpha} [1/rad]');
        ylim(ax2, [0.95*min([CLa; 2*pi]), 1.02*max([CLa; 2*pi])]);
        hold(ax2, 'on');
        plot(ax2, [0.4 n+0.6], [2*pi 2*pi], ':', 'Color', [0.15 0.40 0.70], 'LineWidth', 1.3);
        text(ax2, n+0.55, 2*pi, 'thin-airfoil 2\pi', 'HorizontalAlignment', 'right', ...
            'VerticalAlignment', 'bottom', 'FontSize', 8, 'Color', [0.15 0.40 0.70]);
        yyaxis(ax2, 'right');
        plot(ax2, 1:n, a0, 'd', 'MarkerSize', 8, 'MarkerFaceColor', [0.80 0.20 0.20], ...
            'MarkerEdgeColor', [0.80 0.20 0.20]);
        ylabel(ax2, 'Zero-lift angle \alpha_0 [deg]');
        set(ax2, 'XTick', 1:n, 'XTickLabel', cellstr(string(sections(:))), 'FontSize', 10, ...
            'Box', 'off', 'YGrid', 'on', 'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, 'TickDir', 'out');
        ax2.YAxis(1).Color = [0.15 0.40 0.70];  ax2.YAxis(2).Color = [0.80 0.20 0.20];
        xlim(ax2, [0.4 n+0.6]);
        xlabel(ax2, 'NACA section');
        title(ax2, 'Slope (bars) and zero-lift angle (diamonds) by section');
        hold(ax2, 'off');
    end

    table_out = table(sections(:), CLa, a0, Cmc4, mism, ...
        'VariableNames', {'section','CLa_per_rad','alpha0_deg','Cm_c4_mean','max_mismatch_pct'});

    disp(table_out);
end
