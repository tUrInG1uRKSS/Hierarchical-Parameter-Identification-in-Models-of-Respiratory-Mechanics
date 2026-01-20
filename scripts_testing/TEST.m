clear all; close all; clc;

% Load simulation data
load('datasets/simulated_data_set_1.mat'); % Example using data set 1
% Experimental data
t = simulation_data.time(simulation_data.time<=1); % Time data (column vector)
u = simulation_data.flow(simulation_data.time<=1); % Input signal u(t) (column vector)
paw = simulation_data.paw_noisy(simulation_data.time<=1); % Measured paw(t) data (column vector)

% Ensure t, u, paw are column vectors
t = t(:); u = u(:); paw = paw(:);

% Calculate time step (assuming uniform sampling)
dt = mean(diff(t)); 

% Compute the integral of u(t) using cumulative trapezoidal integration
int_u = cumtrapz(t, u); % pC(t) = (1/C) * integral(u(t)) -> proportional to int_u

% Formulate the linear regression model:
% paw(t) = (1/C) * int_u + R * u(t)
% Rearrange to Y = X * Theta, where:
% Y = paw(t)
% X = [int_u, u]
% Theta = [1/C; R]

X = [int_u, u]; % Design matrix
Theta = X \ paw; % Solve linear regression (least squares)

% Extract R and C
R = Theta(2);      % R is the second parameter
C = 1 / Theta(1);  % C is the inverse of the first parameter

% Display results
fprintf('Estimated Parameters:\n');
fprintf('R = %.4f\n', R);
fprintf('C = %.4f\n', C);

% Plot results for verification
paw_est = X * Theta; % Estimated paw
figure;
plot(t, paw, 'b', 'DisplayName', 'Measured paw(t)');
hold on;
plot(t, paw_est, 'r--', 'DisplayName', 'Estimated paw(t)');
xlabel('Time (s)');
ylabel('paw(t)');
legend;
title('Measured vs Estimated paw(t)');
grid on;

% Experimental data
time = simulation_data.time(simulation_data.time>1); % Time data (column vector)
u = simulation_data.flow(simulation_data.time>1); % Input signal u(t) (column vector)
output = simulation_data.paw_noisy(simulation_data.time>1); % Measured paw(t) data (column vector)

time = time - 1;
% Estimate steady-state value (y_inf) and subtract it from the data
y_inf = min(output); % Assume last value is steady-state
transient = output - y_inf+0.1;

% Ensure all values are positive for logarithm
if any(transient <= 0)
    error('Data must be positive after subtracting steady-state value.');
end

% Log transform the data
log_transient = log(transient);

% Perform linear regression
p = polyfit(time, log_transient, 1); % Linear fit: y = p(1)*x + p(2)
slope = p(1);

% Calculate time constant
tau = -1 / slope;
fprintf('Estimated time constant (tau): %.2f seconds\n', tau);

% Plot the results
figure;
scatter(time, log_transient, 'b', 'DisplayName', 'Log-transformed data');
hold on;
plot(time, polyval(p, time), 'r', 'DisplayName', sprintf('Linear fit (tau = %.2f s)', tau));
xlabel('Time (s)');
ylabel('ln(y - y_\infty)');
legend show;
title('Linear Regression for Time Constant');
grid on;

k = 0.5;
R1 = k * R
R2 = R - R1
C2 = tau / R2
C1 = (1 / C - 1 / C2)^(-1)