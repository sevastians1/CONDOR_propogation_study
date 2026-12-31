D = load('./data/processed_lidar_tiles/tile_20610_59130_20655_59175.mat');

% Extract equivalent data for both formats
T.Easting = D.tileData.EastingGrid;
T.Northing = D.tileData.NorthingGrid;
T.Elevation = D.tileData.ElevationGrid;

A = [T.Easting(:), T.Northing(:), T.Elevation(:)];

%% Benchmark saving

tic;
writematrix(A, 'benchmark.csv');
csvSaveTime = toc;

tic;
save('benchmark.mat', 'T', '-v7.3');
matSaveTime = toc;

%% Benchmark loading

csvLoadTime = timeit(@() readmatrix('benchmark.csv'));

matLoadTime = timeit(@() load('benchmark.mat', 'T'));

%% Compare file sizes

csvInfo = dir('benchmark.csv');
matInfo = dir('benchmark.mat');

csvSize = csvInfo.bytes / 1e6;
matSize = matInfo.bytes / 1e6;

%% Compare memory usage

csvMemory = whos('A');
matMemory = whos('T');

%% Display results

fprintf('CSV file size: %.2f MB\n', csvSize);
fprintf('MAT file size: %.2f MB\n', matSize);

fprintf('CSV load time: %.4f seconds\n', csvLoadTime);
fprintf('MAT load time: %.4f seconds\n', matLoadTime);

fprintf('CSV save time: %.4f seconds\n', csvSaveTime);
fprintf('MAT save time: %.4f seconds\n', matSaveTime);

fprintf('Load speedup: %.2fx\n', csvLoadTime/matLoadTime);

fprintf('Storage reduction: %.2f%%\n', ...
    100*(1-matSize/csvSize));

fprintf('CSV data in RAM: %.2f MB\n', csvMemory.bytes/1e6);
fprintf('MAT structure in RAM: %.2f MB\n', matMemory.bytes/1e6);