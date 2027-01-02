%% 1. Define geographic search area

top_lat    = 36.514794;
right_long = -121.140262;

bot_lat    = 36.456821;
left_long  = -121.215449;

% 
% top_lat    = 37.352548;
% right_long = -121.936300;
% 
% bot_lat    = 37.344706;
% left_long  = -121.942352;

tileBuffer = 5;

%% 2. Convert geographic coordinates

[right_easting, north_northing] = latlon2USNG(top_lat, right_long);
[left_easting, south_northing] = latlon2USNG(bot_lat, left_long);

% Normalize to USGS filename coordinate convention
right_easting  = right_easting / 1000;
left_easting   = left_easting / 1000;
north_northing = north_northing / 1000;
south_northing = south_northing / 1000;

% Calculate buffered search boundaries
e_min = min(left_easting, right_easting) - tileBuffer;
e_max = max(left_easting, right_easting) + tileBuffer;

n_min = min(south_northing, north_northing) - tileBuffer;
n_max = max(south_northing, north_northing) + tileBuffer;

%% 3. Load available LiDAR download links

laz_download_links = readlines("./data/lidar_search_area/online_laz_download_links.txt");
laz_download_links = strip(laz_download_links);
laz_download_links = laz_download_links(strlength(laz_download_links) > 0);

matching_links = strings(0, 1);

%% 4. Find links within search area

for i = 1:length(laz_download_links)

    % 4.a Extract tile identification code
    fileName = laz_download_links(i);
    cleanName = erase(fileName, ".laz");
    len = strlength(cleanName);

    if len < 8
        continue;
    end

    tileCode = extractBetween(cleanName, len - 7, len);

    % 4.b Extract tile coordinates
    eastingNum = str2double(extractBefore(tileCode, 5));
    northingNum = str2double(extractAfter(tileCode, 4));

    % 4.c Check whether tile is within search boundaries
    if eastingNum >= e_min && eastingNum <= e_max && ...
       northingNum >= n_min && northingNum <= n_max

        matching_links(end + 1, 1) = fileName;

        fprintf('Found tile: %s\n', fileName);

    end
end

%% 5. Save matching download links

writelines(matching_links, ...
    "./data/lidar_search_area/search_area_download_links.txt");

fprintf('\nMatching tiles found: %d\n', numel(matching_links));