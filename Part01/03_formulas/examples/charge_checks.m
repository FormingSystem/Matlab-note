% 3.7.6　门限与元件。数据来自理想充电模型，仅需基础 MATLAB。
format short
format compact

disp('【求连续电压达到门限的时刻】')
V = 3.3;
tau = 10e-3;
limit = 2;
fraction = 1-limit/V
tStar = -tau*log(fraction);
tStar_ms = tStar*1e3
voltage = @(s) V.*(1-exp(-s./tau));
check = voltage(tStar)
assert(abs(check-limit)<1e-10 && tStar_ms>9 && tStar_ms<10)

disp('【核对门限两侧的相邻采样】')
ticks_ms = [9 10];
samples = voltage(ticks_ms*1e-3)
pass = samples >= limit
assert(isequal(pass,[false true]))

disp('【换电容后复验采样时刻】')
tau = 20e-3;
voltage = @(s) V.*(1-exp(-s./tau));
tStar_ms = -tau*log(1-limit/V)*1e3
ticks_ms = [18 19];
samples = voltage(ticks_ms*1e-3)
pass = samples >= limit
assert(isequal(pass,[false true]))

disp('【两种元件组合的电压】')
V = 3.3;
model = @(s,T) V.*(1-exp(-s./T));
times = [10 20]*1e-3;
tauA = 1e3*20e-6;
tauB = 2e3*10e-6;
[tauA tauB]
a = model(times,tauA)
b = model(times,tauB)
assert(isequal(a,b) && tauA==0.02)

disp('【增加电阻信息再求电容量】')
R_known = 2e3;
C_F = tauB/R_known
C_uF = C_F*1e6
assert(abs(C_uF-10)<1e-10)

disp('【复验　把采样间隔改成 2 ms】')
ticks_ms = [18 20];
samples = voltage(ticks_ms*1e-3)
pass = samples >= limit
assert(isequal(pass,[false true]))
disp('CHARGE_CHECKS_OK')
