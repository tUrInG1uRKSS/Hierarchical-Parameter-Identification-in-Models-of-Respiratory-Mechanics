clear; close all; clc;

%% Load simulation data
load('datasets/simulated_data_set_1.mat'); % Example using data set 1
flow = @(t) ((0 < t) & (t <= 1.0)) * 600;
% Known true parameters for comparison
true_params = simulation_data.params;

%% Objective function to minimize
objective_function = @(params) sum((simulation_data.paw_noisy - ...
    simulate_pressure(simulation_data.time, flow, params)).^2);

%% Conditions for simulation
N = 100; % Number of trials
tolerance = 0.2; % 20% tolerance for successful identification
successful_trials = 0;
nDA = 1; % to change the range of initial parameters

% Store estimated parameters and times for analysis
all_estimated_params = zeros(N, length(true_params));
all_times = zeros(N, 1); % To store time for each trial
all_fvals = zeros(N, 1); % To store fval for each trial

% Define optimization options with increased MaxFunEvals
options = optimset('MaxFunEvals', 1e6, 'MaxIter', 1e6, 'TolFun', 1e-4, 'TolX', 1e-4,'OutputFcn', @timeout_stop);

%% Algorithm Nelder-Mead Simplex-Search method
parpool; % Start parallel pool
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
    
    fprintf("Finishing trial %d in %.2f seconds\n", trial, elapsed_time);
end

%% Getting important data of the iterations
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
disp(['Hit Rate for nDA = ', num2str(nDA), ': ', num2str(hit_rate), '%']);

% Calculate mean and standard deviation of estimated parameters
param_means = mean(good_params, 1);
param_stds = std(good_params, 0, 1);

s_mean = sum(param_stds./param_means)/4;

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
% Display results
fprintf('Hit Rate: %.2f%%\n', hit_rate); % Display hit rate as a percentage
fprintf('S Mean: %.4f\n', s_mean);             % Display s_mean
fprintf('Global Minimum (GM): %.4f\n', GM);   % Display GM
fprintf('Params for GM: %s\n', mat2str(params_for_GM)); % Display params_for_GM as a string

folder_name = 'datasets';
filename = sprintf('optimization_results_nDA_%d.mat', nDA);
full_path = fullfile(folder_name, filename);
save(full_path, 'results');

% Stop the parallel pool
delete(gcp);

%% Graph with GM Parameters
t_span = [0 6];
initial_conditions = [0 0];
flow = @(t) ((0 < t) & (t <= 1.0)) * 600;
options = odeset('MaxStep', 0.025); % Maximum step size of 0.025 seconds
[t, pC] = ode45(@(t, pC) modelVEM(t, pC, flow, params_for_GM), t_span, initial_conditions, options);

% Compute paw and add noise
paw = pC(:, 1) + pC(:, 2) + params_for_GM(1) * flow(t);
% Plot the results
figure;
yyaxis left;
plot(simulation_data.time, simulation_data.paw_noisy, 'b-', 'LineWidth', 1.5); % Noisy simulated pressure
hold on;
plot(t,paw,'k--','LineWidth',1.5);
ylabel('Pressure (cmH_2O)'); % Label for left axis
ylim([0, 40]);

yyaxis right;
plot(t, flow(t), 'r--', 'LineWidth', 2); % Applied flow
ylabel('Flow (mL/s)'); % Label for right axis
ylim([0, 700]);

% Title and common X-axis label
xlabel('Time (s)');
title('Simulation of the System with GM Parameters');
grid on;

% Add a legend
legend('Noisy Pressure', 'Pressure with GM Parameters','def. flow', 'Location', 'Best');