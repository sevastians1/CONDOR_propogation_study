function [Z_combined, renderRegion] = aggregate_render_region(renderRegion)

    %% 1. Preallocate combined elevation matrix

    Z_combined = NaN(renderRegion.numRows, renderRegion.numCols);

    cellsPerTile = renderRegion.numRows / renderRegion.numTileRows;


    %% 2. Preallocate RSSI containers

    rssiEasting  = cell(size(renderRegion.tileList));
    rssiNorthing = cell(size(renderRegion.tileList));
    rssiAverage  = cell(size(renderRegion.tileList));
    rssiCount    = cell(size(renderRegion.tileList));


    %% 3. Load and insert individual LiDAR tiles

    for r = 1:renderRegion.numTileRows
        for c = 1:renderRegion.numTileCols

            % 3.a Get current tile path
            tilePath = renderRegion.tileList(r,c);

            % Skip missing tiles
            if tilePath == ""
                continue;
            end

            % 3.b Load individual tile
            D = load(tilePath, 'tileData');

            % Extract grid step if not already initialized
            if isempty(renderRegion.gridStep)
                renderRegion.gridStep = D.tileData.gridStep;
            elseif renderRegion.gridStep ~= D.tileData.gridStep
                error('Inconsistent gridStep in tile: %s', tilePath);
            end

            % 3.c Determine destination indices
            rowStart = (r - 1) * cellsPerTile + 1;
            rowEnd   = r * cellsPerTile;

            colStart = (c - 1) * cellsPerTile + 1;
            colEnd   = c * cellsPerTile;

            % 3.d Insert elevation matrix
            Z_combined(rowStart:rowEnd, colStart:colEnd) = ...
                D.tileData.ElevationGrid;

            % 3.g Release original tile
            clear D;

        end
    end

end