%% 3. Search processed LiDAR folder

tileFolder = './data/processed_lidar_tiles';

files = dir(fullfile(tileFolder, 'tile_*.mat'));

% Determine tile arrangement
numTileRows = round((tile_n_max - tile_n_min) / tileWidth);
numTileCols = round((tile_e_max - tile_e_min) / tileWidth);

% Initialize empty tile filename matrix
tileList = strings(numTileRows, numTileCols);

for i = 1:length(files)

    % 3.a Extract boundaries from filename
    values = sscanf(files(i).name, 'tile_%d_%d_%d_%d.mat');

    if numel(values) ~= 4
        continue;
    end

    % Convert filename values back into US survey feet
    tileSouth = values(1) * 100;
    tileWest  = values(2) * 100;
    tileNorth = values(3) * 100;
    tileEast  = values(4) * 100;

    % 3.b Check whether tile overlaps search area
    if tileWest < e_max && tileEast > e_min && ...
       tileSouth < n_max && tileNorth > n_min

        % 3.c Determine tile's position in rendering region
        r = round((tileSouth - tile_n_min) / tileWidth) + 1;
        c = round((tileWest - tile_e_min) / tileWidth) + 1;

        % 3.d Store matching filename
        tileList(r, c) = string(files(i).name);

    end
end

fprintf('Tiles required: %d\n', numel(tileList));
fprintf('Tiles found: %d\n', nnz(tileList ~= ""));