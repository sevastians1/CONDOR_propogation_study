%% 1. Load processed LiDAR tile

filePath = './data/processed_lidar_tiles/tile_20610_59175_20655_59220.mat';

D = load(filePath);
tileData = D.tileData;

%% 2. Extract grid data

X = tileData.EastingGrid;
Y = tileData.NorthingGrid;
Z = tileData.ElevationGrid;

RSSI = tileData.Signal_strength;
SignalCount = tileData.Signal_count;

%% 3. Generate row and column indices

[numRows, numCols] = size(Z);

[colGrid, rowGrid] = meshgrid(1:numCols, 1:numRows);

%% 4. Construct table

T = table( ...
    rowGrid(:), ...
    colGrid(:), ...
    X(:), ...
    Y(:), ...
    Z(:), ...
    RSSI(:), ...
    SignalCount(:), ...
    'VariableNames', { ...
        'Row_Index', ...
        'Column_Index', ...
        'Easting_ftUS', ...
        'Northing_ftUS', ...
        'Elevation_ftUS', ...
        'RSSI_dBm', ...
        'Signal_Count'});

%% 5. Export to CSV

[~, tileName, ~] = fileparts(filePath);

outputDir = './output/csv_inspection';

if ~isfolder(outputDir)
    mkdir(outputDir);
end

outputPath = fullfile(outputDir, tileName + ".csv");

writetable(T, outputPath);

fprintf('Exported %d cells to:\n%s\n', height(T), outputPath);