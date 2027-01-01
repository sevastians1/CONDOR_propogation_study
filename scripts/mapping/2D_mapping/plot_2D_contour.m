%% 1. Create figure
fig = figure('Color', 'white');
ax = axes(fig);

%% 2. Determine geographic image boundaries
gridStep = renderRegion.gridStep;

%ex   x = [firstEasting, lastEasting];
%ex   y = [firstNorthing, lastNorthing];
x_bounds = [renderRegion.tileBounds(1) + gridStep/2, ...
     renderRegion.tileBounds(2) - gridStep/2];

y_bounds = [renderRegion.tileBounds(3) + gridStep/2, ...
     renderRegion.tileBounds(4) - gridStep/2];

%% 3. Render elevation raster
image(ax, x_bounds, y_bounds, renderRegion.Z_image, 'CDataMapping', 'direct');

colormap(ax, [0 0 0; parula(255)]);

%% 4. Render contour lines
hold(ax, 'on');

plot(ax, renderRegion.xContour, renderRegion.yContour, ...
    'k', 'LineWidth', 0.35);

hold(ax, 'off');

%% 5. Configure axes
axis(ax, 'xy');
axis(ax, 'equal');
axis(ax, 'tight');

xlabel(ax, 'Easting (ftUS)');
ylabel(ax, 'Northing (ftUS)');
title(ax, 'LiDAR Terrain Map');