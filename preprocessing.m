%% ========================================================================
%% PREPROCESSING.M - COMPLETE GAIT AUTHENTICATION PREPROCESSING PIPELINE
%% ========================================================================
%% ML Engineer: GRAKU
%% Course: Gait-Based Authentication using Accelerometer Data
%% Date: November 2025
%% 
%% This file implements the complete preprocessing pipeline for gait 
%% authentication including:
%% 1. Data loading from 20 CSV files (10 users × 2 sessions)
%% 2. 5-second non-overlapping segmentation 
%% 3. Optional high-pass filtering (extra credit)
%% 4. Z-score normalization
%% 5. Comprehensive logging for report generation
%% ========================================================================

function [all_segments, preprocessing_stats] = preprocess_all(data_folder, num_users, apply_filter)
%PREPROCESS_ALL Complete preprocessing pipeline with detailed logging
%
% This function executes the entire preprocessing pipeline and generates
% comprehensive statistics for report writing.
%
% INPUTS:
%   data_folder  - String path to folder containing CSV files (default: 'data/')
%   num_users    - Number of users to process (default: 10)  
%   apply_filter - Boolean to apply high-pass filter (default: false)
%
% OUTPUTS:
%   all_segments        - Cell array {users × files} containing segmented data
%   preprocessing_stats - Structure containing all statistics for report
%
% USAGE EXAMPLES:
%   [segments, stats] = preprocess_all('data/', 10, false);  % No filter
%   [segments, stats] = preprocess_all('data/', 10, true);   % With filter
%
% REPORT INTEGRATION:
%   The preprocessing_stats structure contains all metrics needed for
%   the methodology and results sections of your report.

    if nargin < 1, data_folder = 'data/'; end
    if nargin < 2, num_users = 10; end
    if nargin < 3, apply_filter = false; end

    % Initialize comprehensive statistics structure
    preprocessing_stats = struct();
    preprocessing_stats.timestamp = datestr(now, 'yyyy-mm-dd HH:MM:SS');
    preprocessing_stats.matlab_version = version;
    
    fprintf('\n');
    fprintf('████████████████████████████████████████████████████████████████████\n');
    fprintf('███          GAIT AUTHENTICATION PREPROCESSING PIPELINE          ███\n');  
    fprintf('████████████████████████████████████████████████████████████████████\n');
    fprintf('ML Engineer: GRAKU\n');
    fprintf('Processing started: %s\n', preprocessing_stats.timestamp);
    fprintf('MATLAB Version: %s\n', preprocessing_stats.matlab_version);
    fprintf('████████████████████████████████████████████████████████████████████\n\n');

    %% STEP 1: DATA LOADING
    fprintf('STEP 1: DATA LOADING AND ANALYSIS\n');
    fprintf('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓\n\n');
    
    tic;
    [all_data, fs, loading_stats] = loadAllUserData(data_folder, num_users);
    loading_time = toc;
    
    preprocessing_stats.loading = loading_stats;
    preprocessing_stats.loading.time_seconds = loading_time;
    preprocessing_stats.sampling_frequency = fs;
    
    fprintf('✓ DATA LOADING COMPLETED SUCCESSFULLY\n');
    fprintf('  Total loading time: %.2f seconds\n', loading_time);
    fprintf('  Files processed: %d\n', loading_stats.total_files);
    fprintf('  Total data points: %d\n', loading_stats.total_samples);
    fprintf('  Estimated file size: %.2f MB\n\n', loading_stats.estimated_size_mb);

    %% STEP 2: DATA SEGMENTATION  
    fprintf('STEP 2: DATA SEGMENTATION AND WINDOWING\n');
    fprintf('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓\n\n');
    
    tic;
    [all_segments, segmentation_stats] = segmentAllData(all_data, fs);
    segmentation_time = toc;
    
    preprocessing_stats.segmentation = segmentation_stats;
    preprocessing_stats.segmentation.time_seconds = segmentation_time;
    
    fprintf('✓ DATA SEGMENTATION COMPLETED SUCCESSFULLY\n');
    fprintf('  Total segmentation time: %.2f seconds\n', segmentation_time);
    fprintf('  Segments per file: %d\n', segmentation_stats.segments_per_file);
    fprintf('  Total segments created: %d\n', segmentation_stats.total_segments);
    fprintf('  Segment size: %d samples × 3 axes\n\n', segmentation_stats.samples_per_segment);

    %% STEP 3: OPTIONAL HIGH-PASS FILTERING
    if apply_filter
        fprintf('STEP 3: ADVANCED SIGNAL PROCESSING (HIGH-PASS FILTERING)\n');
        fprintf('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓\n\n');
        
        tic;
        [all_segments, filtering_stats] = applyHighPassFilter(all_segments, fs);
        filtering_time = toc;
        
        preprocessing_stats.filtering = filtering_stats;
        preprocessing_stats.filtering.time_seconds = filtering_time;
        preprocessing_stats.filtering.applied = true;
        
        fprintf('✓ HIGH-PASS FILTERING COMPLETED SUCCESSFULLY\n');
        fprintf('  Total filtering time: %.2f seconds\n', filtering_time);
        fprintf('  Filter type: %s\n', filtering_stats.filter_type);
        fprintf('  Cutoff frequency: %.1f Hz\n\n', filtering_stats.cutoff_freq);
    else
        fprintf('STEP 3: SIGNAL PROCESSING SKIPPED (No filtering applied)\n\n');
        preprocessing_stats.filtering.applied = false;
    end

    %% FINAL STATISTICS AND VALIDATION
    fprintf('STEP 4: FINAL VALIDATION AND STATISTICS\n');
    fprintf('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓\n\n');
    
    [validation_stats] = validatePreprocessedData(all_segments);
    preprocessing_stats.validation = validation_stats;
    
    total_time = loading_time + segmentation_time;
    if apply_filter
        total_time = total_time + filtering_time;
    end
    preprocessing_stats.total_processing_time = total_time;
    
    % Generate comprehensive report summary
    generatePreprocessingReport(preprocessing_stats);
    
    fprintf('████████████████████████████████████████████████████████████████████\n');
    fprintf('███                PREPROCESSING PIPELINE COMPLETED               ███\n');
    fprintf('████████████████████████████████████████████████████████████████████\n\n');
end

%% ========================================================================
%% STEP 1: DATA LOADING WITH COMPREHENSIVE STATISTICS
%% ========================================================================

function [all_data, fs, loading_stats] = loadAllUserData(data_folder, num_users)
%LOADALLUSERDATA Load all CSV files with detailed analysis and logging

    fprintf('┌─ DATA LOADING SPECIFICATIONS ─────────────────────────────────────────┐\n');
    fprintf('│ Data Folder: %s                                                    │\n', data_folder);
    fprintf('│ Number of Users: %d                                                   │\n', num_users);
    fprintf('│ Files per User: 2 (FD = First Day, MD = Mid Day)                     │\n');
    fprintf('│ Total Files: %d                                                      │\n', num_users * 2);
    fprintf('│ Expected Columns: 7 (time, 3×acceleration, 3×data_score)            │\n');
    fprintf('│ File Format: CSV without headers (numeric data only)                 │\n');
    fprintf('└───────────────────────────────────────────────────────────────────────┘\n\n');

    file_types = {'FD', 'MD'};
    all_data = cell(num_users, 2);
    
    % Initialize statistics tracking
    loading_stats = struct();
    loading_stats.individual_files = [];
    loading_stats.total_files = 0;
    loading_stats.total_samples = 0;
    loading_stats.file_sizes = [];
    loading_stats.durations = [];
    loading_stats.sample_counts = [];
    
    fprintf('LOADING INDIVIDUAL FILES:\n');
    fprintf('┌─────┬─────┬─────────┬─────────┬────────────┬──────────────────────────┐\n');
    fprintf('│User │File │ Samples │Duration │File Size(KB)│ Status                   │\n');
    fprintf('├─────┼─────┼─────────┼─────────┼────────────┼──────────────────────────┤\n');
    
    for user = 1:num_users
        for file_idx = 1:2
            file_type = file_types{file_idx};
            filename = sprintf('U%dNW_%s.csv', user, file_type);
            filepath = fullfile(data_folder, filename);
            
            try
                % Load and analyze file
                raw_data = readmatrix(filepath);
                file_info = dir(filepath);
                
                % Validate file structure
                if size(raw_data, 2) ~= 7
                    error('Invalid file format: expected 7 columns, got %d', size(raw_data, 2));
                end
                
                % Extract data components
                time_data = raw_data(:, 1);
                acc_data = raw_data(:, 2:4);   % x, y, z acceleration
                score_data = raw_data(:, 5:7); % x, y, z data scores
                
                % Calculate file statistics
                num_samples = size(raw_data, 1);
                duration = time_data(end) - time_data(1);
                file_size_kb = file_info.bytes / 1024;
                
                % Store structured data
                all_data{user, file_idx} = struct(...
                    'time', time_data, ...
                    'acc', acc_data, ...
                    'scores', score_data, ...
                    'user_id', user, ...
                    'file_type', file_type, ...
                    'filename', filename, ...
                    'num_samples', num_samples, ...
                    'duration', duration, ...
                    'file_size_bytes', file_info.bytes);
                
                % Update statistics
                loading_stats.total_files = loading_stats.total_files + 1;
                loading_stats.total_samples = loading_stats.total_samples + num_samples;
                loading_stats.file_sizes(end+1) = file_size_kb;
                loading_stats.durations(end+1) = duration;
                loading_stats.sample_counts(end+1) = num_samples;
                
                % Store individual file stats
                file_stats = struct(...
                    'user_id', user, ...
                    'file_type', file_type, ...
                    'filename', filename, ...
                    'samples', num_samples, ...
                    'duration', duration, ...
                    'file_size_kb', file_size_kb);
                loading_stats.individual_files = [loading_stats.individual_files; file_stats];
                
                fprintf('│ %2d  │ %s  │ %7d │ %6.1fs │ %8.1f   │ ✓ Loaded successfully    │\n', ...
                        user, file_type, num_samples, duration, file_size_kb);
                
            catch ME
                fprintf('│ %2d  │ %s  │    -    │   -     │     -      │ ✗ ERROR: %s │\n', ...
                        user, file_type, ME.message);
                error('Failed to load %s: %s', filename, ME.message);
            end
        end
    end
    
    fprintf('└─────┴─────┴─────────┴─────────┴────────────┴──────────────────────────┘\n\n');
    
    %% CALCULATE SAMPLING FREQUENCY AND DATA CHARACTERISTICS
    fprintf('SAMPLING FREQUENCY ANALYSIS:\n');
    
    % Use first file for sampling rate calculation
    time_vec = all_data{1,1}.time;
    time_diffs = diff(time_vec);
    
    % Statistical analysis of time differences
    dt_mean = mean(time_diffs);
    dt_std = std(time_diffs);
    dt_min = min(time_diffs);
    dt_max = max(time_diffs);
    
    fs = 1 / dt_mean;
    
    loading_stats.dt_mean = dt_mean;
    loading_stats.dt_std = dt_std;
    loading_stats.dt_range = [dt_min, dt_max];
    loading_stats.fs_measured = fs;
    loading_stats.avg_samples_per_file = loading_stats.total_samples / loading_stats.total_files;
    loading_stats.total_duration_hours = sum(loading_stats.durations) / 3600;
    loading_stats.estimated_size_mb = sum(loading_stats.file_sizes) / 1024;
    
    fprintf('┌─ SAMPLING CHARACTERISTICS ────────────────────────────────────────────┐\n');
    fprintf('│ Mean time step (Δt): %.6f seconds                               │\n', dt_mean);
    fprintf('│ Time step std dev: %.6f seconds                                 │\n', dt_std);
    fprintf('│ Time step range: [%.6f, %.6f] seconds                        │\n', dt_min, dt_max);
    fprintf('│ Calculated sampling frequency: %.2f Hz                            │\n', fs);
    fprintf('│ Samples per second: %.1f                                          │\n', fs);
    fprintf('│ Average samples per file: %.0f                                    │\n', loading_stats.avg_samples_per_file);
    fprintf('│ Total recording duration: %.2f hours                             │\n', loading_stats.total_duration_hours);
    fprintf('└────────────────────────────────────────────────────────────────────────┘\n\n');
    
    %% DATA QUALITY ASSESSMENT
    fprintf('DATA QUALITY ASSESSMENT:\n');
    
    % Analyze acceleration ranges across all files
    all_acc_data = [];
    all_score_data = [];
    
    for user = 1:num_users
        for file_idx = 1:2
            all_acc_data = [all_acc_data; all_data{user, file_idx}.acc];
            all_score_data = [all_score_data; all_data{user, file_idx}.scores];
        end
    end
    
    acc_stats = struct();
    acc_stats.mean = mean(all_acc_data);
    acc_stats.std = std(all_acc_data);
    acc_stats.min = min(all_acc_data);
    acc_stats.max = max(all_acc_data);
    acc_stats.range = acc_stats.max - acc_stats.min;
    
    score_stats = struct();
    score_stats.mean = mean(all_score_data);
    score_stats.std = std(all_score_data);
    score_stats.min = min(all_score_data);
    score_stats.max = max(all_score_data);
    score_stats.range = score_stats.max - score_stats.min;
    
    loading_stats.acceleration_stats = acc_stats;
    loading_stats.score_stats = score_stats;
    
    fprintf('┌─ ACCELERATION DATA STATISTICS ────────────────────────────────────────┐\n');
    fprintf('│                │    X-axis   │    Y-axis   │    Z-axis   │          │\n');
    fprintf('├────────────────┼─────────────┼─────────────┼─────────────┤          │\n');
    fprintf('│ Mean (m/s²)    │ %9.4f   │ %9.4f   │ %9.4f   │          │\n', acc_stats.mean);
    fprintf('│ Std Dev (m/s²) │ %9.4f   │ %9.4f   │ %9.4f   │          │\n', acc_stats.std);
    fprintf('│ Min (m/s²)     │ %9.4f   │ %9.4f   │ %9.4f   │          │\n', acc_stats.min);
    fprintf('│ Max (m/s²)     │ %9.4f   │ %9.4f   │ %9.4f   │          │\n', acc_stats.max);
    fprintf('│ Range (m/s²)   │ %9.4f   │ %9.4f   │ %9.4f   │          │\n', acc_stats.range);
    fprintf('└────────────────┴─────────────┴─────────────┴─────────────┘          │\n\n');
    
    fprintf('┌─ DATA SCORE STATISTICS ───────────────────────────────────────────────┐\n');
    fprintf('│                │  X-score    │  Y-score    │  Z-score    │          │\n');
    fprintf('├────────────────┼─────────────┼─────────────┼─────────────┤          │\n');
    fprintf('│ Mean           │ %9.2f   │ %9.2f   │ %9.2f   │          │\n', score_stats.mean);
    fprintf('│ Std Dev        │ %9.2f   │ %9.2f   │ %9.2f   │          │\n', score_stats.std);
    fprintf('│ Min            │ %9.2f   │ %9.2f   │ %9.2f   │          │\n', score_stats.min);
    fprintf('│ Max            │ %9.2f   │ %9.2f   │ %9.2f   │          │\n', score_stats.max);
    fprintf('│ Range          │ %9.2f   │ %9.2f   │ %9.2f   │          │\n', score_stats.range);
    fprintf('└────────────────┴─────────────┴─────────────┴─────────────┘          │\n\n');
end

%% ========================================================================
%% STEP 2: DATA SEGMENTATION WITH COMPREHENSIVE ANALYSIS
%% ========================================================================

function [all_segments, segmentation_stats] = segmentAllData(all_data, fs)
%SEGMENTALLDATA Segment data into 5-second non-overlapping windows

    window_duration = 5;  % seconds (as specified by lecturer)
    overlap_ratio = 0;    % no overlap (as specified by lecturer)
    
    fprintf('┌─ SEGMENTATION SPECIFICATIONS ─────────────────────────────────────────┐\n');
    fprintf('│ Window Duration: %d seconds                                           │\n', window_duration);
    fprintf('│ Overlap Ratio: %.0f%% (non-overlapping windows)                       │\n', overlap_ratio * 100);
    fprintf('│ Sampling Frequency: %.2f Hz                                         │\n', fs);
    fprintf('│ Expected Samples per Window: %d                                      │\n', round(window_duration * fs));
    fprintf('│ Window Boundaries: 0-4s, 5-9s, 10-14s, ..., 355-359s               │\n');
    fprintf('└────────────────────────────────────────────────────────────────────────┘\n\n');
    
    % Calculate window parameters
    window_samples = round(window_duration * fs);
    hop_samples = window_samples;  % No overlap
    
    [num_users, num_files] = size(all_data);
    all_segments = cell(num_users, num_files);
    
    % Initialize segmentation statistics
    segmentation_stats = struct();
    segmentation_stats.window_duration = window_duration;
    segmentation_stats.window_samples = window_samples;
    segmentation_stats.samples_per_segment = window_samples;
    segmentation_stats.overlap_ratio = overlap_ratio;
    segmentation_stats.hop_samples = hop_samples;
    segmentation_stats.total_segments = 0;
    segmentation_stats.segments_per_file = 0;
    segmentation_stats.user_segment_counts = zeros(num_users, num_files);
    
    fprintf('SEGMENTING DATA FOR EACH USER AND FILE:\n');
    fprintf('┌─────┬─────┬─────────┬──────────┬─────────┬──────────────────────────┐\n');
    fprintf('│User │File │Duration │ Samples  │Segments │ Time Coverage            │\n');
    fprintf('├─────┼─────┼─────────┼──────────┼─────────┼──────────────────────────┤\n');
    
    for user = 1:num_users
        for file_idx = 1:num_files
            data = all_data{user, file_idx};
            
            % Calculate number of complete windows
            total_samples = length(data.time);
            num_windows = floor(total_samples / window_samples);
            
            % Initialize segments
            segments = cell(num_windows, 1);
            
            % Extract each segment
            for win_idx = 1:num_windows
                start_idx = (win_idx - 1) * window_samples + 1;
                end_idx = start_idx + window_samples - 1;
                
                % Extract raw data
                seg_acc_raw = data.acc(start_idx:end_idx, :);
                seg_scores_raw = data.scores(start_idx:end_idx, :);
                seg_time_start = data.time(start_idx);
                seg_time_end = data.time(end_idx);
                
                % Apply z-score normalization
                seg_acc_norm = normalize(seg_acc_raw);
                seg_scores_norm = normalize(seg_scores_raw);
                
                % Handle NaN values (if any occur during normalization)
                seg_acc_norm(isnan(seg_acc_norm)) = 0;
                seg_scores_norm(isnan(seg_scores_norm)) = 0;
                
                % Create segment structure
                segment = struct(...
                    'acc_raw', seg_acc_raw, ...
                    'scores_raw', seg_scores_raw, ...
                    'acc_norm', seg_acc_norm, ...
                    'scores_norm', seg_scores_norm, ...
                    'time_start', seg_time_start, ...
                    'time_end', seg_time_end, ...
                    'user_id', user, ...
                    'file_type', data.file_type, ...
                    'segment_idx', win_idx, ...
                    'time_window', sprintf('%d-%ds', (win_idx-1)*window_duration, win_idx*window_duration-1), ...
                    'samples', window_samples, ...
                    'duration', window_duration);
                
                segments{win_idx} = segment;
            end
            
            all_segments{user, file_idx} = segments;
            
            % Update statistics
            segmentation_stats.total_segments = segmentation_stats.total_segments + num_windows;
            segmentation_stats.user_segment_counts(user, file_idx) = num_windows;
            
            % Calculate time coverage
            covered_duration = num_windows * window_duration;
            coverage_percent = (covered_duration / data.duration) * 100;
            
            fprintf('│ %2d  │ %s  │ %6.1fs │ %8d │ %6d  │ %ds (%.1f%% coverage) │\n', ...
                    user, data.file_type, data.duration, total_samples, num_windows, ...
                    covered_duration, coverage_percent);
        end
    end
    
    fprintf('└─────┴─────┴─────────┴──────────┴─────────┴──────────────────────────┘\n\n');
    
    % Calculate final statistics
    segmentation_stats.segments_per_file = segmentation_stats.total_segments / (num_users * num_files);
    segmentation_stats.segments_per_user = segmentation_stats.total_segments / num_users;
    
    fprintf('┌─ SEGMENTATION SUMMARY ────────────────────────────────────────────────┐\n');
    fprintf('│ Total segments created: %d                                           │\n', segmentation_stats.total_segments);
    fprintf('│ Average segments per file: %.1f                                     │\n', segmentation_stats.segments_per_file);
    fprintf('│ Average segments per user: %.1f                                     │\n', segmentation_stats.segments_per_user);
    fprintf('│ Samples per segment: %d                                              │\n', window_samples);
    fprintf('│ Axes per segment: 3 (X, Y, Z)                                       │\n');
    fprintf('│ Data dimensions per segment: %d × 3                                 │\n', window_samples);
    fprintf('└────────────────────────────────────────────────────────────────────────┘\n\n');
    
    %% NORMALIZATION QUALITY CHECK
    fprintf('NORMALIZATION QUALITY ASSESSMENT:\n');
    
    % Sample a few segments to check normalization
    sample_segments = 10;
    norm_means = zeros(sample_segments, 3);
    norm_stds = zeros(sample_segments, 3);
    
    seg_count = 0;
    for user = 1:2  % Check first 2 users
        for file_idx = 1:2
            for seg_idx = 1:min(3, length(all_segments{user, file_idx}))
                seg_count = seg_count + 1;
                if seg_count <= sample_segments
                    seg_data = all_segments{user, file_idx}{seg_idx}.acc_norm;
                    norm_means(seg_count, :) = mean(seg_data);
                    norm_stds(seg_count, :) = std(seg_data);
                end
            end
        end
    end
    
    avg_means = mean(norm_means);
    avg_stds = mean(norm_stds);
    
    fprintf('┌─ NORMALIZATION VERIFICATION (Sample of %d segments) ───────────────────┐\n', sample_segments);
    fprintf('│                │    X-axis   │    Y-axis   │    Z-axis   │          │\n');
    fprintf('├────────────────┼─────────────┼─────────────┼─────────────┤          │\n');
    fprintf('│ Average Mean   │ %9.6f   │ %9.6f   │ %9.6f   │          │\n', avg_means);
    fprintf('│ Average Std    │ %9.6f   │ %9.6f   │ %9.6f   │          │\n', avg_stds);
    fprintf('│ Expected Mean  │    0.000000   │    0.000000   │    0.000000   │          │\n');
    fprintf('│ Expected Std   │    1.000000   │    1.000000   │    1.000000   │          │\n');
    fprintf('└────────────────┴─────────────┴─────────────┴─────────────┘          │\n\n');
    
    % Store normalization stats
    segmentation_stats.normalization_check = struct();
    segmentation_stats.normalization_check.sample_size = sample_segments;
    segmentation_stats.normalization_check.avg_means = avg_means;
    segmentation_stats.normalization_check.avg_stds = avg_stds;
    segmentation_stats.normalization_check.mean_error = mean(abs(avg_means));
    segmentation_stats.normalization_check.std_error = mean(abs(avg_stds - 1));
end

%% ========================================================================
%% STEP 3: OPTIONAL HIGH-PASS FILTERING WITH DETAILED ANALYSIS
%% ========================================================================

function [all_segments_filtered, filtering_stats] = applyHighPassFilter(all_segments, fs)
%APPLYHIGHPASSFILTER Apply Butterworth high-pass filter for enhanced feature quality

    cutoff_freq = 0.5;  % Hz
    filter_order = 2;   % 2nd order Butterworth
    
    fprintf('┌─ HIGH-PASS FILTER SPECIFICATIONS ─────────────────────────────────────┐\n');
    fprintf('│ Filter Type: %d-order Butterworth High-Pass                         │\n', filter_order);
    fprintf('│ Cutoff Frequency: %.1f Hz                                           │\n', cutoff_freq);
    fprintf('│ Sampling Frequency: %.2f Hz                                         │\n', fs);
    fprintf('│ Normalized Cutoff: %.4f                                            │\n', cutoff_freq / (fs/2));
    fprintf('│ Purpose: Remove gravity offset and low-frequency drift               │\n');
    fprintf('│ Method: Zero-phase filtering (filtfilt) to avoid phase distortion   │\n');
    fprintf('└────────────────────────────────────────────────────────────────────────┘\n\n');
    
    % Design filter
    nyquist_freq = fs / 2;
    normalized_cutoff = cutoff_freq / nyquist_freq;
    
    if normalized_cutoff >= 1
        error('Cutoff frequency too high for sampling rate');
    end
    
    [b, a] = butter(filter_order, normalized_cutoff, 'high');
    
    % Initialize filtering statistics
    filtering_stats = struct();
    filtering_stats.filter_type = sprintf('%d-order Butterworth High-Pass', filter_order);
    filtering_stats.cutoff_freq = cutoff_freq;
    filtering_stats.normalized_cutoff = normalized_cutoff;
    filtering_stats.filter_coefficients = struct('b', b, 'a', a);
    filtering_stats.segments_processed = 0;
    filtering_stats.filtering_errors = 0;
    
    [num_users, num_files] = size(all_segments);
    all_segments_filtered = all_segments;  % Initialize with original structure
    
    fprintf('APPLYING HIGH-PASS FILTER TO ALL SEGMENTS:\n');
    fprintf('┌─────┬─────┬─────────┬─────────────┬──────────────────────────────────┐\n');
    fprintf('│User │File │Segments │ Processed   │ Status                           │\n');
    fprintf('├─────┼─────┼─────────┼─────────────┼──────────────────────────────────┤\n');
    
    for user = 1:num_users
        for file_idx = 1:num_files
            segments = all_segments{user, file_idx};
            num_segments = length(segments);
            processed_count = 0;
            error_count = 0;
            
            for seg_idx = 1:num_segments
                try
                    % Get original acceleration data
                    acc_raw = segments{seg_idx}.acc_raw;
                    
                    % Apply filter to each axis separately
                    acc_filtered = zeros(size(acc_raw));
                    for axis = 1:3
                        acc_filtered(:, axis) = filtfilt(b, a, acc_raw(:, axis));
                    end
                    
                    % Store filtered data
                    segments{seg_idx}.acc_raw_original = acc_raw;  % Preserve original
                    segments{seg_idx}.acc_filtered = acc_filtered;
                    
                    % Re-normalize filtered data
                    segments{seg_idx}.acc_norm = normalize(acc_filtered);
                    segments{seg_idx}.acc_norm(isnan(segments{seg_idx}.acc_norm)) = 0;
                    
                    processed_count = processed_count + 1;
                    filtering_stats.segments_processed = filtering_stats.segments_processed + 1;
                    
                catch ME
                    error_count = error_count + 1;
                    filtering_stats.filtering_errors = filtering_stats.filtering_errors + 1;
                    
                    % Keep original data if filtering fails
                    segments{seg_idx}.acc_filtered = segments{seg_idx}.acc_raw;
                    
                    warning('Filter failed for User %d, File %d, Segment %d: %s', ...
                            user, file_idx, seg_idx, ME.message);
                end
            end
            
            all_segments_filtered{user, file_idx} = segments;
            
            if error_count == 0
                status = '✓ All segments filtered successfully';
            else
                status = sprintf('⚠ %d errors occurred', error_count);
            end
            
            file_type = segments{1}.file_type;
            fprintf('│ %2d  │ %s  │  %5d  │ %9d   │ %s │\n', ...
                    user, file_type, num_segments, processed_count, status);
        end
    end
    
    fprintf('└─────┴─────┴─────────┴─────────────┴──────────────────────────────────┘\n\n');
    
    %% FILTER EFFECTIVENESS ANALYSIS
    fprintf('FILTER EFFECTIVENESS ANALYSIS:\n');
    
    % Compare original vs filtered data for a sample segment
    sample_user = 1;
    sample_file = 1;
    sample_seg = 1;
    
    original_data = all_segments{sample_user, sample_file}{sample_seg}.acc_raw;
    filtered_data = all_segments_filtered{sample_user, sample_file}{sample_seg}.acc_filtered;
    
    % Calculate DC (0 Hz) component removal
    dc_original = mean(original_data);
    dc_filtered = mean(filtered_data);
    dc_reduction = abs(dc_original - dc_filtered);
    
    % Calculate RMS changes
    rms_original = sqrt(mean(original_data.^2));
    rms_filtered = sqrt(mean(filtered_data.^2));
    rms_change = rms_filtered ./ rms_original;
    
    filtering_stats.effectiveness = struct();
    filtering_stats.effectiveness.dc_original = dc_original;
    filtering_stats.effectiveness.dc_filtered = dc_filtered;
    filtering_stats.effectiveness.dc_reduction = dc_reduction;
    filtering_stats.effectiveness.rms_original = rms_original;
    filtering_stats.effectiveness.rms_filtered = rms_filtered;
    filtering_stats.effectiveness.rms_change = rms_change;
    
    fprintf('┌─ FILTER EFFECTIVENESS (Sample Segment Analysis) ──────────────────────┐\n');
    fprintf('│                      │    X-axis   │    Y-axis   │    Z-axis   │    │\n');
    fprintf('├──────────────────────┼─────────────┼─────────────┼─────────────┤    │\n');
    fprintf('│ DC Original (m/s²)   │ %9.4f   │ %9.4f   │ %9.4f   │    │\n', dc_original);
    fprintf('│ DC Filtered (m/s²)   │ %9.4f   │ %9.4f   │ %9.4f   │    │\n', dc_filtered);
    fprintf('│ DC Reduction (m/s²)  │ %9.4f   │ %9.4f   │ %9.4f   │    │\n', dc_reduction);
    fprintf('│ RMS Change Ratio     │ %9.4f   │ %9.4f   │ %9.4f   │    │\n', rms_change);
    fprintf('└──────────────────────┴─────────────┴─────────────┴─────────────┘    │\n\n');
    
    fprintf('┌─ FILTERING SUMMARY ───────────────────────────────────────────────────┐\n');
    fprintf('│ Total segments processed: %d                                         │\n', filtering_stats.segments_processed);
    fprintf('│ Filtering errors: %d                                                │\n', filtering_stats.filtering_errors);
    fprintf('│ Success rate: %.2f%%                                               │\n', ...
            (filtering_stats.segments_processed / (filtering_stats.segments_processed + filtering_stats.filtering_errors)) * 100);
    fprintf('│ Average DC reduction: %.4f m/s²                                    │\n', mean(dc_reduction));
    fprintf('└────────────────────────────────────────────────────────────────────────┘\n\n');
end

%% ========================================================================
%% STEP 4: FINAL VALIDATION AND QUALITY CONTROL
%% ========================================================================

function validation_stats = validatePreprocessedData(all_segments)
%VALIDATEPREPROCESSEDDATA Perform comprehensive validation of preprocessed data

    fprintf('┌─ DATA VALIDATION AND QUALITY CONTROL ─────────────────────────────────┐\n');
    fprintf('│ Performing comprehensive validation of preprocessed segments...       │\n');
    fprintf('└────────────────────────────────────────────────────────────────────────┘\n\n');
    
    [num_users, num_files] = size(all_segments);
    
    validation_stats = struct();
    validation_stats.total_segments = 0;
    validation_stats.valid_segments = 0;
    validation_stats.invalid_segments = 0;
    validation_stats.issues_found = {};
    validation_stats.segment_sizes = [];
    validation_stats.normalization_errors = 0;
    
    fprintf('VALIDATING SEGMENT STRUCTURE AND DATA QUALITY:\n');
    
    for user = 1:num_users
        for file_idx = 1:num_files
            segments = all_segments{user, file_idx};
            
            for seg_idx = 1:length(segments)
                segment = segments{seg_idx};
                validation_stats.total_segments = validation_stats.total_segments + 1;
                is_valid = true;
                
                % Check required fields
                required_fields = {'acc_norm', 'scores_norm', 'user_id', 'file_type', 'segment_idx'};
                for field_idx = 1:length(required_fields)
                    if ~isfield(segment, required_fields{field_idx})
                        validation_stats.issues_found{end+1} = sprintf(...
                            'Missing field %s in User %d, File %d, Segment %d', ...
                            required_fields{field_idx}, user, file_idx, seg_idx);
                        is_valid = false;
                    end
                end
                
                % Check data dimensions
                if isfield(segment, 'acc_norm')
                    [rows, cols] = size(segment.acc_norm);
                    validation_stats.segment_sizes(end+1) = rows;
                    
                    if cols ~= 3
                        validation_stats.issues_found{end+1} = sprintf(...
                            'Invalid acceleration columns (%d) in User %d, File %d, Segment %d', ...
                            cols, user, file_idx, seg_idx);
                        is_valid = false;
                    end
                    
                    % Check normalization quality
                    seg_mean = mean(segment.acc_norm(:));
                    seg_std = std(segment.acc_norm(:));
                    
                    if abs(seg_mean) > 0.1 || abs(seg_std - 1) > 0.1
                        validation_stats.normalization_errors = validation_stats.normalization_errors + 1;
                    end
                    
                    % Check for NaN or Inf values
                    if any(isnan(segment.acc_norm(:))) || any(isinf(segment.acc_norm(:)))
                        validation_stats.issues_found{end+1} = sprintf(...
                            'NaN/Inf values in User %d, File %d, Segment %d', ...
                            user, file_idx, seg_idx);
                        is_valid = false;
                    end
                end
                
                if is_valid
                    validation_stats.valid_segments = validation_stats.valid_segments + 1;
                else
                    validation_stats.invalid_segments = validation_stats.invalid_segments + 1;
                end
            end
        end
    end
    
    % Calculate statistics
    validation_stats.validation_success_rate = (validation_stats.valid_segments / validation_stats.total_segments) * 100;
    validation_stats.avg_segment_size = mean(validation_stats.segment_sizes);
    validation_stats.segment_size_std = std(validation_stats.segment_sizes);
    validation_stats.min_segment_size = min(validation_stats.segment_sizes);
    validation_stats.max_segment_size = max(validation_stats.segment_sizes);
    
    fprintf('┌─ VALIDATION RESULTS ──────────────────────────────────────────────────┐\n');
    fprintf('│ Total segments validated: %d                                         │\n', validation_stats.total_segments);
    fprintf('│ Valid segments: %d                                                   │\n', validation_stats.valid_segments);
    fprintf('│ Invalid segments: %d                                                 │\n', validation_stats.invalid_segments);
    fprintf('│ Validation success rate: %.2f%%                                     │\n', validation_stats.validation_success_rate);
    fprintf('│ Average segment size: %.1f samples                                  │\n', validation_stats.avg_segment_size);
    fprintf('│ Segment size range: [%d, %d] samples                               │\n', validation_stats.min_segment_size, validation_stats.max_segment_size);
    fprintf('│ Normalization errors: %d                                            │\n', validation_stats.normalization_errors);
    fprintf('│ Issues found: %d                                                     │\n', length(validation_stats.issues_found));
    fprintf('└────────────────────────────────────────────────────────────────────────┘\n\n');
    
    % Display issues if any
    if ~isempty(validation_stats.issues_found)
        fprintf('VALIDATION ISSUES DETECTED:\n');
        for i = 1:min(10, length(validation_stats.issues_found))  % Show max 10 issues
            fprintf('  %d. %s\n', i, validation_stats.issues_found{i});
        end
        if length(validation_stats.issues_found) > 10
            fprintf('  ... and %d more issues\n', length(validation_stats.issues_found) - 10);
        end
        fprintf('\n');
    end
end

%% ========================================================================
%% COMPREHENSIVE REPORT GENERATION
%% ========================================================================

function generatePreprocessingReport(preprocessing_stats)
%GENERATEPREPROCESSINGREPORT Generate detailed report for documentation

    fprintf('╔════════════════════════════════════════════════════════════════════════╗\n');
    fprintf('║                    PREPROCESSING PIPELINE REPORT                      ║\n');
    fprintf('╚════════════════════════════════════════════════════════════════════════╝\n\n');
    
    fprintf('REPORT GENERATED: %s\n', preprocessing_stats.timestamp);
    fprintf('MATLAB VERSION: %s\n\n', preprocessing_stats.matlab_version);
    
    %% METHODOLOGY SUMMARY (for report writing)
    fprintf('METHODOLOGY SUMMARY (For Report Documentation):\n');
    fprintf('═══════════════════════════════════════════════════════════════════════\n\n');
    
    fprintf('1. DATA COLLECTION:\n');
    fprintf('   - Dataset: 20 CSV files (%d users × 2 sessions each)\n', 10);
    fprintf('   - File format: 7 columns (time, 3×acceleration, 3×data_scores)\n');
    fprintf('   - Total data points: %d samples\n', preprocessing_stats.loading.total_samples);
    fprintf('   - Recording duration: %.2f hours total\n', preprocessing_stats.loading.total_duration_hours);
    fprintf('   - Sampling frequency: %.2f Hz (measured)\n\n', preprocessing_stats.sampling_frequency);
    
    fprintf('2. SEGMENTATION APPROACH:\n');
    fprintf('   - Window size: %d seconds (non-overlapping)\n', preprocessing_stats.segmentation.window_duration);
    fprintf('   - Samples per segment: %d\n', preprocessing_stats.segmentation.samples_per_segment);
    fprintf('   - Total segments: %d\n', preprocessing_stats.segmentation.total_segments);
    fprintf('   - Coverage: Strict temporal boundaries (0-4s, 5-9s, etc.)\n\n');
    
    fprintf('3. NORMALIZATION:\n');
    fprintf('   - Method: Z-score normalization per segment\n');
    fprintf('   - Applied to: Acceleration and data score components\n');
    fprintf('   - Quality check: Mean error = %.6f, Std error = %.6f\n\n', ...
            preprocessing_stats.segmentation.normalization_check.mean_error, ...
            preprocessing_stats.segmentation.normalization_check.std_error);
    
    if preprocessing_stats.filtering.applied
        fprintf('4. SIGNAL PROCESSING (BONUS):\n');
        fprintf('   - Filter type: %s\n', preprocessing_stats.filtering.filter_type);
        fprintf('   - Cutoff frequency: %.1f Hz\n', preprocessing_stats.filtering.cutoff_freq);
        fprintf('   - Success rate: %.2f%%\n', ...
                (preprocessing_stats.filtering.segments_processed / ...
                (preprocessing_stats.filtering.segments_processed + preprocessing_stats.filtering.filtering_errors)) * 100);
        fprintf('   - DC component reduction: %.4f m/s² average\n\n', ...
                mean(preprocessing_stats.filtering.effectiveness.dc_reduction));
    end
    
    %% PERFORMANCE METRICS
    fprintf('PERFORMANCE METRICS:\n');
    fprintf('═══════════════════════════════════════════════════════════════════════\n\n');
    
    fprintf('Processing Times:\n');
    fprintf('  - Data loading: %.2f seconds\n', preprocessing_stats.loading.time_seconds);
    fprintf('  - Segmentation: %.2f seconds\n', preprocessing_stats.segmentation.time_seconds);
    if preprocessing_stats.filtering.applied
        fprintf('  - Filtering: %.2f seconds\n', preprocessing_stats.filtering.time_seconds);
    end
    fprintf('  - Total processing: %.2f seconds\n', preprocessing_stats.total_processing_time);
    fprintf('  - Processing rate: %.0f samples/second\n\n', ...
            preprocessing_stats.loading.total_samples / preprocessing_stats.total_processing_time);
    
    fprintf('Data Quality Metrics:\n');
    fprintf('  - Validation success rate: %.2f%%\n', preprocessing_stats.validation.validation_success_rate);
    fprintf('  - Valid segments: %d/%d\n', preprocessing_stats.validation.valid_segments, preprocessing_stats.validation.total_segments);
    fprintf('  - Normalization errors: %d\n', preprocessing_stats.validation.normalization_errors);
    fprintf('  - Data integrity issues: %d\n\n', length(preprocessing_stats.validation.issues_found));
    
    %% DATASET CHARACTERISTICS (for results section)
    fprintf('DATASET CHARACTERISTICS (For Results Section):\n');
    fprintf('═══════════════════════════════════════════════════════════════════════\n\n');
    
    fprintf('Raw Data Statistics:\n');
    acc_stats = preprocessing_stats.loading.acceleration_stats;
    fprintf('  - X-axis acceleration: %.4f ± %.4f m/s² (range: %.4f to %.4f)\n', ...
            acc_stats.mean(1), acc_stats.std(1), acc_stats.min(1), acc_stats.max(1));
    fprintf('  - Y-axis acceleration: %.4f ± %.4f m/s² (range: %.4f to %.4f)\n', ...
            acc_stats.mean(2), acc_stats.std(2), acc_stats.min(2), acc_stats.max(2));
    fprintf('  - Z-axis acceleration: %.4f ± %.4f m/s² (range: %.4f to %.4f)\n\n', ...
            acc_stats.mean(3), acc_stats.std(3), acc_stats.min(3), acc_stats.max(3));
    
    score_stats = preprocessing_stats.loading.score_stats;
    fprintf('Data Quality Scores:\n');
    fprintf('  - X-score: %.2f ± %.2f (range: %.2f to %.2f)\n', ...
            score_stats.mean(1), score_stats.std(1), score_stats.min(1), score_stats.max(1));
    fprintf('  - Y-score: %.2f ± %.2f (range: %.2f to %.2f)\n', ...
            score_stats.mean(2), score_stats.std(2), score_stats.min(2), score_stats.max(2));
    fprintf('  - Z-score: %.2f ± %.2f (range: %.2f to %.2f)\n\n', ...
            score_stats.mean(3), score_stats.std(3), score_stats.min(3), score_stats.max(3));
    
    %% READY FOR NEXT STAGE
    fprintf('NEXT STEPS:\n');
    fprintf('═══════════════════════════════════════════════════════════════════════\n\n');
    
    fprintf('The preprocessed data is ready for feature extraction and classification:\n');
    fprintf('  ✓ %d segments available for feature extraction\n', preprocessing_stats.segmentation.total_segments);
    fprintf('  ✓ Each segment contains %d samples × 3 axes\n', preprocessing_stats.segmentation.samples_per_segment);
    fprintf('  ✓ Data is normalized and validated\n');
    fprintf('  ✓ Quality control passed with %.2f%% success rate\n', preprocessing_stats.validation.validation_success_rate);
    fprintf('\nWaiting for feature extraction function from Data & Optimization Lead...\n\n');
    
    fprintf('╔════════════════════════════════════════════════════════════════════════╗\n');
    fprintf('║                     END OF PREPROCESSING REPORT                       ║\n');
    fprintf('╚════════════════════════════════════════════════════════════════════════╝\n\n');
end
