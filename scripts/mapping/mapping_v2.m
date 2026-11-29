% 1. Load your tile data into a container structure
D = load('C:\Users\sevas\Documents\MATLAB\CONDOR\data\processed_lidar_tiles\tile_59132061.mat');

% 2. Extract your grids
X = D.tileData.EastingGrid;
Y = D.tileData.NorthingGrid;
Z = D.tileData.ElevationGrid;


% Normalize elevation into a color map
Znorm = rescale(Z);

% Convert elevation to RGB
cmap = turbo(256);
idx = round(Znorm * 255) + 1;

RGB = ind2rgb(idx, cmap);

% Display using geographic coordinates
figure;

image([min(X(:)) max(X(:))], ...
    [min(Y(:)) max(Y(:))], RGB);

set(gca, 'YDir', 'normal');
axis equal;
axis tight;

xlabel('Easting (m)');
ylabel('Northing (m)');
title('LiDAR Elevation Map');

hold on;

contour(X, Y, Z, 25, 'k', 'LineWidth', 0.5);

hold off;