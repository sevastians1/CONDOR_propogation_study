%% 0. Configuration
clear;

% Rendering options
showRSSI   = true;
saveRender = true;

% Propagation study
currentStudy = "dummy_data";
studyFolder  = fullfile("./data/studies", currentStudy);
rssiPath     = fullfile(studyFolder, "processed_rssi.mat");

% Geographic boundaries (Bear Gulch Reservoir - 16 tiles)
top_lat    = 36.4952;
bot_lat    = 36.4616;
left_long  = -121.2068;
right_long = -121.1625;

% Alternative boundaries (Bear Gulch Reservoir - 1 tile)
% top_lat    = 36.478035;
% bot_lat    = 36.471941;
% left_long  = -121.187956;
% right_long = -121.183417;


%% 1. Define rendering region
renderRegion = define_render_region( ...
    top_lat, right_long, bot_lat, left_long);

%% 2. Aggregate terrain data
[Z_combined, renderRegion] = aggregate_render_region(renderRegion);

%% 3. Preprocess terrain data
renderRegion = pre_processing(renderRegion, Z_combined);
clear Z_combined;

%% 4. Render terrain and contours
plot_2D_contour;

%% 5. Render RSSI overlay
if showRSSI
    plot_2D_RSSI;
end

%% 6. Render geographic markers
plot_2D_markers;

%% 6. Save figure
if saveRender
    save_figure;
end