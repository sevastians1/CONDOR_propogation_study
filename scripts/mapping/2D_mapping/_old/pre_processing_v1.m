%% 1. Extract terrain data
Z = D.tileData.ElevationGrid;
x = D.tileData.Easting;
y = D.tileData.Northing;

%% 2. Preprocess elevation raster
zMin = min(Z(:), [], 'omitnan');
zMax = max(Z(:), [], 'omitnan');

Z_image = zeros(size(Z), 'uint16');
valid = ~isnan(Z);

if zMax > zMin
    Z_image(valid) = uint8(1 + round(254 * ...
        (Z(valid) - zMin) / (zMax - zMin)));
else
    Z_image(valid) = 1;
end

%% 3. Preprocess contour geometry
C = contourc(x, y, Z, 20);

xContour = NaN(1, size(C, 2));
yContour = NaN(1, size(C, 2));

k = 1;

while k < size(C, 2) %remove metadeta and produce 2 contour arrays into 

    numPoints = C(2, k);

    xContour(k:k+numPoints-1) = C(1, k+1:k+numPoints);
    yContour(k:k+numPoints-1) = C(2, k+1:k+numPoints);

    k = k + numPoints + 1;

end

%% 4. Clear temporary preprocessing variables
clear Z C valid k numPoints;