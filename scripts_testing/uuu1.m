% Time settings
dt = 0.01;          % Time step
t = 0:dt:7;

% Air Flow
V = zeros(size(t));           % Initialize flow
V(t <= 0.1) = 620 * (t(t <= 0.1) / 0.1);  % Linear increase for the first 0.2 seconds
V((t > 0.1) & (t <= 1.2)) = 620;    % Constant flow from 0.5 to 1 second
V(t > 1.2) = 0;                 % Drop to 0 after 1 second

% VEM parameters (Direct Approach, Table III)
R1 = 0.0137;
R2 = 0.0946;
C1 = 36.51;
C2 = 114.78;

% Initialize state variables
pC1 = 0;
pC2 = 0;

% Preallocate arrays for pressures
pC1_array = zeros(size(t));
pC2_array = zeros(size(t));
p_aw = zeros(size(t));

% VEM equation with Euler method
for i = 1:length(t)

    % derivatives of pC1 and pC2
    dpC1_dt = (1 / C1) * V(i);
    dpC2_dt = (-pC2 / (R2 * C2)) + (1 / C2) * V(i);
    
    % Update pressures
    pC1 = pC1 + dpC1_dt * dt;
    pC2 = pC2 + dpC2_dt * dt;
    
    % Store pressures in arrays
    pC1_array(i) = pC1;
    pC2_array(i) = pC2;
    
    % Compute total airway pressure
    p_aw(i) = pC1 + pC2 + R1 * V(i);
end


% Plot
figure;

% right y-axis (Flow)
yyaxis right;
plot(t, V, 'r--', 'LineWidth', 1.5); % red dashed line
ylabel('Flow (mL/s)');
ylim([0, 700]);
xlabel('Time (s)');

% left y-axis (Simulated Airway Pressure)
yyaxis left;
plot(t, p_aw, 'b', 'LineWidth', 1.5); % blue line
ylabel('Pressure (cmH2O)');
ylim([0, max(p_aw)*1.1]);

% Title, Grid, Legend
title('Figure 5, Simulated Airway Pressure and Flow Profile');
grid on;
legend({'meas. flow({V})', 'sim. pressure by VEM (p_{aw})'}, 'Location', 'best');