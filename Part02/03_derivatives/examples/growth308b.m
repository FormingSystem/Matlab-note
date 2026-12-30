%% 【01】 Z14　从非零横坐标确定曲线
x = [0 2 5]; h = 1e-4;
f = @(u) 12*exp(-0.4*(u-2));
v = f(x);
d = (f(x+h)-f(x-h))/(2*h);
fprintf('x         y      dy/dx\n')
fprintf('%1d %9.5f %10.5f\n',[x;v;d])
fprintf('ratio = %.6f\n',d(2)/v(2))

%% 【02】 Z15　关机后的温度与到时
room = 24;
k = log((60-room)/(84-room))/16;
T = @(t) room+(84-room)*exp(k*t);
hit = log((42-room)/(84-room))/k;
fprintf('k = %.7f /min\n',k)
fprintf('T(16) = %.3f C\n',T(16))
fprintf('T(40) = %.3f C\n',T(40))
fprintf('hit = %.3f min\n',hit)
fprintf('check = %.3f C\n',T(hit))
mins = ceil(hit)+[-1 0];
v = T(mins);
fprintf('%d,%d min = %.3f %.3f C\n',mins,v)

%% 【03】 Z16　把关机时刻换回钟面
k = log((35-23)/(47-23))/20;
t0 = log((71-23)/(47-23))/k;
clockMin = 13*60+40+round(t0);
hh = floor(clockMin/60);
mm = mod(clockMin,60);
t = [t0 0 20];
T = 23+24*exp(k*t);
fprintf('offset = %.2f min\n',t0)
fprintf('off = %02d:%02d\n',hh,mm)
fprintf(' min      C\n')
fprintf('%4.0f %6.1f\n',[t;T])

%% 【04】 Z17　低于室温的读数
d = [6 14]-26;
k = log(d(2)/d(1))/12;
hit = log((20-26)/d(1))/k;
t = [0 12 24 hit];
T = 26+d(1)*exp(k*t);
fprintf('k = %.6f /min\n',k)
fprintf('    min     C    C/min\n')
fprintf('%7.3f %5.1f %8.4f\n',[t;T;k*(T-26)])

%% 【05】 Z18　用负斜率确定系数
k = -1.2/(58-22);
t = log((58-22)/(82-22))/k;
T = @(u) 22+60*exp(k*u);
h = 1e-3;
s = (T(t+h)-T(t-h))/(2*h);
fprintf('k = %.6f /min\n',k)
fprintf('t = %.4f min\n',t)
fprintf('T = %.3f C\n',T(t))
fprintf('slope = %.6f C/min\n',s)

%% 【06】 Z19　压强随高度的变化
h = [0 1.6 4.8 6.35];
k = log(82/100)/1.6;
P = 100*exp(k*h);
Q = 100*exp((k/1000)*(1000*h));
fprintf('   km     kPa   check\n')
fprintf('%5.2f %7.3f %7.3f\n',[h;P;Q])

%% 【07】 Z20　从每年一次到每小时一次
n = [1 4 12 52 365 365*24];
r = 0.048;
A = 3000*(1+r./n).^(2*n);
limit = 3000*exp(2*r);
fprintf(' %4d   %10.5f\n',[n;A])
fprintf('  inf   %10.5f\n',limit)

%% 【08】 Z21　不同结息周期下的终值
n = [1 2 12 52 365];
r = 0.024;
A = 6400*exp(4*n.*log1p(r./n));
limit = 6400*exp(4*r);
fprintf('    n     amount\n')
fprintf('%5d %10.4f\n',[n;A])
fprintf('  inf %10.4f\n',limit)

%% 【09】 Z22　翻倍时间与有效年利率
r = 0.036;
t = log(2)/r;
eff = expm1(r);
fprintf('t = %.5f years\n',t)
fprintf('factor = %.5f\n',exp(r*t))
fprintf('annual = %.5f%%\n',100*eff)
fprintf('annual log = %.5f\n',log1p(eff))
fprintf('if annual = %.5f years\n',log(2)/log1p(r))
