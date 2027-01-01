function renderRegion = define_render_region(top_lat, right_long, bot_lat, left_long)
    
    %% 1. Convert geographic boundaries to Easting/Northing
    
    % Convert four corners
    [xNW, yNW] = latlon2USNG(top_lat, left_long);
    [xNE, yNE] = latlon2USNG(top_lat, right_long);
    [xSW, ySW] = latlon2USNG(bot_lat, left_long);
    [xSE, ySE] = latlon2USNG(bot_lat, right_long);
    
    % Determine projected boundaries
    xMin = min([xNW, xNE, xSW, xSE]);
    xMax = max([xNW, xNE, xSW, xSE]);
    yMin = min([yNW, yNE, ySW, ySE]);
    yMax = max([yNW, yNE, ySW, ySE]);
    
    
    %% 2. Align boundaries with LiDAR tiles
    
    tileWidth = 4500; % US survey feet
    
    tileXMin = floor(xMin / tileWidth) * tileWidth;
    tileXMax = ceil(xMax / tileWidth) * tileWidth;
    
    tileYMin = floor(yMin / tileWidth) * tileWidth;
    tileYMax = ceil(yMax / tileWidth) * tileWidth;
    
    
    %% 3. Determine required tile arrangement
    
    tileEastings  = tileXMin : tileWidth : tileXMax - tileWidth;
    tileNorthings = tileYMin : tileWidth : tileYMax - tileWidth;
    
    numTileRows = length(tileNorthings);
    numTileCols = length(tileEastings);
    
    %% 4. Find required tiles by searching through processed tiles
    tileFolder = './data/processed_lidar_tiles';
    files = dir(fullfile(tileFolder, 'tile_*.mat'));
    tileList = strings(numTileRows, numTileCols);
    
    for i = 1:length(files)
    
        bounds = sscanf(files(i).name, 'tile_%d_%d_%d_%d.mat') * 100;
        if numel(bounds) ~= 4, continue; end
    
        r = find(tileNorthings == bounds(1), 1);
        c = find(tileEastings == bounds(2), 1);
    
        if ~isempty(r) && ~isempty(c)
            tileList(r,c) = string(fullfile(tileFolder, files(i).name));
        end
    end
    
    %% 5. Determine cells per tile (1 m resolution)
    cellsPerTile = round(tileWidth / (3937/1200));
    
    %% 6. Package rendering region
%% 6. Package rendering region
    renderRegion = struct( ...
        'bounds',        [xMin, xMax, yMin, yMax], ...
        'tileBounds',    [tileXMin, tileXMax, tileYMin, tileYMax], ...
        'tileWidth',     tileWidth, ...
        'gridStep',      [], ...
        'numTileRows',   numTileRows, ...
        'numTileCols',   numTileCols, ...
        'numTiles',      numel(tileList), ...
        'numTilesFound', nnz(tileList ~= ""), ...
        'tileList',      tileList, ...
        'numRows',       numTileRows * cellsPerTile, ...
        'numCols',       numTileCols * cellsPerTile, ...
        'Easting',       [], ...
        'Northing',      [], ...
        'Z_image',       [], ...
        'zMin',          [], ...
        'zMax',          [], ...
        'xContour',      [], ...
        'yContour',      [], ...
        'rssiEasting',   [], ...
        'rssiNorthing',  [], ...
        'rssiAverage',   [], ...
        'rssiCount',     []);
        
    %% 7. Display results
    fprintf('Found %d of %d required tiles.\n', ...
        renderRegion.numTilesFound, renderRegion.numTiles);
    
    %disp(flipud(tileList));
end