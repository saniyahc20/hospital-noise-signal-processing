
%% BME 240 FINAL PROJECT
% Signal Processing of Hospital Ambient Noise
%
% Group Members:
% Saniyah Chowdhury
% Rhianna Mendoza
% Naile Uslu
% Saba Ali
%
% University of Illinois Chicago
% Biomedical Engineering
%
% REQUIREMENTS: MATLAB R2020b or newer and Audio Toolbox.
% Run this script and follow the folder and metadata prompts.
% Custom mode accepts one hospital/department per run. WAV filenames
% must include waiting area, waiting room, lobby, corridor or hallway
% for inclusion in group statistics. Use authorized audio only.
% Results are saved in Analysis_Results; reruns replace the workbook
% and any figures generated with the same filenames.
%
% PROJECT DESCRIPTION:
% This algorithm analyzes ambient noise recordings collected
% from waiting areas and corridors in outpatient and emergency
% departments across four Chicagoland hospitals.
%
% SIGNAL-PROCESSING MEASUREMENTS:
% 1. Peak amplitude
% 2. Root-mean-square (RMS) amplitude
% 3. A-weighted RMS amplitude
% 4. Dominant frequency using FFT
% 5. Exploratory reference-based amplitude comparisons
%
% OUTPUTS:
% - Individual recording measurements
% - Hospital and location-specific statistics
% - Outpatient department comparison graphs
% - Emergency department comparison graphs
% - Time-domain waveform
% - Frequency-domain spectrum
% - A-weighting visualization
% - Distribution box plots
% - Exploratory reference comparison graphs
% - Comprehensive Excel results workbook
%
% IMPORTANT LIMITATION:
% Digital audio amplitudes are not calibrated sound pressure
% measurements. Reference-based estimates are exploratory
% and cannot establish compliance with WHO noise guidelines.

clear;
clc;
close all;


%% PART 1: FILE PATHS AND ANALYSIS SETTINGS

% Select the analysis mode:
%
% "project" analyzes our complete BME 240 dataset.
% "custom" allows another healthcare facility to analyze
% its own collection of hospital audio recordings.

analysisMode = "custom"; % Change to "project" for the original dataset layout.

% Nominal reference sound level
reference_dBA = 35;

% Potential clipping screening threshold
clippingThreshold = 0.99;

% Flag recordings shorter than one second for review
shortDurationThreshold = 1;

if analysisMode == "project"

    % Select the original project folder (containing Collected Audio).
    projectFolder = uigetdir(pwd,'Select original project folder');
    if isequal(projectFolder,0)
        error('No project folder selected.');
    end

    % Folder containing all hospital recordings
    mainFolder = fullfile(projectFolder, ...
        'Collected Audio');

    % Folder containing the reference audio
    referenceFolder = fullfile(projectFolder, ...
        'archive', ...
        'Hospital noise original', ...
        'Hospital noise original');

    % Reference audio file
    referenceFile = fullfile(referenceFolder, ...
        '35 dB(A) audiofile.wav');

    % Folder for final results and figures
    outputFolder = fullfile(projectFolder, ...
        'Master_Results');

    % Expected project recording count
    expectedRecordings = 654;

    % Hospital dataset folder names
    folderNames = [
        "Advocate ER Recordings";
        "Stroger Corridor and Waiting Room Recordings - Naile";
        "UI Health Emergency Department";
        "UI Health- Saniyah";
        "University of Chicago Recordings- Rhianna"
    ];

    % Hospital names
    hospitalNames = [
        "Advocate";
        "Stroger";
        "UI Health";
        "UI Health";
        "University of Chicago"
    ];

    % Associated hospital departments
    departmentNames = [
        "Emergency";
        "Outpatient";
        "Emergency";
        "Outpatient";
        "Emergency"
    ];

    % Expected number of recordings per dataset
    expectedCounts = [
        172;
        155;
        75;
        125;
        127
    ];

elseif analysisMode == "custom"

    % Select a custom hospital recording folder
    selectedFolder = uigetdir(pwd, ...
        'Select hospital recording folder');

    if isequal(selectedFolder,0)
        error('No recording folder selected.');
    end

    % Obtain hospital information
    hospitalInput = input( ...
        'Enter hospital name: ','s');

    if isempty(strtrim(hospitalInput))
        error('Hospital name cannot be empty.');
    end

    departmentInput = input( ...
        'Enter department (Outpatient or Emergency): ','s');

    departmentInput = lower(strtrim(departmentInput));

    if strcmp(departmentInput,'outpatient')

        departmentInput = "Outpatient";

    elseif strcmp(departmentInput,'emergency')

        departmentInput = "Emergency";

    else

        error('Invalid department name.');

    end

    % Configure the selected hospital dataset
    [mainFolder,selectedName] = fileparts(selectedFolder);

    folderNames = string(selectedName);
    hospitalNames = string(hospitalInput);
    departmentNames = string(departmentInput);

    % Custom datasets have no predetermined count
    expectedCounts = NaN;
    expectedRecordings = NaN;

    % Optional reference audio; cancel to skip exploratory comparison.
    [refName,refPath] = uigetfile({'*.wav;*.WAV','WAV audio'}, ...
        'Select optional reference WAV (Cancel to skip)');
    referenceFile = "";
    if ~isequal(refName,0)
        referenceFile = string(fullfile(refPath,refName));
        nominalInput = input('Nominal reference level (e.g. 35): ');
        validateattributes(nominalInput,{'numeric'},{'scalar','real','finite'});
        reference_dBA = nominalInput;
    end

    % Save results separately
    outputFolder = fullfile(selectedFolder, ...
        'Analysis_Results');

else

    error('Invalid analysis mode.');

end

% Verify the recording folder
if ~isfolder(mainFolder)
    error('Recording folder not found.');
end

% Create the output folder if necessary
if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

% Verify Audio Toolbox availability
if exist('weightingFilter','class') ~= 8
    error('Audio Toolbox weightingFilter is unavailable.');
end

fprintf('\n========================================\n');
fprintf('BME 240 HOSPITAL NOISE ANALYSIS\n');
fprintf('========================================\n');

fprintf('Analysis mode: %s\n',analysisMode);
fprintf('Recording folder:\n%s\n',mainFolder);
fprintf('Output folder:\n%s\n',outputFolder);


%% PART 2: FIND AND ORGANIZE HOSPITAL RECORDINGS

% Create a table describing the hospital datasets
DatasetConfiguration = table( ...
    folderNames, ...
    hospitalNames, ...
    departmentNames, ...
    expectedCounts, ...
    'VariableNames',{ ...
    'FolderName', ...
    'Hospital', ...
    'Department', ...
    'ExpectedRecordings'});

numDatasets = height(DatasetConfiguration);

% Initialize recording information arrays
Recording = strings(0,1);
FilePath = strings(0,1);
Hospital = strings(0,1);
Department = strings(0,1);
Dataset = strings(0,1);

actualCounts = zeros(numDatasets,1);

% Loop through each hospital dataset
for d = 1:numDatasets

    hospitalFolder = fullfile(mainFolder,folderNames(d));

    if ~isfolder(hospitalFolder)

        error('Hospital folder not found: %s', ...
            hospitalFolder);

    end

    % Find WAV files recursively, including subfolders
    files = [
        dir(fullfile(hospitalFolder,'**','*.wav'));
        dir(fullfile(hospitalFolder,'**','*.WAV'))
    ];

    % Remove duplicate entries using complete file paths
    if ~isempty(files)

        allPaths = strings(numel(files),1);

        for j = 1:numel(files)

            allPaths(j) = fullfile( ...
                files(j).folder,files(j).name);

        end

        [~,uniqueIdx] = unique(lower(allPaths),'stable');

        files = files(uniqueIdx);

    end

    % Exclude reference audio files
    referenceNames = [
        "35 dB(A) audiofile.wav";
        "33dB(A)audiofile.wav"
    ];

    if ~isempty(files)

        fileNames = string({files.name})';

        isReference = ismember( ...
            lower(fileNames),lower(referenceNames));

        if strlength(string(referenceFile)) > 0
            candidatePaths = string(fullfile({files.folder},{files.name}))';
            isReference = isReference | strcmpi(candidatePaths,string(referenceFile));
        end
        files = files(~isReference);

    end

    % Store the recording count
    actualCounts(d) = numel(files);

    % Associate each recording with its hospital
    % and department information
    for j = 1:numel(files)

        Recording(end+1,1) = string(files(j).name);

        FilePath(end+1,1) = fullfile( ...
            files(j).folder,files(j).name);

        Hospital(end+1,1) = hospitalNames(d);

        Department(end+1,1) = departmentNames(d);

        Dataset(end+1,1) = folderNames(d);

    end

end

% Total number of hospital recordings
numFiles = numel(Recording);

if numFiles == 0
    error('No hospital WAV recordings were found.');
end

DatasetConfiguration.ActualRecordings = actualCounts;

fprintf('\nDATASET CONFIGURATION\n');
disp(DatasetConfiguration);

fprintf('Total recordings: %d\n',numFiles);

% Verify project-specific recording counts
if analysisMode == "project"

    if numFiles == expectedRecordings && ...
            all(actualCounts == expectedCounts)

        fprintf('All expected recording counts verified.\n');

    else

        warning('Recording counts differ from expected values.');

    end

end


%% PART 3: CLASSIFY WAITING AREAS AND CORRIDORS

% Classification is based on recording filenames,
% rather than hospital folder names.

Area = strings(numFiles,1);

waitingKeywords = [
    "waitingarea";
    "waitingroom";
    "lobby"
];

corridorKeywords = [
    "corridor";
    "corridoor";
    "hallway"
];

for i = 1:numFiles

    % Standardize the filename
    filename = lower(Recording(i));

    filename = regexprep(filename,'[\s_-]+','');

    % Identify location keywords
    isWaiting = any(contains(filename,waitingKeywords));

    isCorridor = any(contains(filename,corridorKeywords));

    % Assign the recording area
    if isWaiting && isCorridor

        Area(i) = "Ambiguous";

    elseif isWaiting

        Area(i) = "Waiting Area";

    elseif isCorridor

        Area(i) = "Corridor";

    else

        Area(i) = "Unclassified";

    end

end

% Summarize classifications by hospital dataset
WaitingCount = zeros(numDatasets,1);
CorridorCount = zeros(numDatasets,1);
UnclassifiedCount = zeros(numDatasets,1);
AmbiguousCount = zeros(numDatasets,1);

for d = 1:numDatasets

    selection = Dataset == folderNames(d);

    WaitingCount(d) = sum( ...
        selection & Area == "Waiting Area");

    CorridorCount(d) = sum( ...
        selection & Area == "Corridor");

    UnclassifiedCount(d) = sum( ...
        selection & Area == "Unclassified");

    AmbiguousCount(d) = sum( ...
        selection & Area == "Ambiguous");

end

TotalRecordings = WaitingCount + CorridorCount + ...
    UnclassifiedCount + AmbiguousCount;

ClassificationSummary = table( ...
    hospitalNames,departmentNames, ...
    WaitingCount,CorridorCount, ...
    UnclassifiedCount,AmbiguousCount, ...
    TotalRecordings, ...
    'VariableNames',{ ...
    'Hospital','Department','WaitingArea', ...
    'Corridor','Unclassified','Ambiguous', ...
    'TotalRecordings'});

fprintf('\nRECORDING CLASSIFICATION SUMMARY\n');
disp(ClassificationSummary);

fprintf('Total waiting area recordings: %d\n', ...
    sum(Area == "Waiting Area"));

fprintf('Total corridor recordings: %d\n', ...
    sum(Area == "Corridor"));

% Verify expected project classifications
if analysisMode == "project"

    expectedWaiting = [86;74;75;73;61];
    expectedCorridor = [86;81;0;52;66];

    if isequal(WaitingCount,expectedWaiting) && ...
       isequal(CorridorCount,expectedCorridor) && ...
       sum(UnclassifiedCount) == 0 && ...
       sum(AmbiguousCount) == 0

        fprintf('All expected location counts verified.\n');

    else

        warning('Location counts differ from expected values.');

    end

end


%% PART 4: PROCESS THE 35 dBA REFERENCE AUDIO

% The reference recording is used for exploratory
% digital amplitude comparisons only.
%
% It is not physically calibrated with the hospital
% recording devices.

hasReference = false;
RMS_ref_A = NaN;

fprintf('\nREFERENCE AUDIO ANALYSIS\n');

if strlength(string(referenceFile)) > 0 && ...
        isfile(referenceFile)

    try

        % Read reference audio
        [y_ref,Fs_ref] = audioread(referenceFile);

        % Convert multichannel reference audio to mono
        if size(y_ref,2) > 1
            y_ref = mean(y_ref,2);
        end

        % Verify reference signal
        if isempty(y_ref) || any(~isfinite(y_ref))
            error('Invalid reference audio.');
        end

        % Calculate reference measurements
        Peak_ref = max(abs(y_ref));

        RMS_ref = sqrt(mean(y_ref.^2));

        Duration_ref = length(y_ref)/Fs_ref;

        % Apply A-weighting
        AWeighting_ref = weightingFilter( ...
            'A-weighting',Fs_ref);

        y_ref_A = AWeighting_ref(y_ref);

        % Calculate A-weighted reference RMS
        RMS_ref_A = sqrt(mean(y_ref_A.^2));

        hasReference = isfinite(RMS_ref_A) && ...
            RMS_ref_A > 0;

        fprintf('Nominal reference level: %.1f dBA\n', ...
            reference_dBA);

        fprintf('Sampling frequency: %d Hz\n',Fs_ref);

        fprintf('Duration: %.4f seconds\n',Duration_ref);

        fprintf('Peak amplitude: %.8f\n',Peak_ref);

        fprintf('Original RMS amplitude: %.8f\n',RMS_ref);

        fprintf('A-weighted RMS amplitude: %.8f\n', ...
            RMS_ref_A);

    catch ME

        hasReference = false;

        warning('Reference processing failed: %s', ...
            ME.message);

    end

end

if hasReference

    fprintf('Exploratory reference analysis enabled.\n');

else

    fprintf('Exploratory reference analysis disabled.\n');

end


%% PART 5: INITIALIZE MEASUREMENT ARRAYS

% Each row corresponds to one hospital recording.
% NaN represents a measurement that is unavailable.

Processed = false(numFiles,1);
ProcessingError = strings(numFiles,1);

% Recording characteristics
SamplingFrequency_Hz = NaN(numFiles,1);
Duration_seconds = NaN(numFiles,1);
NumberOfSamples = NaN(numFiles,1);
NumberOfChannels = NaN(numFiles,1);

% Signal-processing measurements
PeakAmplitude = NaN(numFiles,1);
RMSAmplitude = NaN(numFiles,1);
DominantFrequency_Hz = NaN(numFiles,1);
AWeighted_RMS = NaN(numFiles,1);

% Exploratory reference measurements
Exploratory_Reference_Level = NaN(numFiles,1);
Relative_Reference_dB = NaN(numFiles,1);

% Audio quality measurements
SilentRecording = false(numFiles,1);
PotentialClipping_Percent = NaN(numFiles,1);

% Example recording for supporting graphs
exampleStored = false;


%% PART 6: PROCESS ALL HOSPITAL AUDIO RECORDINGS

fprintf('\n========================================\n');
fprintf('HOSPITAL AUDIO PROCESSING\n');
fprintf('========================================\n');

processingTimer = tic;

for i = 1:numFiles

    try

        %% 6A: READ AND PREPROCESS AUDIO

        % Read the original audio signal and
        % its individual sampling frequency
        [y_original,Fs] = audioread(FilePath(i));

        if isempty(y_original) || ...
                any(~isfinite(y_original(:)))

            error('Audio recording is empty or invalid.');

        end

        % Store recording characteristics
        SamplingFrequency_Hz(i) = Fs;

        NumberOfChannels(i) = size(y_original,2);

        NumberOfSamples(i) = size(y_original,1);

        Duration_seconds(i) = NumberOfSamples(i)/Fs;

        % Screen for samples approaching digital clipping
        PotentialClipping_Percent(i) = ...
            100*sum(abs(y_original(:)) >= ...
            clippingThreshold)/numel(y_original);

        % Convert stereo or multichannel audio to mono
        if size(y_original,2) > 1

            y = mean(y_original,2);

        else

            y = y_original;

        end

        y = y(:);

        % Identify completely silent mono signals
        SilentRecording(i) = all(y == 0);

        % Number of samples and sampling interval
        N = length(y);
        Ts = 1/Fs;


        %% 6B: PEAK AMPLITUDE

        % Peak amplitude is the maximum absolute
        % magnitude of the time-domain signal.
        %
        % Peak = max(|y[n]|)

        PeakAmplitude(i) = max(abs(y));


        %% 6C: ROOT-MEAN-SQUARE AMPLITUDE

        % RMS represents the overall signal magnitude.
        %
        % RMS = sqrt((1/N)*sum(y[n]^2))

        RMSAmplitude(i) = sqrt(mean(y.^2));


        %% 6D: A-WEIGHTING

        % A-weighting approximates the frequency
        % sensitivity of human hearing.
        %
        % Use the individual sampling frequency
        % of each recording when designing the filter.

        AWeighting = weightingFilter('A-weighting',Fs);

        % Apply the A-weighting filter
        y_A = AWeighting(y);

        % Calculate A-weighted RMS amplitude
        AWeighted_RMS(i) = sqrt(mean(y_A.^2));

        if ~isfinite(AWeighted_RMS(i))
            error('Invalid A-weighted RMS measurement.');
        end


        %% 6E: EXPLORATORY REFERENCE COMPARISON

        % Calculate the relative digital amplitude
        % difference from the reference recording.
        %
        % Relative dB = 20*log10(RMS_A/RMS_ref_A)
        %
        % These values are NOT calibrated SPL.

        if hasReference && AWeighted_RMS(i) > 0

            Relative_Reference_dB(i) = ...
                20*log10(AWeighted_RMS(i)/RMS_ref_A);

            Exploratory_Reference_Level(i) = ...
                reference_dBA + Relative_Reference_dB(i);

        end


        %% 6F: FREQUENCY ANALYSIS USING FFT

        % Transform the time-domain signal into
        % the frequency domain.

        Y = fft(y);

        % Calculate the two-sided amplitude spectrum
        P2 = abs(Y/N);

        % Convert to a one-sided amplitude spectrum
        P1 = P2(1:floor(N/2)+1);

        % Correct positive-frequency amplitudes.
        % Do not double the DC or Nyquist components.

        if mod(N,2) == 0

            P1(2:end-1) = 2*P1(2:end-1);

        else

            P1(2:end) = 2*P1(2:end);

        end

        % Create frequency vector in Hertz
        f = Fs*(0:floor(N/2))/N;

        % Identify the dominant non-DC frequency
        if numel(P1) > 1 && ...
                any(P1(2:end) > 0) && ...
                any(y ~= y(1))

            [~,maxIndex] = max(P1(2:end));

            DominantFrequency_Hz(i) = f(maxIndex+1);

        end


        %% 6G: STORE EXAMPLE SIGNAL

        % Retain the first successfully processed,
        % non-silent recording for supporting graphs.
        %
        % Only one example is stored to reduce
        % unnecessary memory usage.

        if ~exampleStored && ~SilentRecording(i)

            exampleSignal = y;
            exampleWeightedSignal = y_A;

            exampleTime = (0:N-1)'*Ts;

            exampleFrequency = f;
            exampleSpectrum = P1;

            exampleFs = Fs;
            exampleN = N;

            exampleRecording = Recording(i);
            exampleHospital = Hospital(i);
            exampleDepartment = Department(i);
            exampleArea = Area(i);

            exampleStored = true;

        end

        % Mark recording as successfully processed
        Processed(i) = true;

    catch ME

        % Record errors without stopping the analysis
        Processed(i) = false;

        ProcessingError(i) = string(ME.message);

        % Remove incomplete signal measurements
        PeakAmplitude(i) = NaN;
        RMSAmplitude(i) = NaN;
        AWeighted_RMS(i) = NaN;
        DominantFrequency_Hz(i) = NaN;
        Exploratory_Reference_Level(i) = NaN;
        Relative_Reference_dB(i) = NaN;

        warning('Failed to process %s: %s', ...
            Recording(i),ME.message);

    end

    % Display progress every 50 recordings
    if mod(i,50) == 0 || i == numFiles

        fprintf('Recordings processed: %d of %d\n', ...
            i,numFiles);

    end

end

elapsedTime = toc(processingTimer);

fprintf('\nProcessing time: %.2f seconds\n',elapsedTime);

if ~any(Processed)
    error('No recordings were successfully processed.');
end


%% PART 7: CREATE INDIVIDUAL RECORDING RESULTS TABLE

% Combine recording information and all calculated
% measurements into one comprehensive table.

Results = table( ...
    Recording, ...
    Hospital, ...
    Department, ...
    Area, ...
    Dataset, ...
    Processed, ...
    SamplingFrequency_Hz, ...
    Duration_seconds, ...
    NumberOfSamples, ...
    NumberOfChannels, ...
    PeakAmplitude, ...
    RMSAmplitude, ...
    DominantFrequency_Hz, ...
    AWeighted_RMS, ...
    Exploratory_Reference_Level, ...
    Relative_Reference_dB, ...
    SilentRecording, ...
    PotentialClipping_Percent, ...
    ProcessingError);


%% PART 8: CALCULATE HOSPITAL AND AREA STATISTICS

% Include successfully processed recordings with
% valid A-weighted RMS and recognized locations.

valid = Processed & ...
    isfinite(AWeighted_RMS) & ...
    (Area == "Waiting Area" | Area == "Corridor");

% Identify unique hospital, department and area groups
Groups = unique(Results(valid, ...
    {'Hospital','Department','Area'}),'rows');

numGroups = height(Groups);

% Initialize statistical arrays
NumberOfRecordings = zeros(numGroups,1);

Mean_AWeighted_RMS = NaN(numGroups,1);
SD_AWeighted_RMS = NaN(numGroups,1);
Median_AWeighted_RMS = NaN(numGroups,1);

Mean_RMSAmplitude = NaN(numGroups,1);
Mean_PeakAmplitude = NaN(numGroups,1);
Mean_DominantFrequency_Hz = NaN(numGroups,1);

Mean_Reference_Level = NaN(numGroups,1);
Mean_Relative_Reference_dB = NaN(numGroups,1);

% Calculate descriptive statistics for each group
for g = 1:numGroups

    selection = valid & ...
        Hospital == Groups.Hospital(g) & ...
        Department == Groups.Department(g) & ...
        Area == Groups.Area(g);

    NumberOfRecordings(g) = sum(selection);

    % A-weighted RMS statistics
    Mean_AWeighted_RMS(g) = ...
        mean(AWeighted_RMS(selection),'omitnan');

    SD_AWeighted_RMS(g) = ...
        std(AWeighted_RMS(selection),'omitnan');

    Median_AWeighted_RMS(g) = ...
        median(AWeighted_RMS(selection),'omitnan');

    % Additional signal-processing statistics
    Mean_RMSAmplitude(g) = ...
        mean(RMSAmplitude(selection),'omitnan');

    Mean_PeakAmplitude(g) = ...
        mean(PeakAmplitude(selection),'omitnan');

    Mean_DominantFrequency_Hz(g) = ...
        mean(DominantFrequency_Hz(selection),'omitnan');

    % Exploratory reference statistics
    Mean_Reference_Level(g) = ...
        mean(Exploratory_Reference_Level(selection), ...
        'omitnan');

    Mean_Relative_Reference_dB(g) = ...
        mean(Relative_Reference_dB(selection), ...
        'omitnan');

end

% Combine group information and statistics
Summary = [Groups,table( ...
    NumberOfRecordings, ...
    Mean_AWeighted_RMS, ...
    SD_AWeighted_RMS, ...
    Median_AWeighted_RMS, ...
    Mean_RMSAmplitude, ...
    Mean_PeakAmplitude, ...
    Mean_DominantFrequency_Hz, ...
    Mean_Reference_Level, ...
    Mean_Relative_Reference_dB)];

fprintf('\n========================================\n');
fprintf('HOSPITAL NOISE ANALYSIS RESULTS\n');
fprintf('========================================\n');

disp(Summary);


%% PART 9: OUTPATIENT AND EMERGENCY COMPARISON GRAPHS

% Generate separate figures for outpatient and
% emergency departments.
%
% Each figure contains:
% 1. Waiting area comparisons across hospitals
% 2. Corridor comparisons across hospitals
%
% Error bars represent one standard deviation.
% Missing hospital groups are not displayed as zero.

departments = ["Outpatient","Emergency"];
areas = ["Waiting Area","Corridor"];

for d = 1:numel(departments)

    departmentSelection = ...
        Summary.Department == departments(d);

    if ~any(departmentSelection)
        continue;
    end

    % Use consistent vertical limits within
    % each department comparison figure.
    upperLimit = max( ...
        Summary.Mean_AWeighted_RMS(departmentSelection) + ...
        Summary.SD_AWeighted_RMS(departmentSelection));

    upperLimit = max(upperLimit*1.25,eps);

    fig = figure('Color','w', ...
        'Position',[100 100 1200 500]);

    tiledlayout(1,2, ...
        'TileSpacing','compact', ...
        'Padding','compact');

    for a = 1:numel(areas)

        nexttile;

        selection = departmentSelection & ...
            Summary.Area == areas(a);

        T = Summary(selection,:);

        if isempty(T)

            title(areas(a));

            text(0.5,0.5,'No recordings available', ...
                'HorizontalAlignment','center');

            axis off;
            continue;

        end

        x = 1:height(T);

        % Plot mean A-weighted RMS
        bar(x,T.Mean_AWeighted_RMS, ...
            'FaceColor',[0.20 0.48 0.72]);

        hold on;

        % Plot standard deviation error bars
        errorbar(x,T.Mean_AWeighted_RMS, ...
            T.SD_AWeighted_RMS, ...
            'k','LineStyle','none', ...
            'LineWidth',1.3);

        % Display sample sizes above each bar
        for k = 1:height(T)

            text(x(k), ...
                T.Mean_AWeighted_RMS(k) + ...
                T.SD_AWeighted_RMS(k) + ...
                upperLimit*0.025, ...
                sprintf('n = %d',T.NumberOfRecordings(k)), ...
                'HorizontalAlignment','center', ...
                'FontSize',10);

        end

        xticks(x);
        xticklabels(T.Hospital);
        xtickangle(15);

        ylabel('Mean A-weighted RMS amplitude');

        title(areas(a));

        ylim([0 upperLimit]);

        grid on;
        box on;
        hold off;

    end

    sgtitle(departments(d) + ...
        " Department Noise Comparison");

    % Export high-resolution comparison figure
    exportgraphics(fig,fullfile(outputFolder, ...
        departments(d) + "_Comparison.png"), ...
        'Resolution',300);

end


%% PART 10: TIME-DOMAIN AND FREQUENCY-DOMAIN GRAPHS

if exampleStored

    %% 10A: TIME-DOMAIN WAVEFORM

    % Display the example audio waveform over time.

    fig = figure('Color','w', ...
        'Position',[100 100 900 450]);

    plot(exampleTime,exampleSignal, ...
        'Color',[0.20 0.48 0.72]);

    xlabel('Time (seconds)');
    ylabel('Digital amplitude');

    title('Example Hospital Audio Waveform');

    subtitle(exampleHospital + " | " + ...
        exampleDepartment + " | " + exampleArea);

    grid on;

    exportgraphics(fig,fullfile(outputFolder, ...
        'Time_Domain_Waveform.png'), ...
        'Resolution',300);


    %% 10B: FREQUENCY-DOMAIN SPECTRUM

    % Display the one-sided FFT amplitude spectrum.

    fig = figure('Color','w', ...
        'Position',[100 100 900 450]);

    plot(exampleFrequency,exampleSpectrum, ...
        'Color',[0.20 0.48 0.72]);

    xlabel('Frequency (Hz)');
    ylabel('Amplitude');

    title('Example Hospital Audio Frequency Spectrum');

    subtitle(exampleHospital + " | " + exampleArea);

    % Focus on lower-frequency components
    xlim([0 min(2000,exampleFs/2)]);

    grid on;

    exportgraphics(fig,fullfile(outputFolder, ...
        'Frequency_Spectrum.png'), ...
        'Resolution',300);


    %% 10C: EFFECT OF A-WEIGHTING

    % Calculate the frequency spectrum of the
    % A-weighted example signal.

    YA = fft(exampleWeightedSignal);

    PA2 = abs(YA/exampleN);

    PA1 = PA2(1:floor(exampleN/2)+1);

    if mod(exampleN,2) == 0

        PA1(2:end-1) = 2*PA1(2:end-1);

    else

        PA1(2:end) = 2*PA1(2:end);

    end

    % Compare original and A-weighted spectra
    fig = figure('Color','w', ...
        'Position',[100 100 900 450]);

    plot(exampleFrequency,exampleSpectrum, ...
        'b','LineWidth',1);

    hold on;

    plot(exampleFrequency,PA1, ...
        'r','LineWidth',1);

    xlabel('Frequency (Hz)');
    ylabel('Amplitude');

    title('Effect of A-Weighting on Audio Spectrum');

    subtitle(exampleHospital + " | " + exampleArea);

    legend('Original Signal','A-Weighted Signal');

    xlim([0 min(5000,exampleFs/2)]);

    grid on;
    hold off;

    exportgraphics(fig,fullfile(outputFolder, ...
        'A_Weighting_Comparison.png'), ...
        'Resolution',300);

end


%% PART 11: DISTRIBUTION OF A-WEIGHTED RMS AMPLITUDES

% Box plots visualize the median, interquartile
% range, variability and potential outliers.

if any(valid)

    fig = figure('Color','w', ...
        'Position',[100 100 1400 600]);

    tiledlayout(1,2, ...
        'TileSpacing','compact', ...
        'Padding','compact');

    for d = 1:numel(departments)

        nexttile;

        selection = valid & ...
            Department == departments(d);

        if ~any(selection)

            title(departments(d));
            axis off;
            continue;

        end

        % Combine hospital and area labels
        groupLabels = Hospital(selection) + ...
            " - " + Area(selection);

        boxchart(categorical(groupLabels), ...
            AWeighted_RMS(selection));

        ylabel('A-weighted RMS amplitude');

        title(departments(d) + " Department");

        xtickangle(35);

        grid on;

    end

    sgtitle('Distribution of Hospital Audio Measurements');

    exportgraphics(fig,fullfile(outputFolder, ...
        'AWeighted_RMS_Boxplots.png'), ...
        'Resolution',300);

end


%% PART 12: EXPLORATORY REFERENCE COMPARISONS

% These comparisons use an uncalibrated digital
% reference recording with a nominal level of 35 dBA.
%
% Results are supplementary and do not represent
% validated environmental sound pressure levels.

if hasReference && ...
        any(isfinite(Summary.Mean_Reference_Level))

    %% 12A: REFERENCE-BASED LEVEL COMPARISON

    fig = figure('Color','w', ...
        'Position',[100 100 1400 600]);

    tiledlayout(1,2, ...
        'TileSpacing','compact', ...
        'Padding','compact');

    for d = 1:numel(departments)

        nexttile;

        selection = ...
            Summary.Department == departments(d) & ...
            isfinite(Summary.Mean_Reference_Level);

        T = Summary(selection,:);

        if isempty(T)

            title(departments(d));
            axis off;
            continue;

        end

        labels = T.Hospital + " - " + T.Area;

        bar(T.Mean_Reference_Level, ...
            'FaceColor',[0.20 0.48 0.72]);

        hold on;

        yline(reference_dBA,'--r', ...
            'Nominal reference');

        xticks(1:height(T));
        xticklabels(labels);
        xtickangle(35);

        ylabel('Uncalibrated reference-based level');

        title(departments(d));

        grid on;
        hold off;

    end

    sgtitle('Exploratory Reference Comparison - Uncalibrated');

    exportgraphics(fig,fullfile(outputFolder, ...
        'Exploratory_Reference_Comparison.png'), ...
        'Resolution',300);


    %% 12B: RELATIVE DIGITAL AMPLITUDE DIFFERENCE

    fig = figure('Color','w', ...
        'Position',[100 100 1400 600]);

    tiledlayout(1,2, ...
        'TileSpacing','compact', ...
        'Padding','compact');

    for d = 1:numel(departments)

        nexttile;

        selection = ...
            Summary.Department == departments(d) & ...
            isfinite(Summary.Mean_Relative_Reference_dB);

        T = Summary(selection,:);

        if isempty(T)

            title(departments(d));
            axis off;
            continue;

        end

        labels = T.Hospital + " - " + T.Area;

        bar(T.Mean_Relative_Reference_dB, ...
            'FaceColor',[0.20 0.48 0.72]);

        hold on;

        yline(0,'--r','Digital reference');

        xticks(1:height(T));
        xticklabels(labels);
        xtickangle(35);

        ylabel('Relative digital amplitude (dB)');

        title(departments(d));

        grid on;
        hold off;

    end

    sgtitle('Relative Digital Amplitude Compared with Reference');

    exportgraphics(fig,fullfile(outputFolder, ...
        'Exploratory_Reference_Difference.png'), ...
        'Resolution',300);

end


%% PART 13: QUALITY CONTROL AND EXCEL EXPORT

% Identify failed recordings
FailedRecordings = Results(~Processed,:);

% Identify classification issues
ClassificationIssues = Results( ...
    Area == "Unclassified" | Area == "Ambiguous",:);

% Identify unusually short recordings.
% These recordings are retained in the main analysis.
ShortRecordings = Results( ...
    Processed & ...
    Duration_seconds < shortDurationThreshold,:);

% Identify recordings with potential quality issues
QualityIssues = Results( ...
    Processed & ...
    (SilentRecording | PotentialClipping_Percent > 0),:);

% Verify the mathematical relationship between
% RMS amplitude and peak amplitude.
invalidRMS = Processed & ...
    (RMSAmplitude > PeakAmplitude + 1e-12);

% Create recording characteristics summary
RecordingCharacteristics = table( ...
    numFiles, ...
    sum(Processed), ...
    sum(~Processed), ...
    sum(Processed & NumberOfChannels == 1), ...
    sum(Processed & NumberOfChannels == 2), ...
    sum(Processed & SilentRecording), ...
    sum(Processed & PotentialClipping_Percent > 0), ...
    min(Duration_seconds(Processed)), ...
    max(Duration_seconds(Processed)), ...
    mean(Duration_seconds(Processed)), ...
    elapsedTime, ...
    'VariableNames',{ ...
    'TotalRecordings', ...
    'SuccessfullyProcessed', ...
    'FailedRecordings', ...
    'MonoRecordings', ...
    'StereoRecordings', ...
    'SilentRecordings', ...
    'PotentialClippingRecordings', ...
    'MinimumDuration_seconds', ...
    'MaximumDuration_seconds', ...
    'MeanDuration_seconds', ...
    'ProcessingTime_seconds'});

% Document methodological limitations
AnalysisNotes = table([
    "A-weighted RMS is the primary comparison metric."
    "Digital amplitude is not calibrated sound pressure."
    "Recording devices may have different microphone gains."
    "Multichannel audio was averaged to mono."
    "Recording durations and sampling frequencies may vary."
    "Group statistics give equal weight to each recording."
    "Error bars represent one standard deviation."
    "Reference-based estimates are exploratory and uncalibrated."
    "Reference comparisons cannot establish WHO guideline compliance."
    "Short recordings were flagged but retained."
    "Potential clipping was screened using a threshold of 0.99."
    "No statistical significance is inferred from descriptive statistics."
    "Only appropriately authorized recordings should be analyzed."
    ],'VariableNames',{'AnalysisNotes'});

% Reference information for reproducibility
ReferenceInformation = table( ...
    hasReference,reference_dBA,RMS_ref_A, ...
    'VariableNames',{ ...
    'ReferenceAvailable', ...
    'NominalReferenceLevel', ...
    'Reference_AWeighted_RMS'});

% Define Excel output filename
excelFile = fullfile(outputFolder, ...
    'Hospital_Noise_Master_Results.xlsx');

% Remove previous workbook to prevent outdated
% results from remaining in the worksheets.
if isfile(excelFile)
    delete(excelFile);
end

% Export all results
writetable(Results,excelFile, ...
    'Sheet','All Recordings');

writetable(Summary,excelFile, ...
    'Sheet','Group Summary');

writetable(DatasetConfiguration,excelFile, ...
    'Sheet','Dataset Configuration');

writetable(ClassificationSummary,excelFile, ...
    'Sheet','Classification Summary');

writetable(RecordingCharacteristics,excelFile, ...
    'Sheet','Recording Characteristics');

writetable(FailedRecordings,excelFile, ...
    'Sheet','Failed Recordings');

writetable(ClassificationIssues,excelFile, ...
    'Sheet','Classification Issues');

writetable(ShortRecordings,excelFile, ...
    'Sheet','Short Recordings');

writetable(QualityIssues,excelFile, ...
    'Sheet','Quality Issues');

writetable(ReferenceInformation,excelFile, ...
    'Sheet','Reference Information');

writetable(AnalysisNotes,excelFile, ...
    'Sheet','Analysis Notes');


%% PART 14: FINAL PROJECT VERIFICATION

fprintf('\n========================================\n');
fprintf('FINAL HOSPITAL NOISE ANALYSIS SUMMARY\n');
fprintf('========================================\n');

fprintf('\nDATASET INFORMATION\n');

fprintf('Total recordings: %d\n',numFiles);

fprintf('Successfully processed: %d\n',sum(Processed));

fprintf('Failed recordings: %d\n',sum(~Processed));

fprintf('Outpatient recordings: %d\n', ...
    sum(Department == "Outpatient"));

fprintf('Emergency department recordings: %d\n', ...
    sum(Department == "Emergency"));

fprintf('Waiting area recordings: %d\n', ...
    sum(Area == "Waiting Area"));

fprintf('Corridor recordings: %d\n', ...
    sum(Area == "Corridor"));

fprintf('Recordings included in group analysis: %d\n', ...
    sum(valid));

fprintf('Hospital and location groups: %d\n',numGroups);


fprintf('\nSIGNAL-PROCESSING VERIFICATION\n');

fprintf('Valid peak measurements: %d\n', ...
    sum(Processed & isfinite(PeakAmplitude)));

fprintf('Valid RMS measurements: %d\n', ...
    sum(Processed & isfinite(RMSAmplitude)));

fprintf('Valid A-weighted RMS measurements: %d\n', ...
    sum(Processed & isfinite(AWeighted_RMS)));

fprintf('Valid dominant frequency measurements: %d\n', ...
    sum(Processed & isfinite(DominantFrequency_Hz)));

fprintf('Valid exploratory reference estimates: %d\n', ...
    sum(Processed & isfinite(Exploratory_Reference_Level)));

fprintf('RMS measurements exceeding peak: %d\n', ...
    sum(invalidRMS));


fprintf('\nAUDIO QUALITY INFORMATION\n');

fprintf('Classification issues: %d\n', ...
    height(ClassificationIssues));

fprintf('Silent recordings: %d\n', ...
    sum(Processed & SilentRecording));

fprintf('Potential clipping recordings: %d\n', ...
    sum(Processed & PotentialClipping_Percent > 0));

fprintf('Recordings shorter than %.1f second: %d\n', ...
    shortDurationThreshold,height(ShortRecordings));

fprintf('Mono recordings: %d\n', ...
    sum(Processed & NumberOfChannels == 1));

fprintf('Stereo recordings: %d\n', ...
    sum(Processed & NumberOfChannels == 2));

fprintf('\nSampling frequencies present (Hz):\n');

disp(unique(SamplingFrequency_Hz(Processed)));

fprintf('Minimum duration: %.4f seconds\n', ...
    min(Duration_seconds(Processed)));

fprintf('Maximum duration: %.4f seconds\n', ...
    max(Duration_seconds(Processed)));

fprintf('Mean duration: %.4f seconds\n', ...
    mean(Duration_seconds(Processed)));


%% DISPLAY FINAL GROUP RESULTS

fprintf('\n========================================\n');
fprintf('FINAL GROUP STATISTICS\n');
fprintf('========================================\n');

disp(Summary(:,{ ...
    'Hospital', ...
    'Department', ...
    'Area', ...
    'NumberOfRecordings', ...
    'Mean_AWeighted_RMS', ...
    'SD_AWeighted_RMS', ...
    'Median_AWeighted_RMS', ...
    'Mean_RMSAmplitude', ...
    'Mean_PeakAmplitude', ...
    'Mean_DominantFrequency_Hz'}));


%% DISPLAY OUTPUT LOCATIONS

fprintf('\n========================================\n');
fprintf('OUTPUT FILES\n');
fprintf('========================================\n');

fprintf('\nExcel results saved to:\n%s\n',excelFile);

fprintf('\nFigures saved to:\n%s\n',outputFolder);

fprintf('\nAudio processing time: %.2f seconds\n', ...
    elapsedTime);

if exampleStored

    fprintf('\nExample recording used for graphs:\n%s\n', ...
        exampleRecording);

end

if analysisMode == "project" && ...
        sum(valid) == 654 && numGroups == 9 && ...
        ~any(invalidRMS)

    fprintf('\nAll expected project groups verified!\n');

end

fprintf('\n========================================\n');
fprintf('HOSPITAL NOISE ANALYSIS COMPLETE!\n');
fprintf('========================================\n');
