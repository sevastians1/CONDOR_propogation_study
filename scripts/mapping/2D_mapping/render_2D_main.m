%% Configuration

showRSSI = true;
saveRender = false;

%% 1. Load processed LiDAR tile

D = load('./data/processed_lidar_tiles/tile_20610_59175_20655_59220.mat');

%% 2. Generate terrain map

plot_2D_contour;

%% 3. Overlay RSSI measurements

if showRSSI
    plot_2D_RSSI;
end

%% 4. Save combined figure

if saveRender
    save_2D_render;
end



being able to move things around and zoom constantly is a hugely important feature, this seems to solve alot of poroblems 