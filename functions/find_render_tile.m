function [tile_index, tile_name] = find_render_tile(easting, northing)

    tile_folder = "./data/processed_lidar_tiles";

    tile_index = [];
    tile_name = "";

    files = dir(fullfile(tile_folder, "tile_*.mat"));

    for i = 1:length(files)

        % Extract bounds from filename
        tile_bounds = sscanf(files(i).name, ...
            'tile_%f_%f_%f_%f.mat');

        if numel(tile_bounds) ~= 4
            continue;
        end

        % Convert abbreviated coordinates to meters
        y_min = tile_bounds(1) *100;
        x_min = tile_bounds(2)*100;
        y_max = tile_bounds(3)*100;
        x_max = tile_bounds(4)*100;

        % Check whether coordinate falls within tile
        if easting >= x_min && easting < x_max && ...
           northing >= y_min && northing < y_max

            tile_index = i;
            tile_name = files(i).name;
            return;
        end

    end
end