% 1. Load tile data into a container structure
D = load('./data/processed_lidar_tiles/tile_20610_59175_20655_59220.mat');

% 2. Extract grids
X = D.tileData.EastingGrid;
Y = D.tileData.NorthingGrid;
Z = D.tileData.ElevationGrid;

% 3. Create figure and explicit axes handle
fig = figure('Color', 'white');
ax = axes(fig);

% 4. Plot terrain contours
contourf(ax, X, Y, Z, 20, 'LineColor', 'none');
hold(ax, 'on');
contour(ax, X, Y, Z, 20, 'k', 'LineWidth', 0.35); % Comment out if you only want filled contours
hold(ax, 'off');

colormap(ax, parula(256));


axis(ax, 'equal');
axis(ax, 'tight');

xlabel(ax, 'Easting (ftUS)');
ylabel(ax, 'Northing (ftUS)');
title(ax, 'LiDAR Terrain Map');

hold(ax, 'off');