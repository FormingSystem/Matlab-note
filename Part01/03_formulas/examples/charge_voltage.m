V = 3.3;
R = 1e3;
C = 10e-6;
t = 10e-3;
tau = R*C
z = -t/tau
left = exp(z)
v = V*(1-left)
