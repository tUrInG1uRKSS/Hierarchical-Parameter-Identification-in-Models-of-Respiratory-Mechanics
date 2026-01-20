clear; close all; clc
%% Simulation parameters
t_span = [0 6]; % Time span for simulation (0 to 6 seconds)
initial_conditions = [0; 0]; % Initial conditions for the system [pC1(0); pC2(0)]

params = [0.0114 24.89 0.0081 90.44;
          0.0114 97.89 0.0081 90.44;
          0.0202 97.89 0.0162 120.44;
          0.0051 105.78 0.0041 180.87];

%% Input: flow
flow = @(t) ((0 < t) & (t <= 1.0)) * 600;

%% Iterate through each parameter set
for i = 1:size(params, 1)
    % Solve the system using ode45
    options = odeset('MaxStep', 0.025); % Maximum step size of 0.025 seconds
    [t, pC] = ode45(@(t, pC) modelVEM(t, pC, flow, params(i, :)), ...
        t_span, initial_conditions, options);
    
    % Compute paw and add noise
    paw = pC(:, 1) + pC(:, 2) + params(i, 1) * flow(t);
    max_paw = max(paw); % Maximum pressure signal
    noise_dB = -26; % Noise amplitude in dB
    noise_amplitude = 10^(noise_dB/20)*max_paw; % Convert dB to linear scale
    % Generate noise to be loyal to the graph
    % noise = noise_amplitude*(2*rand(size(paw))-1);
    % Generate white noise
    white_noise = randn(size(paw,1),1); % Standard normal white noise (mean=0, std=1)
    white_noise = white_noise / max(abs(white_noise)); % Normalize to [-1,1]
    noise = noise_amplitude*white_noise; % Generate white noise
    paw_noisy = paw + noise; % Add noise to the signal
    
    % Prepare the data to save
    simulation_data.time = t;
    simulation_data.paw = paw;
    simulation_data.paw_noisy = paw_noisy;
    simulation_data.flow = flow(t);
    simulation_data.params = params(i, :);
    
    % Save the data for this parameter set to a separate file
    folder_name = 'datasets';
    filename = sprintf('simulated_dataG_set_%d.mat', i);
    full_path = fullfile(folder_name, filename);
    save(full_path, 'simulation_data');
    disp(['Simulation data saved to ', full_path]);

    % Plot the results
    figure;
    yyaxis left;
    plot(t, paw_noisy, 'b-', 'LineWidth', 1.5); % Noisy simulated pressure
    ylabel('Pressure (cmH_2O)'); % Label for left axis
    ylim([0, 40]);

    yyaxis right;
    plot(t, flow(t), 'r--', 'LineWidth', 2); % Applied flow
    ylabel('Flow (mL/s)'); % Label for right axis
    ylim([0, 700]);

    % Title and common X-axis label
    xlabel('Time (s)');
    title(['Simulation of the System with Parameter Set ', num2str(i)]);
    grid on;

    % Add a legend
    legend('Simulated Pressure', 'Applied Flow', 'Location', 'Best');
end