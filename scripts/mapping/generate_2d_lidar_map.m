% 1. Load tile data into a container structure
D = load('C:\Users\sevas\Documents\MATLAB\CONDOR\data\processed_lidar_tiles\tile_20610_59175_20655_59220.mat');

% 2. Extract grids
X = D.tileData.EastingGrid;
Y = D.tileData.NorthingGrid;
Z = D.tileData.ElevationGrid;

% 3. Create figure and explicit axes handle
fig = figure('Color', 'white');
ax = axes(fig);

% 4. Plot filled contours and optional overlay lines onto ax
contourf(ax, X, Y, Z, 20, 'LineColor', 'none');
hold(ax, 'on');
contour(ax, X, Y, Z, 20, 'k', 'LineWidth', 0.35); % Comment out if you only want filled contours
hold(ax, 'off');


% 5. Create RSSI trail overlay
ax2 = axes(fig);

signal_data = D.tileData.Signal_strength;

% Find cells containing RSSI measurements
[northing_idx, easting_idx] = find(~isnan(signal_data));

% Get geographic coordinates of those cells
rssi_easting = X(sub2ind(size(X), northing_idx, easting_idx));
rssi_northing = Y(sub2ind(size(Y), northing_idx, easting_idx));

rssi_values = signal_data(~isnan(signal_data));

% Normalize RSSI to brightness (0 to 1)
brightness = (rssi_values - (-120)) / (-40 - (-120));
brightness = max(0, min(1, brightness));

% Plot individual measurement locations
scatter(ax2, rssi_easting, rssi_northing, ...
    12, brightness, 'filled');

colormap(ax2, hot);
clim(ax2, [0 1]);

% cb2 = colorbar(ax2);
% cb2.Label.String = 'Signal Strength (brighter = stronger)';

% Transparent axes
set(ax2, 'Color', 'none', ...
    'XColor', 'none', 'YColor', 'none', ...
    'XTick', [], 'YTick', []);

axis(ax2, 'image');
xlim(ax2, xlim(ax));
ylim(ax2, ylim(ax));

linkaxes([ax, ax2]);




% 6. Export axes at target resolution
ts = string(datetime('now', 'Format', 'MM-dd_HH-mm-ss'));
export_location = "./output/2D_render/2D_render_" + ts + ".png";
exportgraphics(fig, export_location, 'ContentType', 'image', 'Resolution', 1200);