function dpCdt = modelVEM(t,pC,flow,params)
R1 = params(1);
C1 = params(2);
R2 = params(3);
C2 = params(4);

dV = flow(t);

dpCdt = [(1/C1)*dV;
    -1/(R2*C2)*pC(2)+(1/C2)*dV];
