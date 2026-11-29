%------------------------Do not run this------------------
% 
% xVector = D.tileData.EastingGrid(1, :);
% yVector = D.tileData.NorthingGrid(:, 1);
% 
% figure('Color', 'white');
% % Pass xVector and yVector so the axes show real UTM/State Plane coordinates
% imagesc(xVector, yVector, D.tileData.ElevationGrid);
% set(gca, 'YDir', 'normal'); % Ensures North points up correctly
% axis image;
% colorbar;
% colormap(terrain); % 'terrain' or 'parula' work great for elevation
% title('2D Elevation Map');
% xlabel('Easting (m)');
% ylabel('Northing (m)');
% 
% hold on;
% scatter(D.tileData.Veg.VegEasting, D.tileData.Veg.VegNorthing, 5, 'green', 'filled');
% hold off;

%---------------Script to run it faster with contours
% 
% figure('Color', 'white');
% 
% % 1. Fast background elevation raster (handles the heavy lifting instantly)
% imagesc(D.tileData.EastingGrid(1, :), D.tileData.NorthingGrid(:, 1), D.tileData.ElevationGrid);
% set(gca, 'YDir', 'normal');
% axis image;
% colorbar;
% hold on;
% 
% % 2. Clean, sparse vector contour lines overlaid on top (using a downsampled step for speed)
% step = 1; 
% contour(D.tileData.EastingGrid(1, 1:step:end), ...
%     D.tileData.NorthingGrid(1:step:end, 1), ...
%     D.tileData.ElevationGrid(1:step:end, 1:step:end), ...
%     25, 'LineColor', 'k', 'LineWidth', 0.5); % 10 black topo lines
% 
% hold off;
% title('Hybrid Map: Fast Raster Base + Vector Contours');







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

cb2 = colorbar(ax2);
cb2.Label.String = 'Signal Strength (brighter = stronger)';

% Transparent axes
set(ax2, 'Color', 'none', ...
    'XColor', 'none', 'YColor', 'none', ...
    'XTick', [], 'YTick', []);

axis(ax2, 'image');
xlim(ax2, xlim(ax));
ylim(ax2, ylim(ax));

linkaxes([ax, ax2]);
