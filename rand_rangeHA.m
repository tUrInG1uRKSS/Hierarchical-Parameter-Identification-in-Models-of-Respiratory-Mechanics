function initial_params = rand_rangeHA(paramsRCT,nHA)
bound_inf = 0.5-nHA;
bound_max = 0.5+nHA;
k_random = bound_inf + (bound_max-bound_inf)*rand;
R = paramsRCT(1);
C = paramsRCT(2);
tau = paramsRCT(3);
% GL stands for GuideLine
R1_GL = k_random * R;
R2_GL = R - R1_GL;
C2_GL = tau / R2_GL;
C1_GL = (1 / C - 1 / C2_GL)^(-1);
initial_params = [R1_GL C1_GL R2_GL C2_GL];


