%% 【01】 X12 两条抛物线在哪些交点正交
x = [0 -1];
y = 2*x.^2;
c = x-y.^2;
res = x-(c+y.^2);
s = 2*y+4*x;
fprintf(' x  y  c res  s\n')
fprintf('%2d %2d %2d %3d %2d\n',[x;y;c;res;s])

%% 【02】 X13 两个外切圆的全部公切线
s = [1 1 -1];
v = (3-s)/4;
u = [sqrt(3)/2 -sqrt(3)/2 0];
px = 3*u;
py = 3*v;
qx = s.*u;
qy = 4+s.*v;
err = u.*qx+v.*qy-3;
fprintf('    px   py     qx   qy    err\n')
fprintf('%6.3f %4.1f %6.3f %4.1f %6.1g\n', ...
    [px;py;qx;qy;err])

%% 【03】 X14 有理函数的三十二阶导数
x = [1 -1];
n = 32;
c = 6*factorial(n);
d = c./(x+2).^(n+1);
fprintf(' x    derivative\n')
fprintf('%2d  %12.5e\n',[x;d])

%% 【04】 X15 曲柄转角与滑块速度
r = 30;
L = 100;
w = 120*2*pi/60;
a = [pi/3 -pi/3];
h = sqrt(L^2-r^2*sin(a).^2);
da = -r*w*cos(a)./h;
x = r*cos(a)+h;
v = -r*w*sin(a).*(1+r*cos(a)./h);
fprintf(' a_rad  rad/s    x_mm     mm/s\n')
fprintf('%6.3f %6.3f %7.3f %8.3f\n', ...
    [a;da;x;v])

%% 【05】 X16 三条切线交点的距离比
a = -2; b = 3; t = [-1 1 4];
ux = @(u,v) (u+v)/2;
uy = @(u,v) 2*u.*v-1.5*(u+v)+4;
f = @(u) 2*u.^2-3*u+4;
x = ux(a,b); y = uy(a,b);
pa = hypot(x-a,y-f(a));
pb = hypot(x-b,y-f(b));
da = hypot(x-ux(a,t),y-uy(a,t));
db = hypot(x-ux(t,b),y-uy(t,b));
ra = da/pa;
rb = db/pb;
fprintf(' t    ra    rb   sum\n')
fprintf('%2d %5.2f %5.2f %5.2f\n', ...
    [t;ra;rb;ra+rb])

%% 【06】 X17 每求一次导相位增加多少
a = 3; b = 4;
n = 0:4;
r = hypot(a,b);
phi = atan(b/a);
d = r.^n.*sin(n*phi);
fprintf('n     d_at_0\n')
fprintf('%d %10.4f\n',[n;d])

%% 【07】 X18 靠近圆周率时的指数差商
h = [1e-3 1e-6 1e-16];
x = pi+h;
ok = x~=pi;
raw = NaN(size(h));
z = x(ok);
raw(ok) = (exp(2*sin(z))-1)./(z-pi);
alt = expm1(-2*sin(h))./h;
fprintf('    h ok        raw        alt\n')
fprintf('%5g %2d %10.6f %10.6f\n', ...
    [h;ok;raw;alt])

%% 【08】 X19 椭圆切线和法线的四个截距
u = [3 4];
v = 3*sqrt(1-u.^2/25);
xt = 25./u;
yt = 9./v;
xn = 16*u/25;
yn = -16*v/9;
fprintf('u    xT    yT    xN     yN\n')
fprintf('%d %5.2f %5.2f %5.2f %6.3f\n', ...
    [u;xt;yt;xn;yn])

%% 【09】 X20 正弦作用在平方之前还是之后
h = [-1e-3 -1e-6 1e-6 1e-3];
f = @(x) sin(x.^2);
g = @(x) sin(x).^2;
p = (f(2+h)-f(2))./h;
q = (g(2+h)-g(2))./h;
fprintf('     h          p          q\n')
fprintf('%6g %10.6f %10.6f\n',[h;p;q])

%% 【10】 X21 用切线求两条曲线的夹角
m1 = [4 3 -3 2];
m2 = [-4 0 0 -0.5];
y = abs(m2-m1);
x = abs(1+m1.*m2);
deg = atan2(y,x)*180/pi;
fprintf(' m1    m2    angle_deg\n')
fprintf('%3g %5g %12.3f\n',[m1;m2;deg])

%% 【11】 X22 抛物镜反射光线的方向
p = 2;
x = 0.5; y = 2;
d = [x-p y]/(x+p);
n = [2*p -y];
k = dot(d,n)/dot(n,n);
r = d-2*k*n;
fprintf('         dx     dy\n')
fprintf('in   %6.2f %6.2f\n',d)
fprintf('out  %6.2f %6.2f\n',r)
