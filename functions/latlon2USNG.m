function [easting, northing] = latlon2USNG(lat, lon)

    crs = projcrs(2228, 'Authority', 'EPSG'); 

    [easting, northing] = projfwd(crs, lat, lon);

    % easting = (easting / 100);
    % northing = (northing/ 100);

end
