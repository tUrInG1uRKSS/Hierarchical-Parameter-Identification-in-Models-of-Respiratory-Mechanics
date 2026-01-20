function initial_params = rand_range(true_params,nDA)
initial_params = zeros(size(true_params));
for i = 1:size(true_params,2)
    bound_inf = (1-nDA)*true_params(i);
    bound_max = (1+nDA)*true_params(i);
    initial_params(i) = bound_inf + (bound_max-bound_inf)*rand;
end
