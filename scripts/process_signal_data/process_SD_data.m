function process_SD_data(studyFolder)

    %% 1. Load study data

    signalData = readtable(study_csv);

    tile_folder = "./data/processed_lidar_tiles";
    current_tile_name = "";


    %% 2. Initialize RSSI containers

    numMeasurements = height(signalData);

    rssiEasting     = zeros(numMeasurements, 1);
    rssiNorthing    = zeros(numMeasurements, 1);
    rssiAccumulated = zeros(numMeasurements, 1);
    rssiAverage     = zeros(numMeasurements, 1);
    rssiCount       = zeros(numMeasurements, 1);

    cellLookup = containers.Map('KeyType', 'char', ...
                                'ValueType', 'double');

    numCells = 0;


    %% 3. Iterate over each RSSI measurement

    for i = 1:numMeasurements

        % 3.a Get current measurement
        lat = signalData.latitude(i);
        lon = signalData.longitude(i);
        current_rssi = signalData.signal(i);

        if ~all(isfinite([lat, lon, current_rssi]))
            continue;
        end

        % 3.b Convert to Easting/Northing
        [easting, northing] = latlon2USNG(lat, lon);

        % 3.c Find corresponding LiDAR tile
        [~, tile_name] = find_render_tile(easting, northing);

        if tile_name == ""
            fprintf('No tile found for measurement %d.\n', i);
            continue;
        end

        % 3.d Load tile if not already loaded
        if ~strcmp(tile_name, current_tile_name)

            clear tileData;

            tile_path = fullfile(tile_folder, tile_name);
            D = load(tile_path, "tileData");
            tileData = D.tileData;

            current_tile_name = tile_name;

            clear D;
        end

        % 3.e Determine grid cell indices
        grid_step = tileData.gridStep;

        x_min = tileData.bounds(1);
        y_min = tileData.bounds(3);

        easting_idx  = floor((easting - x_min) / grid_step) + 1;
        northing_idx = floor((northing - y_min) / grid_step) + 1;

        % Skip invalid indices
        if easting_idx < 1 || easting_idx > numel(tileData.Easting) || ...
           northing_idx < 1 || northing_idx > numel(tileData.Northing)
            continue;
        end

        % 3.f Generate unique grid cell identifier
        cellKey = sprintf('%s_%d_%d', ...
            tile_name, northing_idx, easting_idx);

        % 3.g Find or initialize RSSI entry
        if isKey(cellLookup, cellKey)

            idx = cellLookup(cellKey);

        else

            numCells = numCells + 1;
            idx = numCells;

            cellLookup(cellKey) = idx;

            rssiEasting(idx)  = tileData.Easting(easting_idx);
            rssiNorthing(idx) = tileData.Northing(northing_idx);

        end

        % 3.h Accumulate RSSI and increment count
        rssiAccumulated(idx) = rssiAccumulated(idx) + current_rssi;
        rssiCount(idx) = rssiCount(idx) + 1;

        % 3.i Calculate new average
        rssiAverage(idx) = rssiAccumulated(idx) / rssiCount(idx);

    end


    %% 4. Package measured cells

    rssiData = struct( ...
        'Easting',     rssiEasting(1:numCells), ...
        'Northing',    rssiNorthing(1:numCells), ...
        'Accumulated', int32(rssiAccumulated(1:numCells)), ...
        'Average',     single(rssiAverage(1:numCells)), ...
        'Count',       uint16(rssiCount(1:numCells)));


    %% 5. Save processed study
    studyFolder = fileparts(study_csv);
    save(fullfile(studyFolder, "processed_rssi.mat"), 'rssiData');

    fprintf('Processed %d measurements into %d unique cells.\n', ...
        sum(rssiData.Count), numCells);

end