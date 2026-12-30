%% 【01】 每弧度和每秒
k = 0:3;
t = k*pi/6;
u = 3*t;
s = 6*cos(u);
outer = -6*sin(u);
v = outer*3;
fprintf('    t       s  outer      v\n')
fprintf('%5.2f %7.2f %6.2f %6.2f\n', ...
    [t;s;outer;v])

%% 【02】 用原位移核对速度
s = @(t) 6*cos(3*t);
t = [0 pi/6 pi/4];
h = 1e-5;
q = (s(t+h)-s(t-h))/(2*h);
bad = -6*sin(3*t);
v = 3*bad;
fprintf('    t    omit       v   check\n')
fprintf('%5.2f %7.3f %7.3f %7.3f\n', ...
    [t;bad;v;q])
assert(all(abs(q-v)<1e-7))

%% 【03】 四种数值分开存
x = [-1 0 1 2];
u = x.^2+4;
inner = 2*x;
outer = 1./(2*sqrt(u));
d = outer.*inner;
fprintf(' x  u    df/du du/dx    dF/dx\n')
fprintf('%2d %2d %8.4f %5d %8.4f\n', ...
    [x;u;outer;inner;d])

%% 【04】 同一个根式的两种写法
g = @(x) x.^2+4;
dg = @(x) 2*x;
df = @(u) 1./(2*sqrt(u));
dF = @(x) df(g(x)).*dg(x);
x = [-2; 0; 2];
d = dF(x);
r = x./sqrt(x.^2+4);
fprintf('   x    chain   simple\n')
fprintf('%4d %8.4f %8.4f\n',[x d r].')
assert(isequal(size(d),size(x)))
assert(all(abs(d-r)<1e-14))

%% 【05】 乘法与逐元素乘法
x = [1 2 3];
du = 2*x;
df = 1./(2*sqrt(x.^2+4));
d = df.*du;
one = df*du.';
grid = df.*du.';
fprintf('d     %d x %d\n',size(d))
fprintf('one   %d x %d\n',size(one))
fprintf('grid  %d x %d\n',size(grid))
fprintf('one = %.5f\n',one)
fprintf('d(2) = %.5f\n',d(2))
fprintf('grid(2,1) = %.5f\n',grid(2,1))

%% 【06】 平方写在正弦里面还是外面
x = [0 0.5 1];
a = sin(x.^2);
b = sin(x).^2;
da = cos(x.^2).*(2*x);
db = 2*sin(x).*cos(x);
fprintf('   x     a     b     da     db\n')
fprintf('%4.1f %5.3f %5.3f %6.3f %6.3f\n', ...
    [x;a;b;da;db])

%% 【07】 用相邻输入重算两个原式
F = @(x) [sin(x.^2);sin(x).^2];
x = [-1 0.5 1];
h = 1e-5;
q = (F(x+h)-F(x-h))/(2*h);
d = [2*x.*cos(x.^2);sin(2*x)];
fprintf('rows %d, cols %d\n',size(q))
fprintf('   x      qA      qB\n')
fprintf('%4.1f %7.4f %7.4f\n',[x;q])
assert(all(abs(q-d)<1e-8,'all'))

%% 【08】 高次幂保留内层
x = [-0.5 0 0.5 1];
u = 1-2*x.^3;
du = -6*x.^2;
outer = 8*u.^7;
d = outer.*du;
fprintf('    x     u    outer        d\n')
fprintf('%5.1f %5.2f %8.3f %8.3f\n', ...
    [x;u;outer;d])

%% 【09】 实立方根的倒数
x = [-3 -2 0 1 2];
u = x.^2+x-2;
ok = u~=0;
r = nthroot(u(ok),3);
y = NaN(size(x));
d = NaN(size(x));
y(ok) = 1./r;
d(ok) = -(2*x(ok)+1)./(3*r.^4);
fprintf(' x   u       y       d\n')
fprintf('%2d %3d %7.4f %7.4f\n',[x;u;y;d])

%% 【10】 先查分母再求四次幂的导数
t = [-1 -0.5 0 1 2];
den = 2*t+1;
ok = den~=0;
u = NaN(size(t));
d = NaN(size(t));
u(ok) = (t(ok)-1)./den(ok);
du = 3./den(ok).^2;
d(ok) = 4*u(ok).^3.*du;
fprintf('    t      u          d\n')
fprintf('%5.1f %6.2f %10.5f\n',[t;u;d])

%% 【11】 乘积的两项贡献
x = [-1 -0.5 0 0.5 1];
u = 2*x+1;
v = 1-x.^2;
a = 4*u.*v.^2;
b = u.^2.*(2*v).*(-2*x);
d = a+b;
fprintf('    x      a      b      d\n')
fprintf('%5.1f %6.2f %6.2f %6.2f\n', ...
    [x;a;b;d])
r = 4*u.*v.*(1-x-3*x.^2);
assert(all(d==r))

%% 【12】 指数是另一个函数
x = [-pi/3 0 pi/3];
u = -sin(x);
y = exp(u);
du = -cos(x);
d = y.*du;
fprintf('     x      y     du      d\n')
fprintf('%6.3f %6.3f %6.3f %6.3f\n', ...
    [x;y;du;d])

%% 【13】 正弦里面还有正弦
x = [0 pi/6 pi/2];
u = sin(x);
v = 3*u;
d = cos(v).*3.*cos(x);
F = @(z) sin(3*sin(z));
h = 1e-5;
q = (F(x+h)-F(x-h))/(2*h);
fprintf('    u     v       d       q\n')
fprintf('%5.2f %5.2f %7.4f %7.4f\n', ...
    [u;v;d;q])
assert(all(abs(q-d)<1e-8))

%% 【14】 正割的输入又乘了常数
k = 0:4;
r = k/4;
ok = cospi(r)~=0;
v = NaN(size(k));
d = NaN(size(k));
v(ok) = 1./cospi(r(ok));
w = v(ok);
d(ok) = exp(w).*w.*tan(pi*r(ok))*2;
fprintf(' k   u/pi     sec       d\n')
fprintf('%2d %6.2f %7.3f %7.3f\n', ...
    [k;r;v;d])

%% 【15】 底数与指数交换位置
x = [0 1 2 3];
p = x.^2;
a = 2.^x;
dp = 2*x;
da = a*log(2);
fprintf(' x   p   a   dp       da\n')
fprintf('%2d %3d %3d %4d %8.5f\n', ...
    [x;p;a;dp;da])

%% 【16】 指数里的一次换元
x = [-1 0 1];
u = 1-x.^2;
y = 3.^u;
d = y.*log(3).*(-2*x);
F = @(z) 3.^(1-z.^2);
h = 1e-5;
q = (F(x+h)-F(x-h))/(2*h);
fprintf(' x    y       d       q\n')
fprintf('%2d %4g %7.4f %7.4f\n',[x;y;d;q])
assert(all(abs(q-d)<1e-8))

%% 【17】 每四秒减半的变化率
t = [0 4 8];
v = 5*(0.5).^(t/4);
d = v*log(0.5)/4;
meanRate = diff(v)./diff(t);
fprintf(' t    V(t)     dV/dt\n')
fprintf('%2d %7.3f %9.5f\n',[t;v;d])
fprintf('first mean = %.5f\n',meanRate(1))

%% 【18】 输入动了而中间量没动
h = [-0.1 -0.01 0.01 0.1];
du = max(h,0).^2;
dy = (1+du).^2-1;
q = dy./h;
ratio = NaN(size(h));
k = du~=0;
ratio(k) = dy(k)./du(k);
fprintf('    h     du  dy/du    dy/h\n')
fprintf('%5.2f %6.4f %6.3f %7.4f\n', ...
    [h;du;ratio;q])

%% 【19】 同一外层下的两种内层
x = [-1 0 1];
a = x.^2;
b = x.^4;
ok = a>0 & b>0;
p = NaN(size(x));
q = NaN(size(x));
p(ok) = (2*x(ok))./(2*sqrt(a(ok)));
q(ok) = (4*x(ok).^3)./(2*sqrt(b(ok)));
fprintf(' x  ok    p    q\n')
fprintf('%2d %3d %4g %4g\n',[x;ok;p;q])

%% 【20】 从两边单独检验原点
h = [0.1 0.01 0.001];
F = @(x) [sqrt(x.^2);sqrt(x.^4)];
a = (F(-h)-F(0))./(-h);
b = (F(h)-F(0))./h;
fprintf('    h   AL   AR     BL    BR\n')
fprintf('%5.3f %4g %4g %6.3f %5.3f\n', ...
    [h;a(1,:);b(1,:);a(2,:);b(2,:)])

%% 【21】 同一位置的两种速度
b = [1;2];
t = pi/2;
u = 3*t+b*sin(2*t);
w = 3+2*b*cos(2*t);
s = 6*cos(u);
v = -6*sin(u).*w;
F = @(z) 6*cos(3*z+b*sin(2*z));
h = 1e-5;
q = (F(t+h)-F(t-h))/(2*h);
fprintf(' b    s(mm)  w     v     q\n')
fprintf('%2d %8.1e %2d %5.2f %5.2f\n', ...
    [b s w v q].')
assert(all(abs(v-q)<1e-7))
