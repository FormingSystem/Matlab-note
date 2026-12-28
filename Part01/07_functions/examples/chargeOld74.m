V = 3.3;
R = 1e3;
C = 10e-6;
tau = R*C;
u = @(t) V.*(1-exp(-t./tau));
t0 = 10e-3;
