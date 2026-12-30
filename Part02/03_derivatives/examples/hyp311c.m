%% 【01】 H56　拱顶两侧的等高点
u = (15-9)/4;
x = 4*acosh(u)*[-1 1];
y = 15-4*cosh(x/4);
s = -sinh(x/4);
fprintf('   x_m      y_m     slope\n')
fprintf('%8.4f %7.3f %9.5f\n',[x;y;s])

%% 【02】 H57　波速近似的偏差
g = 9.8; L = 10;
d = [1 3 5];
v0 = sqrt(g*L/(2*pi));
v = v0*sqrt(tanh(2*pi*d/L));
pct = 100*(v0-v)/v0;
fprintf('v0 = %.5f m/s\n',v0)
fprintf(' d_m     m/s   pct  pass\n')
fprintf('%4d %7.4f %5.2f %4d\n', ...
    [d;v;pct;pct<=1])

%% 【03】 H59　斜率和竖杆夹角
x = [-6 6];
s = sinh(x/10);
angle = 90-atand(abs(s));
fprintf(' x_m     slope    deg\n')
fprintf('%4d %9.5f %7.3f\n',[x;s;angle])

%% 【04】 H61　固定支点后改变张力
rho = 0.5; g = 9.8;
T = [49 98];
a = T/(rho*g);
sag = a.*(cosh(6./a)-1);
top = 4+sag(1);
low = top-sag;
fprintf('top = %.4f m\n',top)
fprintf(' T_N   a_m   sag_m   low_m\n')
fprintf('%4d %5.1f %7.4f %7.4f\n', ...
    [T;a;sag;low])

%% 【05】 H62　相同时间和相同比例
m = 2; g = 9.8;
k = [0.2 0.8];
w = sqrt(g*k/m);
V = sqrt(m*g./k);
v1 = V.*tanh(w);
t90 = atanh(0.9)./w;
fprintf('  k   V_mps  v1_mps   t90_s\n')
fprintf('%.1f %7.4f %7.4f %7.4f\n', ...
    [k;V;v1;t90])

%% 【06】 H63　初始值与另一时刻
t = [0 0.5];
A = -3; B = 2;
y = A*sinh(2*t)+B*cosh(2*t);
dy = 2*(A*cosh(2*t)+B*sinh(2*t));
z = (-exp(2*t)+5*exp(-2*t))/2;
fprintf(' t        y        dy    z\n')
fprintf('%.1f %8.4f %8.4f %7.4f\n', ...
    [t;y;dy;z])

%% 【07】 H65　切点和切线
x = 2*asinh(1);
y = 3*cosh(x/2);
s = 1.5*sinh(x/2);
b = y-s*x;
fprintf('x = %.6f  y = %.6f\n',x,y)
fprintf('s = %.6f  b = %.6f\n',s,b)

%% 【08】 H67　配出振幅和位移
p = [-8 8]; q = [-2 -2];
b = log(abs(p./q))/2;
A = 2*sign(p).*sqrt(abs(p.*q));
x = -0.5;
y = p*exp(x)+q*exp(-x);
z = [A(1)*cosh(x+b(1)) ...
     A(2)*sinh(x+b(2))];
fprintf('  A    beta      y       z\n')
fprintf('%3d %7.4f %7.4f %7.4f\n', ...
    [A;b;y;z])
