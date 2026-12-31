%% 1. Load tile data

D = load('C:\Users\sevas\Documents\MATLAB\CONDOR\data\processed_lidar_tiles\tile_20610_59175_20655_59220.mat');

%% 2. Extract coordinate grids

X = D.tileData.EastingGrid;
Y = D.tileData.NorthingGrid;
Z = D.tileData.ElevationGrid;

%% 3. Display 3D terrain

figure;

surf(X, Y, Z, 'EdgeColor', 'none');

colormap(turbo(256));
colorbar;

axis equal;
axis tight;

xlabel('Easting (ftUS)');
ylabel('Northing (ftUS)');
zlabel('Elevation (ftUS)');

title('3D LiDAR Elevation Map');

view(3);
grid on;
rotate3d on;


camtarget([5915087.93794248, ...
           2063651.35524648, ...
           2230.05490887061]);

campos([5914949.61599379, ...
        2042462.43898264, ...
        5746.24413798635]);

camup([0, 0, 1]);

camva(8.03553066972339);