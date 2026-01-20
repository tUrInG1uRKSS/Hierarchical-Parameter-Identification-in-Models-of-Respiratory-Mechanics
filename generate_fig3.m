clear, close all; clc
% Define the range or specific nDA values you want to load
nDA_values = 0:1:10; % Example range of nDA values
hit_rates = zeros(length(nDA_values), 1);
s_meanList = zeros(length(nDA_values), 1);
% Loop through each file and load the results
for nDA = nDA_values
    % Construct the filename
    filename = sprintf('datasets/optimization_results2_nDA_%d.mat', nDA);
    
    % Check if the file exists
    if isfile(filename)
        % Load the file
        loaded_data = load(filename, 'results');
        
        % Access the results structure
        results = loaded_data.results;

        hit_rates(nDA+1) = results.hit_rate;
   
        s_meanList(nDA+1) = results.s_mean;

        % Example: Display some key fields
        fprintf('Results for nDA = %d:\n', nDA);
        disp(results.hit_rate);         % Display hit rate
        disp(results.s_mean);        % Display mean time
        % Add further processing or visualization as needed
    else
        fprintf('File %s does not exist.\n', filename);
    end
end

% Data for n_DA and n_HA (x-axis ranges)
n_DA = 0:1:10;
% Hit rate (y-axis data)
hit_rate_direct = hit_rates;% Direct Approach

% Error bars
error_direct = s_meanList; % Error for Direct Approach

% Create the primary axes (bottom x-axis)
figure;
ax1 = axes;

% Plot Direct Approach
errorbar(ax1, n_DA, hit_rate_direct, error_direct, 'ks-', ...
    'MarkerFaceColor', 'w', 'LineWidth', 1.5, 'DisplayName', 'Direct Approach');

hold on;

% Format primary axes
xlabel(ax1, 'n_{DA} (Range for randomized initial values: X +/- n_{DA} * X)');
ylabel(ax1, 'Hit Rate (%), N = 100');
ylim([0 110]);
xticks(ax1, 0:1:10);
yticks(ax1, 0:10:100);
grid on;

% Add legend
legend(ax1, 'Location', 'northeast');

% Add title
title(ax1, 'Comparison of Direct and Hierarchical Approaches (-26 dB Noise)');
