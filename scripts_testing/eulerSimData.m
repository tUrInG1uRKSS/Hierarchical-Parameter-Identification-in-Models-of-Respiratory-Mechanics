clear all; close all;

% Define the simulation parameters
t_span = [0 6]; % Time span for simulation (0 to 6 seconds)
dt = 0.05; % Time step for Euler's method
t = t_span(1):dt:t_span(2); % Time vector
initial_conditions = [0; 0]; % Initial conditions for the system [pC1(0); pC2(0)]

params = [0.0114 24.89 0.0081 90.44;
          0.0114 97.89 0.0081 90.44;
          0.0202 97.89 0.0162 120.44;
          0.0051 105.78 0.0041 180.87];

flow = @(t) ((0 < t) & (t <= 1.0)) * 600;

% Initialize a cell array to store the simulation data
simulated_data = struct();

% Iterate through each parameter set
for i = 1:size(params, 1)
    % Initialize state variables
    pC = zeros(length(t), 2); % Preallocate space for the state variables
    pC(1, :) = initial_conditions'; % Set initial conditions
    
    % Euler's method loop
    for k = 1:length(t)-1
        dpC_dt = modelVEM(t(k), pC(k, :)', flow, params(i, :));
        pC(k+1, :) = pC(k, :) + dpC_dt' * dt; % Update the state variables
    end
    
    % Compute paw and add noise
    paw = pC(:, 1) + pC(:, 2) + params(i, 1) * flow(t)';
    max_paw = max(abs(paw)); % Maximum pressure signal
    noise_dB = -26; % Noise amplitude in dB
    noise_amplitude = 10^(noise_dB / 20) * max_paw; % Convert dB to linear scale
    noise = noise_amplitude * (2 * rand(size(paw)) - 1); % Generate white noise
    paw_noisy = paw + noise; % Add noise to the signal
    
    % Save the data for this parameter set
    simulated_data(i).time = t';
    simulated_data(i).paw = paw;
    simulated_data(i).pressure_noisy = paw_noisy;
    simulated_data(i).flow = flow(t)';
    simulated_data(i).params = params(i, :);
    
    % Plot the results
    figure;
    yyaxis left;
    plot(t, paw, 'b-', 'LineWidth', 1.5); % Simulated pressure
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

% Save the simulated data to a .mat file
save('simulated_data.mat', 'simulated_data');
disp('Simulation data saved to simulated_data.mat');