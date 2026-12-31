%1. Load data
file_path= "./data/dummy_data/Condor_Gulch_Trail_with_signal.csv";
signalData = readtable(file_path);

%2.Iterate over each data point in signal_data
tile_folder = "./data/processed_lidar_tiles";

current_tile_name = "";
tileData = [];

%2.Iterate over each data point in signal_data
for i = 1:height(signalData)

    %2.a Get current iteration data
    lat = signalData.latitude(i);
    lon = signalData.longitude(i);
    current_rssi = signalData.signal(i);

    % 2.a.1 Convert to easting/northing
    [easting, northing] = latlon2USNG(lat, lon);

    % 2.a.2 Find render state tile
    [~, tile_name] = find_render_tile(easting, northing);

    %  2.a.3 Skip if no tile was found
    if tile_name == "";
        fprintf('No tile found for measurement %d. Skipping...\n', i);
        continue;
    end

    % 2.b.1 If current tile not loaded, switch tiles
    if ~strcmp(tile_name, current_tile_name)

        % 2.b.2 Save previous tile before switching
        if current_tile_name ~= ""
            save(fullfile(tile_folder, current_tile_name), "tileData");
        end

        % 2.b.3 Load new tile
        tile_path = fullfile("./data/processed_lidar_tiles", tile_name);
        loaded_tile = load(tile_path, "tileData");
        tileData = loaded_tile.tileData;

        current_tile_name = tile_name;
    end

    % 2.c Find the column number closest to this easting through lookup
    %using min + max values

    grid_step = tileData.gridStep;

    y_min = tileData.bounds(1);
    x_min = tileData.bounds(3);

    northing_idx = floor((northing - x_min) / grid_step) + 1;
    easting_idx = floor((easting - y_min) / grid_step) + 1;
    
    % 2.d Accumulate RSSI value
    tileData.Signal_accumulated(northing_idx, easting_idx) = ...
        tileData.Signal_accumulated(northing_idx, easting_idx) + current_rssi;
    
    % Increment RSSI measurement count
    tileData.Signal_count(northing_idx, easting_idx) = ...
        tileData.Signal_count(northing_idx, easting_idx) + 1;
    
    % 2.e Calculate average RSSI
    tileData.Signal_strength_avg(northing_idx, easting_idx) = ...
        tileData.Signal_accumulated(northing_idx, easting_idx) / ...
        tileData.Signal_count(northing_idx, easting_idx);
end

% 3 Save final tile
if tile_name ~= "";
    save(fullfile(tile_folder, current_tile_name), "tileData");
end