clear; close all; clc;

% Load simulation data
load('datasets/simulated_data_set_4.mat'); % Example using data set 1
flow = @(t) ((0 < t) & (t <= 1.0)) * 600;
% Known true parameters for comparison
true_params = simulation_data.params;

% Objective function to minimize
objective_function = @(params) sum((simulation_data.paw_noisy - ...
    simulate_pressure(simulation_data.time, flow, params)).^2);

% Number of trials
N = 100;
tolerance = 0.2; % 20% tolerance for successful identification

% Define optimization options with increased MaxFunEvals
options = optimset('MaxFunEvals', 1e6, 'MaxIter', 1e6, 'TolFun', 1e-4, 'TolX', 1e-4, 'OutputFcn', @timeout_stop);

parpool; % Start parallel pool

% Initialize variables for hit rate analysis
nDA_values = 0:10;
hit_rates = zeros(length(nDA_values), 1);
s_meanList = zeros(length(nDA_values), 1);

% Loop through different values of nDA
for idx = 1:length(nDA_values)
    nDA = nDA_values(idx);
    fprintf('Starting optimization for nDA = %d\n', nDA);

    successful_trials = 0;
    
    % Store estimated parameters and times for analysis
    all_estimated_params = zeros(N, length(true_params));
    all_times = zeros(N, 1); % To store time for each trial
    all_fvals = zeros(N, 1); % To store fval for each trial

    % Loop through the initial conditions
    for trial = 1:N
        exitflag = -1;
        while exitflag == -1
            % Generate random initial estimates within the bounds
            initial_params = rand_rangeDA(true_params, nDA);
            disp(['Starting optimization with initial condition: ', num2str(initial_params)]);
            tic;
            [estimated_params, fval, exitflag] = fminsearch(objective_function, initial_params, options);
            elapsed_time = toc;
        end

        % Store the estimated parameters and time
        all_estimated_params(trial, :) = estimated_params;
        all_fvals(trial) = fval;
        all_times(trial) = elapsed_time;

        fprintf("Finishing trial %d for nDA = %d in %.2f seconds\n", trial, nDA, elapsed_time);
    end

    good_params = [];
    % Check if the estimated parameters are within 20% of the true values
    for j = 1:size(all_estimated_params,1)
        if all(abs(all_estimated_params(j,:) - true_params) ./ true_params < tolerance)
            successful_trials = successful_trials + 1;
            good_params = [good_params;all_estimated_params(j,:)];
        end
    end

    % GM: Global Minimum
    [GM, pos] = min(all_fvals);
    params_for_GM = all_estimated_params(pos,:);

    % Calculate Hit Rate
    hit_rate = (successful_trials / N) * 100;
    hit_rates(idx) = hit_rate;
    disp(['Hit Rate for nDA = ', num2str(nDA), ': ', num2str(hit_rate), '%']);

    % Calculate mean and standard deviation of estimated parameters
    param_means = mean(good_params, 1);
    param_stds = std(good_params, 0, 1);

    s_mean = sum(param_stds./param_means)/4;
    s_meanList(idx) = s_mean;

    % Calculate mean time
    mean_time = mean(all_times);
    disp(['Mean Time for nDA = ', num2str(nDA), ': ', num2str(mean_time), ' seconds']);

    % Save results to a .mat file
    results = struct();
    results.estimated_params = all_estimated_params;
    results.fvals = all_fvals;
    results.times = all_times;
    results.hit_rate = hit_rate;
    results.mean_time = mean_time;
    results.param_means = param_means;
    results.param_stds = param_stds;
    results.s_mean = s_mean;
    results.GM = GM;
    results.params_for_GM = params_for_GM;

    folder_name = 'datasets';
    filename = sprintf('optimization_results4_nDA_%d.mat', nDA);
    full_path = fullfile(folder_name, filename);
    save(full_path, 'results');
end

% Plot hit rate vs. nDA
figure;
ax1 = axes;
% Plot Direct Approach
errorbar(ax1, nDA_values, hit_rates, s_meanList, 'ks-', ...
    'MarkerFaceColor', 'w', 'LineWidth', 1.5, 'DisplayName', 'Direct Approach');
hold on;

% Format primary axes
xlabel(ax1, 'n_{DA} (Range for randomized initial values: X +/- n_{DA} * X)');
ylabel(ax1, 'Hit Rate (%), N = 100');
ylim([0 110]);
xticks(ax1, 0:1:10);
yticks(ax1, 0:10:100);
grid on;

% Add legend
legend(ax1, 'Location', 'northeast');
% Add title
title(ax1, 'Direct Approach applied in dataset_4 (-26 dB Noise)');

saveas(gcf, 'hit_rate_vs_nDA_dataset4.png');

% Stop the parallel pool
delete(gcp);