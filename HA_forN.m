clear all; close all; clc;

%% Load simulation data
load('datasets/simulated_dataG_set_1.mat'); % Example using data set 1

% Experimental data
x = simulation_data.time(simulation_data.time<=1);  % Time points
u = simulation_data.flow(simulation_data.time<=1);  % Input signal
y = simulation_data.paw_noisy(simulation_data.time<=1);  % Output pressure signal

%% Linear Regression FOM
% Add a column of ones to x for the intercept term
X = [ones(length(x), 1), x];

% Perform linear regression (Least Squares solution)
coefficients = (X' * X) \ (X' * y);

% Extract coefficients
intercept = coefficients(1);
slope = coefficients(2);

C = u(2)/slope;
R = intercept/u(2);

% Display results
fprintf('R: %f\n', R);
fprintf('C: %f\n', C);

% Predicted values
y_pred = X * coefficients;

% Plotting
figure;
scatter(x, y, 'b', 'filled'); % Scatter plot of the data
hold on;
plot(x, y_pred, 'r-', 'LineWidth', 2); % Plot the regression line
grid on;
xlabel('x');
ylabel('y');
title('Linear Regression');
legend('Data points', 'Fitted line');
hold off;

%% Linear regression applying first log (zero-flow situation)
x2 = simulation_data.time(simulation_data.time>=1);  % Time points
u2 = simulation_data.flow(simulation_data.time>=1);  % Input signal
y2 = simulation_data.paw_noisy(simulation_data.time>=1);  % Output pressure signal

x2 = x2-1;
y2 = log(y2-min(y2)+0.01);

% x2 = x2(x2<2);
% y2 = y2(x2<2);
% Add a column of ones to x for the intercept term
X = [ones(length(x2), 1), x2];

% Perform linear regression (Least Squares solution)
coefficients2 = (X' * X) \ (X' * y2);

% Extract coefficients
intercept2 = coefficients2(1)
slope2 = coefficients2(2)

tau = -1/slope2;
fprintf('tau: %f\n', tau);

% Predicted values
y_pred = X * coefficients2;

% Plotting
figure;
scatter(x2, y2, 'b', 'filled'); % Scatter plot of the data
hold on;
plot(x2, y_pred, 'r-', 'LineWidth', 2); % Plot the regression line
grid on;
xlabel('x');
ylabel('y');
title('Linear Regression');
legend('Data points', 'Fitted line');
hold off;

%% VEM after calculating R C and tau
flow = @(t) ((0 < t) & (t <= 1.0)) * 600;
% Known true parameters for comparison
true_params = simulation_data.params;

% Objective function to minimize
objective_function = @(params) sum((simulation_data.paw_noisy - ...
    simulate_pressure(simulation_data.time, flow, params)).^2);

% Number of trials
N = 10;
tolerance = 0.2; % 20% tolerance for successful identification
successful_trials = 0;

% Store estimated parameters and times for analysis
all_estimated_params = zeros(N, length(true_params));
all_times = zeros(N, 1); % To store time for each trial
all_fvals = zeros(N, 1); % To store fval for each trial

% Define optimization options with increased MaxFunEvals
options = optimset('MaxFunEvals', 1e6, 'MaxIter', 1e6, 'TolFun', 1e-4, 'TolX', 1e-4,'OutputFcn', @timeout_stop);
nHA = 0.1;
paramsRCT = [R C tau];

parpool; % Start parallel pool
for trial = 1:N
    exitflag = -1;
    while exitflag == -1
        % Generate random initial estimates within the bounds
        initial_params = rand_rangeHA(paramsRCT,nHA);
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

% Calculate Hit Rate
hit_rate = (successful_trials / N) * 100;
disp(['Hit Rate: ', num2str(hit_rate), '%']);

% Stop the parallel pool
delete(gcp);