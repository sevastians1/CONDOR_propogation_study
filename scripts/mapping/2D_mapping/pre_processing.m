function renderRegion = pre_processing(renderRegion, Z_combined)

    %% 1. Extract terrain data

    xMin = renderRegion.tileBounds(1);
    yMin = renderRegion.tileBounds(3);
    gridStep = renderRegion.gridStep;


    %% 2. Preprocess elevation raster

    zMin = min(Z_combined(:), [], 'omitnan');
    zMax = max(Z_combined(:), [], 'omitnan');

    Z_image = zeros(size(Z_combined), 'uint8');
    valid = ~isnan(Z_combined);

    if zMax > zMin
        Z_image(valid) = uint8(1 + round(254 * ...
            (Z_combined(valid) - zMin) / (zMax - zMin)));
    else
        Z_image(valid) = 1;
    end

    clear valid;


    %% 3. Preprocess contour geometry

    C = contourc(Z_combined, 20);

    xContour = NaN(1, size(C, 2));
    yContour = NaN(1, size(C, 2));

    k = 1;

    while k < size(C, 2)

        % 3.a Extract number of points in current contour
        numPoints = C(2, k);

        % 3.b Remove metadata and extract contour coordinates
        xContour(k:k+numPoints-1) = C(1, k+1:k+numPoints);
        yContour(k:k+numPoints-1) = C(2, k+1:k+numPoints);

        % 3.c Advance to next contour
        k = k + numPoints + 1;

    end

    clear C;

    % 3.d Convert matrix indices to geographic coordinates
    xContour = xMin + (xContour - 0.5) * gridStep;
    yContour = yMin + (yContour - 0.5) * gridStep;


    %% 4. Package preprocessed rendering data

    renderRegion.zMin = zMin;
    renderRegion.zMax = zMax;
    renderRegion.Z_image = Z_image;

    renderRegion.xContour = xContour;
    renderRegion.yContour = yContour;

end