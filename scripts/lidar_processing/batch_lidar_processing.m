%%% This script will call process_lidar_data on each file in raw_lidar
%It will create a new processed_lidar_tile
clear; clc;

%%1.a Define what folder to look for raw_lidar files
inputFolder = './data/raw_lidar';

% 1.b Find all .laz files in that folder
fileList = dir(fullfile(inputFolder, '*.laz'));

%1.c Error if empty
if isempty(fileList)
    error('No .laz files found in folder: %s', inputFolder);
end
    
%% 2. Process each LiDAR file individually

successCount = 0;
failedCount = 0;

for i = 1:length(fileList)

    % 2.a Construct full file path
    currentFileName = fullfile(fileList(i).folder, fileList(i).name);

    % 2.b Attempt to process current tile
    try
        process_one_lidar_tile(currentFileName);
        successCount = successCount + 1;

    catch ME
        failedCount = failedCount + 1;

        fprintf(2, '\nFailed: %s\n', fileList(i).name);
        fprintf(2, 'Error: %s\n', ME.message);
        fprintf(2, 'Skipping tile...\n\n');
    end

end