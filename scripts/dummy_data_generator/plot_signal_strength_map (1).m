%% plot_signal_strength_map.m
% Reads the trail CSV (UTM easting/northing, timestamps, elevation, signal
% strength in dBm) and creates:
%   Figure 1: map colored by signal strength with hourly markers, plus
%             signal-vs-time and elevation-vs-time panels.
%   Figure 2: (optional) 3D view of the trail, height = elevation,
%             color = signal strength, with hourly markers.
%
% Expected CSV columns:
%   point, timestamp, easting_m, northing_m, utm_zone, elevation_m,
%   signal_strength_dBm
%
% Requires MATLAB R2019b or newer (tiledlayout). No toolboxes needed.

clear; clc; close all;

%% ---- User settings ----------------------------------------------------
csvFile     = 'Condor_Gulch_High_Peaks_Loop_UTM.csv';
cmapName    = 'turbo';   % falls back to 'parula' on older releases
markerSize  = 14;        % size of the colored signal dots on the map
show3D      = true;      % create the 3D figure
vertExag    = 2;         % vertical exaggeration in the 3D view
saveFigures = false;     % set true to export PNGs
outputPng   = 'signal_strength_map.png';
output3dPng = 'signal_strength_3d.png';

%% ---- Load data --------------------------------------------------------
T = readtable(csvFile, 'TextType', 'string');

t = T.timestamp;
if ~isdatetime(t)
    t = datetime(t, 'InputFormat', 'yyyy-MM-dd HH:mm:ss');
end
E    = T.easting_m;
N    = T.northing_m;
Z    = T.elevation_m;
sig  = T.signal_strength_dBm;
zoneLabel = string(T.utm_zone(1));
nPts = height(T);

%% ---- Hourly marks -----------------------------------------------------
firstHour = dateshift(t(1), 'start', 'hour');
if firstHour < t(1)
    firstHour = firstHour + hours(1);
end
hourMarks = (firstHour:hours(1):t(end))';

tsec    = seconds(t - t(1));
markSec = seconds(hourMarks - t(1));
hourIdx = round(interp1(tsec, (1:nPts)', markSec, 'nearest'));
hourStr = cellstr(datestr(hourMarks, 'HH:MM')); %#ok<DATST>

% Colormap with fallback for older releases
try
    cmap = feval(cmapName, 256);
catch
    cmap = parula(256);
end
sigLim = [min(sig) max(sig)];

%% ---- Figure 1: map + time series -------------------------------------
fig1 = figure('Color', 'w', 'Position', [100 50 900 1050]);
tl   = tiledlayout(fig1, 4, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, 'Signal Strength Along Trail', 'FontWeight', 'bold');

% --- Map panel (top half) ---
ax1 = nexttile(tl, 1, [2 1]);
hold(ax1, 'on');
plot(ax1, E, N, '-', 'Color', [0.75 0.75 0.75], 'LineWidth', 3, ...
    'HandleVisibility', 'off');
scatter(ax1, E, N, markerSize, sig, 'filled', 'HandleVisibility', 'off');
colormap(ax1, cmap);
cb = colorbar(ax1);
cb.Label.String = 'Signal strength (dBm)';
clim(ax1, sigLim);   % use caxis(...) on releases before R2022a

hStart = plot(ax1, E(1), N(1), 'ks', 'MarkerSize', 11, ...
    'MarkerFaceColor', 'w', 'LineWidth', 1.8, 'DisplayName', 'Start/End');
hHour = plot(ax1, E(hourIdx), N(hourIdx), 'o', 'MarkerSize', 11, ...
    'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 1.8, ...
    'DisplayName', 'Hourly mark');

span   = max(max(E) - min(E), max(N) - min(N));
offset = 0.025 * span;
for k = 1:numel(hourIdx)
    i = hourIdx(k);
    text(ax1, E(i) + offset, N(i) + offset, sprintf('%s  (%.0f m)', hourStr{k}, Z(i)), ...
        'FontWeight', 'bold', 'FontSize', 10, ...
        'BackgroundColor', [1 1 1 0.85], 'EdgeColor', 'k', ...
        'Margin', 2, 'VerticalAlignment', 'bottom');
end

axis(ax1, 'equal'); grid(ax1, 'on'); box(ax1, 'on');
xlabel(ax1, sprintf('Easting (m), UTM %s', zoneLabel));
ylabel(ax1, sprintf('Northing (m), UTM %s', zoneLabel));
ax1.XAxis.Exponent = 0;  ax1.YAxis.Exponent = 0;
ax1.XAxis.TickLabelFormat = '%d';  ax1.YAxis.TickLabelFormat = '%d';
legend(ax1, [hStart hHour], 'Location', 'best');
title(ax1, 'Map view (hour labels show time and elevation)');

% --- Signal vs time ---
ax2 = nexttile(tl, 3);
hold(ax2, 'on');
plot(ax2, t, sig, '-', 'Color', [0.3 0.3 0.3], 'LineWidth', 1);
scatter(ax2, t, sig, 8, sig, 'filled');
colormap(ax2, cmap);
clim(ax2, sigLim);   % use caxis(...) on releases before R2022a
for k = 1:numel(hourMarks)
    xline(ax2, hourMarks(k), '--k', hourStr{k}, ...
        'LabelVerticalAlignment', 'bottom', ...
        'LabelHorizontalAlignment', 'left', 'FontWeight', 'bold');
end
grid(ax2, 'on'); box(ax2, 'on');
ylabel(ax2, 'Signal (dBm)');
title(ax2, 'Signal strength vs. time');
xlim(ax2, [t(1) t(end)]);

% --- Elevation vs time ---
ax3 = nexttile(tl, 4);
hold(ax3, 'on');
area(ax3, t, Z, min(Z) - 0.05*range(Z), ...
    'FaceColor', [0.85 0.85 0.85], 'EdgeColor', 'none');
scatter(ax3, t, Z, 8, sig, 'filled');
colormap(ax3, cmap);
clim(ax3, sigLim);   % use caxis(...) on releases before R2022a
for k = 1:numel(hourMarks)
    xline(ax3, hourMarks(k), '--k', hourStr{k}, ...
        'LabelVerticalAlignment', 'bottom', ...
        'LabelHorizontalAlignment', 'left', 'FontWeight', 'bold');
end
grid(ax3, 'on'); box(ax3, 'on');
xlabel(ax3, 'Time');
ylabel(ax3, 'Elevation (m)');
title(ax3, 'Elevation profile (dot color = signal strength)');
xlim(ax3, [t(1) t(end)]);
ylim(ax3, [min(Z) - 0.05*range(Z), max(Z) + 0.05*range(Z)]);

linkaxes([ax2 ax3], 'x');

%% ---- Figure 2: 3D view ------------------------------------------------
if show3D
    fig2 = figure('Color', 'w', 'Position', [150 100 950 750]);
    ax4 = axes(fig2);
    hold(ax4, 'on');

    plot3(ax4, E, N, Z, '-', 'Color', [0.75 0.75 0.75], 'LineWidth', 3, ...
        'HandleVisibility', 'off');
    scatter3(ax4, E, N, Z, markerSize, sig, 'filled', 'HandleVisibility', 'off');

    % Shadow of the track on the ground plane for depth perception
    zFloor = min(Z) - 0.1*range(Z);
    plot3(ax4, E, N, zFloor*ones(size(Z)), '-', 'Color', [0.85 0.85 0.85], ...
        'LineWidth', 1, 'HandleVisibility', 'off');

    h3Hour = plot3(ax4, E(hourIdx), N(hourIdx), Z(hourIdx), 'o', ...
        'MarkerSize', 11, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', ...
        'LineWidth', 1.8, 'DisplayName', 'Hourly mark');
    for k = 1:numel(hourIdx)
        i = hourIdx(k);
        text(ax4, E(i), N(i), Z(i) + 0.06*range(Z), hourStr{k}, ...
            'FontWeight', 'bold', 'FontSize', 10, ...
            'BackgroundColor', [1 1 1 0.85], 'EdgeColor', 'k', 'Margin', 2);
    end

    colormap(ax4, cmap);
    cb4 = colorbar(ax4);
    cb4.Label.String = 'Signal strength (dBm)';
    clim(ax4, sigLim);   % use caxis(...) on releases before R2022a

    grid(ax4, 'on'); box(ax4, 'on');
    daspect(ax4, [1 1 1/vertExag]);
    view(ax4, -35, 30);
    zlim(ax4, [zFloor max(Z) + 0.1*range(Z)]);
    xlabel(ax4, sprintf('Easting (m), UTM %s', zoneLabel));
    ylabel(ax4, sprintf('Northing (m), UTM %s', zoneLabel));
    zlabel(ax4, 'Elevation (m)');
    ax4.XAxis.Exponent = 0;  ax4.YAxis.Exponent = 0;
    ax4.XAxis.TickLabelFormat = '%d';  ax4.YAxis.TickLabelFormat = '%d';
    legend(ax4, h3Hour, 'Location', 'northeast');
    title(ax4, sprintf('3D trail view (vertical exaggeration %gx)', vertExag));
    rotate3d(ax4, 'on');
end

%% ---- Optional export --------------------------------------------------
if saveFigures
    exportgraphics(fig1, outputPng, 'Resolution', 200);
    fprintf('Saved %s\n', outputPng);
    if show3D
        exportgraphics(fig2, output3dPng, 'Resolution', 200);
        fprintf('Saved %s\n', output3dPng);
    end
end

%% ---- Console summary --------------------------------------------------
fprintf('Loaded %d points, %s to %s\n', nPts, ...
    datestr(t(1), 'HH:MM:SS'), datestr(t(end), 'HH:MM:SS')); %#ok<DATST>
fprintf('Signal range: %.1f to %.1f dBm (mean %.1f)\n', ...
    min(sig), max(sig), mean(sig));
fprintf('Elevation range: %.1f to %.1f m (gain span %.1f m)\n', ...
    min(Z), max(Z), range(Z));
