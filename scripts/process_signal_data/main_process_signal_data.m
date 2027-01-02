%% 0. Configuration
caseName = "dummy_data";
studyCSV = "./data/studies/dummy_data/Condor_Gulch_Trail_with_signal.csv";

%% 1. Extract raw SD card data
% extract_SD_data;

%% 2. Process RSSI measurements
% Save processed data to the parent directory of studyCSV.
process_SD_data(studyCSV);