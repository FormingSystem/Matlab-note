%% 【01】 指数与振荡组合的方程
x = [0 0.4 1.2];
A = 2; B = -3;
u = A*cos(2*x)+B*sin(2*x);
du = -2*A*sin(2*x)+2*B*cos(2*x);
ddu = -4*u;
y = exp(-x).*u;
d = exp(-x).*(du-u);
dd = exp(-x).*(ddu-2*du+u);
r = dd+2*d+5*y;
fprintf('x      y          residual\n')
fprintf('%.1f %10.6f %12.3g\n',[x;y;r])

%% 【02】 找出全部指数参数
r = sort(roots([1 -2 -8])).';
x = 0.3;
y = exp(r*x);
d = r.*y;
dd = r.^2.*y;
fprintf('r       y        residual\n')
fprintf('%3g %10.6f %10.3g\n',[r;y;dd-2*d-8*y])

%% 【03】 正弦的第四十五阶导数
x = pi/9;
z = 3*x;
v = [sin(z) cos(z) -sin(z) -cos(z)];
n = [0 1 2 3 4 45];
k = mod(n,4)+1;
d = 3.^n.*v(k);
fprintf('n   slot    value\n')
fprintf('%2d    %d   %12.6g\n',[n;k;d])

%% 【04】 一千零一次乘积求导
a = 1; b = 2;
for k = 1:1001
    b = a-b;
    a = -a;
end
x = [-1 0 2];
v = (a*x+b).*exp(-x);
w = (999-x).*exp(-x);
fprintf('a = %g   b = %g\n',a,b)
fprintf('x      recur      formula\n')
fprintf('%2g %11.5f %11.5f\n',[x;v;w])

%% 【05】 往复运动的瞬时速度
t = 1/12;       % 秒，向右为正
w = 8*pi;       % rad/s
s = @(q) 12+0.6*sin(w*q);
v = 0.6*w*cos(w*t);
h = 1e-5;
d = (s(t+h)-s(t-h))/(2*h);
fprintf('s = %.5f mm\n',s(t))
fprintf('v = %.6f mm/s\n',v)
fprintf('check = %.6f mm/s\n',d)

%% 【06】 逐个筛选停顿时刻
A = 3; w = 4*pi; p = -pi/6;  % 向右为正
k = -1:4;
t = (pi/2+k*pi-p)/w;
j = (0<=t) & (t<=1);
q = w*t(j)+p;
s = A*sin(q);
v = A*w*cos(q);
fprintf('k   t(s)    s(mm)  v(mm/s)\n')
fprintf('%d %.6f %5.1f %10.2g\n', ...
    [k(j);t(j);s;v])

%% 【07】 照度的瞬时变化率
t = 1;             % h
w = 2*pi/9;        % rad/h
L = @(q) 300+25*sin(w*q);
d = 25*w*cos(w*t);
fprintf('L(1) = %.3f lx\n',L(t))
fprintf('slope = %.2f lx/h\n',d)
fprintf('mean = %.2f lx/h\n',L(1)-L(0))

%% 【08】 两时刻的热负荷斜率
t = [4 8];         % h
w = 2*pi/24;       % rad/h
p = w*(t-4);
H = 10+1.8*sin(p);
d = 1.8*w*cos(p);
fprintf('t(h)     H(W)    dH(W/h)\n')
fprintf('%3g %10.5f %10.5f\n',[t;H;d])
fprintf('rate ratio = %.3f\n',d(1)/d(2))

%% 【09】 衰减振动的两项速度
t = [0 1/6 1/3 1/2];  % s，向右为正
w = 3*pi;
p = 3*exp(-t);
a = -p.*sin(w*t);
b = w*p.*cos(w*t);
v = a+b;
fprintf('t(s)    a+b in mm/s\n')
fprintf('       a      b      v\n')
fprintf('%.3f %6.2f %6.2f %6.2f\n',[t;a;b;v])

%% 【10】 比例的连续门限与采样
p = @(t) 1./(1+7*exp(-0.8*t));
b = log(63)/0.8;      % min
t = 0:0.1:8;
k = find(p(t)>=0.9,1);
q = t(k-1:k);
v = p(q);
fprintf('cross = %.6f min\n',b)
fprintf('t(min)    p      rate(/min)\n')
fprintf('%.1f %10.7f %10.7f\n', ...
    [q;v;0.8*v.*(1-v)])
fprintf('first index = %d\n',k)

%% 【11】 脉冲读数的升降
t = [5 12.5 20];      % s
E = exp(-0.08*t);
U = 0.8*t.*E;
v = 0.8*(1-0.08*t).*E;
fprintf('t(s)    U(mV)    dU(mV/s)\n')
fprintf('%4g %10.6f %10.6f\n',[t;U;v])

%% 【12】 半径变化与体积变化
t = [0 2];            % s，高 4 cm 不变
r = 2+0.1*t.^2;       % cm
dr = 0.2*t;
V = 4*pi*r.^2;
a = 8*pi*r;
b = a.*dr;
fprintf('s   V(cm^3) a(cm^2) b(cm^3/s)\n')
fprintf('%g %9.4f %8.4f %8.4f\n',[t;V;a;b])

%% 【13】 同一位置的往返速度
t = [1 2 3];        % s，向右为正
s = (t-2).^2;       % m
v = 2*(t-2);
k = t~=2;
d = nan(size(t));
d(k) = sign(v(k))./sqrt(s(k));
a = v.*d;
fprintf('t  s   v    dv/ds  product\n')
fprintf('%g  %g %3g %7g %7g\n',[t;s;v;d;a])
fprintf('a = %g %g m/s^2\n',diff(v)./diff(t))

%% 【14】 用前八次计数拟合
t = 0:7;             % min，仅用拟合组
y = [120 134 153 173 191 219 242 274];
p = polyfit(t,log(y),1);
F = @(x) exp(polyval(p,x));
j = [2 7];
m = (y(j+1)-y(j-1))/2;
d = p(1)*F(t(j));
fprintf('A = %.6f   k = %.7f\n',exp(p(2)),p(1))
fprintf('log SSE = %.7f\n', ...
    sum((polyval(p,t)-log(y)).^2))
fprintf('min    secant   model(/min)\n')
fprintf('%g %10.4f %10.4f\n',[t(j);m;d])
fprintf('F(8) = %.5f\n',F(8))

%% 【15】 奇偶性的导数检验
x = [-1 -0.4 0 0.4 1];
a = 2*x.*exp(x.^2);
b = cos(x)+x.^2.*cos(x)+2*x.*sin(x);
fprintf('x        E''        O''\n')
fprintf('%4.1f %10.5f %10.5f\n',[x;a;b])

%% 【16】 倒数求导与商法则
x = [-2 -1 0 1 2];
f = 1+x.^2; df = 2*x;
g = x-1;
k = g~=0;
a = nan(size(x)); b = a;
q = g(k);
a(k) = df(k)./q-f(k)./q.^2;
b(k) = (df(k).*q-f(k))./q.^2;
fprintf('x      product   quotient\n')
fprintf('%2g %10.5f %10.5f\n',[x;a;b])

%% 【17】 角度制的余弦导数
q = [0 30 90];         % 度
h = 1e-4;              % 度
d = -(pi/180)*sind(q);
v = (cosd(q+h)-cosd(q-h))/(2*h);
fprintf('deg     per deg      check\n')
fprintf('%3g %11.8f %11.8f\n',[q;d;v])
fprintf('at 90: per rad = %g\n',-sind(90))

%% 【18】 两种绝对值的单侧斜率
F = @(x) abs(sin(2*x));
G = @(x) sin(2*abs(x));
a = [0 pi/2 -pi/2];
h = 1e-6;
fprintf('x      left     right\n') % 先 F 后 G
for f = {F,G}
    y = f{1};
    l = (y(a)-y(a-h))/h;
    r = (y(a+h)-y(a))/h;
    fprintf('%7.4f %6.3f %6.3f\n',[a;l;r])
end

%% 【19】 切点与横轴截距
b = [2 2 0.5 0.5];
a = [-1 2 -1 2];
y = b.^(a-1);
m = y.*log(b);
c = a-y./m;
fprintf('b    a      c       |a-c|\n')
fprintf('%3g %3g %9.5f %9.5f\n', ...
    [b;a;c;abs(a-c)])

%% 【20】 经过指定点的唯一切线
b = [2 0.5 exp(1)];
a = 1+1./log(b);
y = b.^(a-1);
m = y.*log(b);
v = y+m.*(1-a);
fprintf('b      x0      y0    T(1)\n')
fprintf('%.3f %7.4f %7.4f %7.2g\n',[b;a;y;v])

%% 【21】 三层复合的求值位置
x = [0 pi/6 1];
h = sin(2*x);
g = exp(h);
d = 2*g.*g.*(2*cos(2*x));
f = @(x) exp(2*sin(2*x))+1;
u = 1e-5;
q = (f(x+u)-f(x-u))/(2*u);
fprintf('x       chain      check\n')
fprintf('%6.3f %10.5f %10.5f\n',[x;d;q])

%% 【22】 二阶公式不能漏的项
x = [0 0.5 1];
a = -sin(x.^2).*(2*x).^2;
b = 2*cos(x.^2);
f = @(q) sin(q.^2);
h = 1e-4;
v = (f(x+h)-2*f(x)+f(x-h))/h^2;
fprintf('x     a       b      sum  check\n')
fprintf('%.1f %6.3f %6.3f %6.3f %6.3f\n', ...
    [x;a;b;a+b;v])
