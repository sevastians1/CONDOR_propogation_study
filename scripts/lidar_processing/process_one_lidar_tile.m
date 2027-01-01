function process_one_lidar_tile(fileName)
    
    %% 1.a Load the LiDAR tile and read the point cloud
    fprintf('Loading LiDAR file: %s\n', fileName);
    reader = lasFileReader(fileName);
    
    % 1.b Read ONLY Class 2 (Ground) points directly from the file
    %Class 2: Ground Class 3: Low vegetation Class 4: Medium vegetation Class 5: High vegetation
    ptCloudGround = readPointCloud(reader, 'Classification', 2);
    
    %% 2.a Extract raw coordinates directly from your pointCloud object
    X = ptCloudGround.Location(:, 1);
    Y = ptCloudGround.Location(:, 2);
    Z = ptCloudGround.Location(:, 3);
    
    
    % 2.a Define desired resolution and tile dimensions
    targetResolution =1;
    targetStep  =targetResolution * (3937/1200); % One meter in US survey feet
    tileWidth = 4500; % US survey feet
    %WARNING for if doesnt follow the tilewidth
    if abs(diff(reader.XLimits) - tileWidth) > 0.02 || abs(diff(reader.YLimits) - tileWidth) > 0.02
        fprintf('Unexpected tile dimensions: %s\n', fileName);
    end

    % 2.b Calculate number of cells and adjusted grid spacing
    numCols = round(tileWidth / targetStep );
    numRows = numCols;
    gridStep = tileWidth / numCols;

    % 2.c Get nominal tile boundaries
    xMin = floor(ptCloudGround.XLimits(1) / tileWidth) * tileWidth;
    yMin = floor(ptCloudGround.YLimits(1) / tileWidth) * tileWidth;

    xMax = xMin + tileWidth;
    yMax = yMin + tileWidth;
    
    % 2.d Create coordinate ranges
    xRange = xMin + (0:numCols-1) * gridStep;
    yRange = yMin + (0:numRows-1) * gridStep;

    
    %% 3. Fill the  2D array with data from ptCloudGround
    %3.a Construct the empty 2D matrix with center as represenative x-y
    xCenters = xRange + gridStep/2;
    yCenters = yRange + gridStep/2;

    [X_grid, Y_grid] = meshgrid(xCenters, yCenters);
    

    %3.c Create Z coords with diff methods


    % Mean/median calculation

    colIdx = min(max(floor((X - xMin) / gridStep) + 1, 1), numCols);
    rowIdx = min(max(floor((Y - yMin) / gridStep) + 1, 1), numRows);
    % Z_elevation = accumarray([rowIdx, colIdx], Z, [numRows, numCols], @mean, NaN);
    % Z_elevation = reshape(Z_elevation, [numRows, numCols]);

    %Interpolation method
    F = scatteredInterpolant(X, Y, Z, 'linear', 'none');
    Z_elevation = F(X_grid, Y_grid);
    clear F
    
    % Restore empty cells
    Ground_count = accumarray([rowIdx, colIdx], 1, ...
        [numRows, numCols], @sum, 0);

    Z_elevation(Ground_count == 0) = NaN;

    %3.d Cleanup
    clear X Y Z colIdx rowIdx linearIdx zSum zCount ptCloudGround;
    
    
    %% 4. Process Vegetation Points (Classes 3, 4, 5) -> 3D Obstacles
    fprintf('Extracting vegetation points...\n');
    ptCloudVeg = readPointCloud(reader, 'Classification', [1, 3, 4, 5]);
    Xv = ptCloudVeg.Location(:, 1);
    Yv = ptCloudVeg.Location(:, 2);
    Zv = ptCloudVeg.Location(:, 3);
    clear reader ptCloudVeg;
    
    % Heavy downsampling for vegetation to keep storage
    dsVeg = 10; %Divides array into 1/dsVeg small arrays
    Xv_sub = (Xv(1:dsVeg:end)); 
    Yv_sub = (Yv(1:dsVeg:end));
    Zv_sub = (Zv(1:dsVeg:end));
    clear Xv Yv Zv;
    
    
    
    %% 5. Package all data into a Structured Container (`tileData`)
    fprintf('Packaging tile metadata and data structures...\n');
    
    tileData = struct();
    
    % Geographic metadata
    tileData.bounds = [xMin, xMax, yMin, yMax];
    tileData.gridStep = gridStep;
    
    % Geographic coordinate vectors
    tileData.Easting = xCenters;
    tileData.Northing = yCenters(:);
    
    % Elevation matrix
    tileData.ElevationGrid = Z_elevation;
    
    % Vegetation
    tileData.Veg.VegEasting = Xv_sub;
    tileData.Veg.VegNorthing = Yv_sub;
    tileData.Veg.VegElevation = Zv_sub;
    
    % RSSI matrices (unchanged for now)
    
    tileData.Signal_accumulated = sparse(numRows, numCols); %sparse, not dense b/c saves memory, not that many values in RSSI here (Not every cell is filled)
    tileData.Signal_count = sparse(numRows, numCols);
    tileData.Signal_strength_avg = sparse(numRows, numCols);

    %% 6. Save to Disk using -v7.3 (HDF5 Binary Format)
    
    %6.a Define output file name based off of bounds
    
    top_left_northing = yMin / 100;
    top_left_easting = xMin / 100;
    bottom_right_northing = yMax / 100;
    bottom_right_easting = xMax / 100;

    tile_id = sprintf('%.0f_%.0f_%.0f_%.0f', ...
        top_left_northing, top_left_easting, ...
        bottom_right_northing, bottom_right_easting);

    outputFileName = "./data/processed_lidar_tiles/tile_" + tile_id;

    %6.b Save 
    fprintf('Saving tile struct to %s...\n', outputFileName);
    save(outputFileName, 'tileData', '-v7.3');
    
    fprintf('Processing complete! Tile saved successfully.\n');
end