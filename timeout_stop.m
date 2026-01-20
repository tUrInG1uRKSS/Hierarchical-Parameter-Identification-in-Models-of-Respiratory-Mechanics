% Define the custom stopping function
function stop = timeout_stop(~, optimValues, state)
    timeout_value = 10;  % 10 seconds
    persistent start_time
    if isempty(start_time) || strcmp(state, 'init')
        start_time = tic;  % Reset start time at the beginning of optimization
    end

    elapsed_timeS = toc(start_time);  % Get elapsed time

    % Check if the elapsed time exceeds the timeout
    if elapsed_timeS > timeout_value
        stop = true;  % Stop optimization if time is up
        disp('Timeout reached for this iteration');
    else
        stop = false;  % Continue optimization
    end
end