clear all; close all; clc;
%% Load simulation data
load('simulated_data_set_1.mat'); % Example using data set 1
flow = @(t) ((0 < t) & (t <= 1.0)) * 600;
% Known true parameters for comparison
true_params = simulation_data.params;

%% Objective function to minimize: SSE
objective_function = @(params) sum((simulation_data.paw_noisy - ...
    simulate_pressure(simulation_data.time, flow, params)).^2);

%% Consitions for iterations
% Number of trials
N = 100;
tolerance = 0.2; % 1% tolerance for successful identification
successful_trials = 0;

% Store estimated parameters and times for analysis
all_estimated_params = zeros(N, length(true_params));
all_times = zeros(N, 1); % To store time for each trial

% Define optimization options with increased MaxFunEvals
options = optimset('MaxFunEvals', 1e6, 'MaxIter', 1e6, 'TolFun', 1e-4, 'TolX', 1e-4);
%% Using fminsearch to get estimated parameters
parpool; % Start parallel pool
for trial = 1:N
    % Generate random initial estimates within the bounds
    initial_params = rand_rangeDA(true_params, 1);
    
    % Measure the time for fminsearch
    tic;
    [estimated_params, fval] = fminsearch(objective_function, initial_params, options);
    elapsed_time = toc;
    
    % Store the estimated parameters and time
    all_estimated_params(trial, :) = estimated_params;
    all_times(trial) = elapsed_time;
    
    % Check if the estimated parameters are within 1% of the true values
    if all(abs((estimated_params - true_params) ./ true_params) <= tolerance)
        successful_trials = successful_trials + 1;
    end
    fprintf("Finishing trial %d in %.2f seconds\n", trial, elapsed_time);
end

%%
% Calculate Hit Rate
hit_rate = (successful_trials / N) * 100;
disp(['Hit Rate: ', num2str(hit_rate), '%']);

% Calculate mean and standard deviation of estimated parameters
param_means = mean(all_estimated_params, 1);
param_stds = std(all_estimated_params, 0, 1);

% Calculate mean time
mean_time = mean(all_times);
disp(['Mean Time: ', num2str(mean_time), ' seconds']);

% Display results
disp('Mean of estimated parameters:');
disp(param_means);

disp('Standard deviation of estimated parameters:');
disp(param_stds);

% Stop the parallel pool
delete(gcp);