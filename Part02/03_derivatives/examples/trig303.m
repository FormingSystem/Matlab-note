%% 【01】 五个位置的斜率
u = [-1 -0.5 0 0.5 1];
x = pi*u;
h = 1e-4;
s = (sin(x+h)-sin(x-h))/(2*h);
fprintf('   x/pi    slope      cos\n')
fprintf('%7.2f %8.4f %8.4f\n',[u;s;cospi(u)])

%% 【02】 同一转角的两种刻度
a = 30;
x = a*pi/180;
da = [1 0.1 0.01];
h = da*pi/180;
rise = sind(a+da)-sind(a-da);
perDeg = rise./(2*da);
perRad = rise./(2*h);
fprintf('  deg     perDeg     perRad\n')
fprintf('%5.2f %10.7f %10.7f\n', ...
    [da;perDeg;perRad])
fprintf('cos = %.7f\n',cos(x))

%% 【03】 正弦差商的两部分
x = pi/3;
h = [-0.1 -0.01 0.01 0.1];
a = sin(x)*(cos(h)-1)./h;
b = cos(x)*sin(h)./h;
q = (sin(x+h)-sin(x))./h;
assert(max(abs(q-a-b)) < 1e-12)
fprintf('    h       A       B     sum\n')
fprintf('%5.2f %7.4f %7.4f %7.4f\n', ...
    [h;a;b;a+b])

%% 【04】 正弦乘上一个变量
x = [0 pi/2 pi];
p = sin(x);
q = x.*cos(x);
d = p+q;
f = @(z) z.*sin(z);
h = 1e-5;
test = (f(x+h)-f(x-h))/(2*h);
fprintf('   x  f(x)  left right  test\n')
fprintf('%4.2f %5.2f %5.2f %5.2f %5.2f\n', ...
    [x;f(x);p;q;test])
assert(max(abs(d-test)) < 1e-8)

%% 【05】 余弦与正切的变化率
x = [-pi/3 0 pi/3];
h = 1e-5;
dc = -sin(x);
dt = sec(x).^2;
c = (cos(x+h)-cos(x-h))/(2*h);
t = (tan(x+h)-tan(x-h))/(2*h);
fprintf('    x      dc     dt    test\n')
fprintf('%5.2f %7.3f %6.2f %7.3f\n', ...
    [x;dc;dt;t])
assert(max(abs(c-dc)) < 1e-8)
assert(max(abs(t-dt)) < 1e-8)

%% 【06】 正切能在哪些点求导
u = [0 0.25 0.5 0.75 1];
c = cospi(u);
ok = c~=0;
d = NaN(size(u));
d(ok) = 1./c(ok).^2;
fprintf('x/pi  valid    slope\n')
fprintf('%4.2f %6d %8.3f\n',[u;ok;d])
fprintf('cos(pi/2) = %.3g\n',cos(pi/2))

%% 【07】 原商允许哪些输入
k = -2:2;
u = k/4;
s = sinpi(u);
c = cospi(u);
ok = c~=0 & mod(k-1,4)~=0;
y = NaN(size(k));
d = y;
v = c(ok)-s(ok);
y(ok) = 1./v;
d(ok) = (s(ok)+c(ok))./v.^2;
fprintf(' x/pi  ok       y      dy\n')
fprintf('%5.2f %3d %7.3f %7.3f\n', ...
    [u;ok;y;d])

%% 【08】 两条水平切线
k = [0 1];
x = -pi/4+k*pi;
f = @(t) sec(t)./(1-tan(t));
h = 1e-5;
y = f(x);
q = (f(x+h)-f(x-h))/(2*h);
fprintf('   x/pi        y    |q|\n')
fprintf('%7.2f %8.5f %6.1e\n', ...
    [x/pi;y;abs(q)])
assert(max(abs(q)) < 1e-8)

%% 【09】 一个周期的五次读数
u = 0:0.5:2;
s = 6*cospi(u);
v = -6*sinpi(u);
a = -6*cospi(u);
fprintf(' t/pi    s    v    a  speed\n')
fprintf('%5.1f %4g %4g %4g %6g\n', ...
    [u;s;v;a;abs(v)])

%% 【10】 用余数查高阶导数
x = pi/6;
n = [0 1 2 3 2027];
r = mod(n,4);
v = [cos(x) -sin(x) -cos(x) sin(x)];
d = v(r+1);
fprintf(' order   r  slot   value\n')
fprintf('%6d %3d %5d %7.3f\n',[n;r;r+1;d])

%% 【11】 给正弦比找上下界
h = [-0.6 -0.1 -0.01 0.01 0.1 0.6];
r = sin(h)./h;
lo = cos(h);
fprintf('    h    lower    ratio\n')
fprintf('%5.2f %8.5f %8.5f\n',[h;lo;r])
assert(all(lo < r & r < 1))

%% 【12】 余弦差的舍入
h = 10.^(-2:-2:-12);
direct = (cos(h)-1)./h;
stable = -sin(h).^2./(h.*(1+cos(h)));
fprintf('    h    direct    stable\n')
fprintf('%5.0e %9.2e %9.2e\n', ...
    [h;direct;stable])

%% 【13】 给正弦配上同一个角
x = [-0.1 -0.001 0.001 0.1];
t = 5*x;
y = sin(t)./(3*x);
ref = (5/3)*(sin(t)./t);
bad = 5*sin(x)./(3*x);
fprintf('     x     ratio     wrong\n')
fprintf('%6.3f %9.6f %9.6f\n',[x;y;bad])
assert(all(abs(y-ref) < 1e-14))

%% 【14】 角乘余切
x = [-0.1 -0.01 0.01 0.1];
y = x.*cot(x);
z = cos(x)./(sin(x)./x);
fprintf('     x     x*cot     check\n')
fprintf('%6.2f %9.6f %9.6f\n',[x;y;z])

%% 【15】 余弦差除以正弦
x = [-1e-9 -0.1 0.1 1e-9];
a = (cos(x)-1)./sin(x);
b = -sin(x)./(1+cos(x));
fprintf('      x    direct     stable\n')
fprintf('%7.0e %9.2e %10.2e\n',[x;a;b])

%% 【16】 每度的变化与每弧度的变化
d = [-60 0 60];
perRad = cosd(d);
perDeg = (pi/180)*perRad;
h = 0.01;
q = (sind(d+h)-sind(d-h))/(2*h);
fprintf(' deg  perRad    perDeg     test\n')
fprintf('%4g %7.3f %9.6f %8.6f\n', ...
    [d;perRad;perDeg;q])
fprintf('minus 0.5: %.2e %.2e\n', ...
    cosd(60)-0.5,cos(pi/3)-0.5)

%% 【17】 从二阶小量中读出比例
h = 10.^(-1:-1:-12);
a = (1-cosd(h))./h.^2;
b = 2*(sind(h/2)./h).^2;
i = [1 4 7 9 12];
fprintf('    h    direct     stable\n')
fprintf('%5.0e %9.3e %10.4e\n', ...
    [h(i);a(i);b(i)])
fprintf('zero rows = %d\n',nnz(a==0))

%% 【18】 商的禁点与切点
k = [-1 0];
x = atan(0.5)+k*pi;
y = 1./(2*cos(x)+sin(x));
p = -atan(2)+[0 1]*pi;
fprintf('   tangent      y    pole\n')
fprintf('%10.6f %7.4f %8.4f\n',[x;y;p])
fprintf('holes: %.4f %.4f\n',-pi/2,pi/2)
