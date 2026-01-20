% Time settings
dt = 0.01;          % Time step
t = 0:dt:7;

% Air Flow
V = zeros(size(t));                % Initialize flow
V(t <= 0.1) = 500 * (t(t <= 0.1) / 0.1);  % Linear increase for the first 0.1 seconds
V((t > 0.1) & (t <= 0.2)) = 500 + (120 * (t((t > 0.1) & (t <= 0.2)) - 0.1) / 0.1);  % Linear increase from 0.1 to 0.2 seconds
V((t > 0.2) & (t <= 1.2)) = 620;         % Constant flow from 0.2 to 1.2 seconds
V(t > 1.2) = 0;                           % Drop to 0 after 1.2 seconds


% VEM parameters (Direct Approach, Table III)
R1 = 0.0137;
R2 = 0.0946;
C1 = 36.51;
C2 = 114.78;
% VEM parameters (H Approach, Table III)
% R1 = 0.0135;
% R2 = 0.0165;
% C1 = 30.83;
% C2 = 148.15;

params = [R1 C1 R2 C2];

% Define the system of ODEs
function dydt = vem_ode(t, y, V_fun, params)
    % Unpack variables
    pC1 = y(1);
    pC2 = y(2);
    R1 = params(1);
    C1 = params(2);
    R2 = params(3);
    C2 = params(4);
    
    % Compute current flow from V_fun
    V = V_fun(t);
    
    % ODEs
    dpC1_dt = (1 / C1) * V;
    dpC2_dt = (-pC2 / (R2 * C2)) + (1 / C2) * V;
    
    % Return derivatives
    dydt = [dpC1_dt; dpC2_dt];
end

% Interpolate V for continuous flow function
V_fun = @(tq) interp1(t, V, tq, 'previous', 0);

% Initial conditions
y0 = [0; 0]; % Initial pressures pC1 and pC2

% Solve ODE
[t_ode, y] = ode45(@(t, y) vem_ode(t, y, V_fun,params), t, y0);

% Extract pressures
pC1_array = y(:, 1);
pC2_array = y(:, 2);

% Compute total airway pressure
p_aw = pC1_array + pC2_array + R1 * V_fun(t_ode);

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
plot(t_ode, p_aw, 'b', 'LineWidth', 1.5); % blue line
ylabel('Pressure (cmH2O)');
ylim([0, max(p_aw) * 1.1]);

% Title, Grid, Legend
title('Figure 5, Simulated Airway Pressure and Flow Profile (ode45)');
grid on;
legend({'meas. flow({V})', 'sim. pressure by VEM (p_{aw})'}, 'Location', 'best');
