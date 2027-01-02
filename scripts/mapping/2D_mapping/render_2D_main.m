%% Configuration
clear

showRSSI = true;
saveRender = true;
current_render_study = 

%16 tiles centered on bear gulch res
top_lat    = 36.4952;
right_long = -121.1625;

bot_lat    = 36.4616;
left_long  = -121.2068;

%1 tile Bear gulch resoviour
% top_lat    = 36.478035;
% right_long = -121.183417;
% 
% bot_lat    = 36.471941;
% left_long  = -121.187956;


%% 1. Define rendering region
renderRegion = define_render_region( ...
    top_lat, right_long, bot_lat, left_long);

%% 2. Assemble rendering region
[Z_combined, renderRegion] = aggregate_render_region(renderRegion);

%% 3. Preprocess rendering region + Release temporary elevation matrix
renderRegion = pre_processing(renderRegion, Z_combined);

clear Z_combined;

%% 4. Plot elevation data/contour
plot_2D_contour;

%% 5. Overlay RSSI measurements

if showRSSI
    plot_2D_RSSI;
end

%% 4. Save combined figure

if saveRender
    save_figure; 
end
