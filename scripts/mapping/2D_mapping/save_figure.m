% 1. Define output directory
output_dir = "./output/2D_render";

if ~isfolder(output_dir)
    mkdir(output_dir);
end

% 2. Generate timestamp
ts = string(datetime('now', 'Format', 'MM-dd_HH-mm-ss'));

% 3. Define base filename
filename = fullfile(output_dir, "2D_render_" + ts);

% 4. Save PNG image
exportgraphics(fig, filename + ".png", ...
    'ContentType', 'image', 'Resolution', 1200);

% 5. Save interactive MATLAB figure
savefig(fig, filename + ".fig");

fprintf('PNG and FIG files saved successfully.\n');