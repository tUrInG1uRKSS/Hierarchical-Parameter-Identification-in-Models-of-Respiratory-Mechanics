% MATLAB code to simulate the viscoelastic model (VEM) and reproduce Figure 2 with updated parameters
clear all, close all
% Parameters of the VEM (updated values)
R1 = 0.0114; % cmH2O/L/s
C1 = 24.89; % L/cmH2O
R2 = 0.0081; % cmH2O/L/s
C2 = 90.44; % L/cmH2O

% Flow profile function
flow_profile = @(t) (t <= 1.0) * (600); % 600 mL/s for 1 second, then 0

% ODE system for VEM
function dpdt = vem_odes(t, p, R1, C1, R2, C2)
    pC1 = p(1);
    pC2 = p(2);
    V_dot = (t <= 1.0) * (600); % Flow profile in L/s
    dpC1 = V_dot / C1;
    dpC2 = (V_dot - pC2 / R2) / C2;
    dpdt = [dpC1; dpC2];
end

% Airway pressure calculation function
function paw = airway_pressure(pC1, pC2, V_dot, R1)
    paw = pC1 + pC2 + R1 * V_dot;
end

% Time span and initial conditions
tspan = [0, 6]; % 6 seconds
p0 = [0, 0]; % Initial values for pC1 and pC2

% Solve ODE system using ode45 with smaller step size
options = odeset('MaxStep', 0.001); % Maximum step size of 0.001 seconds
[t, p] = ode45(@(t, p) vem_odes(t, p, R1, C1, R2, C2), tspan, p0, options);

% Extract pC1 and pC2 values
pC1 = p(:, 1);
pC2 = p(:, 2);

% Calculate flow profile and airway pressure
V_dot = arrayfun(flow_profile, t);
paw = arrayfun(@(pC1, pC2, V_dot) airway_pressure(pC1, pC2, V_dot, R1), pC1, pC2, V_dot);

% Add white noise to simulate measurement noise
noise_amplitude = 0.2;
noise = noise_amplitude * randn(size(paw));
paw_noisy = paw + noise;

% Scale to achieve desired amplitude (adjust scaling factor if needed)
% scaling_factor = 35 / max(paw); % Scale to match the desired peak amplitude of ~35
% paw = paw * scaling_factor;
% paw_noisy = paw_noisy * scaling_factor;

% Plot the results
figure;
plot(t, paw, 'LineWidth', 2, 'DisplayName', 'Simulated Pressure (paw)');
hold on;
plot(t, paw_noisy, '--', 'LineWidth', 1.5, 'DisplayName', 'Simulated Pressure with Noise');
xline(1, 'r--', 'DisplayName', 'Flow Transition (end of 600 mL/s)');

grid on;
xlabel('Time (s)');
ylabel('Airway Pressure (cmH2O)');
title('Reproduction of Figure 2: Pressure Response in VEM with Updated Parameters');
legend;
hold off;