function paw = simulate_pressure(t, flow, params)
    [~, pC] = ode45(@(t, pC) modelVEM(t, pC, flow, params), t, [0; 0]);
    paw = pC(:, 1) + pC(:, 2) + params(1) * flow(t);
end