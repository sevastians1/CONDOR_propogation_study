filename = "./scripts/dummy_data_generator/all_trail_files/Condor_Gulch_Trail_to_High_Peaks_Trail_Loop_utm.csv";

T = readtable(filename);
n = height(T);

% Sine wave going up and down across the rows
centerVal = -40;   % middle value (e.g. dBm)
ampVal    = 40;    % swing up/down (+/- 20 -> -110 to -70)
cycles    = 7;     % number of full up-and-down waves along the trail

T.point  = (1:n)';
T.signal = centerVal + ampVal * sin(linspace(0, 2*pi*cycles, n)');

writetable(T, "Condor_Gulch_Trail_with_signal.csv");