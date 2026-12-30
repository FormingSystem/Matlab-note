%% 【01】 E37 先算根式还是先求正弦的导数
x = [-0.5 0 0.5];
u = sqrt(1+x.^2);
v = tan(u);
d = cos(v).*sec(u).^2.*x./u;
f = @(z) sin(tan(sqrt(1+z.^2)));
h = 1e-5;
s = (f(x+h)-f(x-h))/(2*h);
fprintf('   x       d        s\n')
fprintf('%4.1f %8.4f %8.4f\n',[x;d;s])

%% 【02】 E38 反正割的负输入
x = [-4 4];
u = x/2;
b = u./(abs(u).*sqrt(u.^2-1));
d = asec(u)+b;
f = @(z) z.*asec(z/2);
h = 1e-5;
s = (f(x+h)-f(x-h))/(2*h);
fprintf(' x        b       d       s\n')
fprintf('%2d %8.4f %7.4f %7.4f\n',[x;b;d;s])

%% 【03】 E40 一个周期内的两条主值支
a = pi/2;
f = @(t) asin(cos(2*t));
h = [0.1 0.01 0.001];
l = (f(a)-f(a-h))./h;
r = (f(a+h)-f(a))./h;
s = (f(a+h)-f(a-h))./(2*h);
fprintf('    h    left  right  center\n')
fprintf('%5.3f %7.3f %6.3f %7.3f\n',[h;l;r;s])

%% 【04】 E42 先查反正弦再取对数
f = @(z) log(asin(1-z.^2));
h = [1e-2 1e-3 1e-4];
l = (f(0)-f(-h))./h;
r = (f(h)-f(0))./h;
fprintf('    h      left     right\n')
fprintf('%.0e %9.5f %9.5f\n',[h;l;r])

%% 【05】 E44 什么时候改为对纵坐标求导
y = [1 2];
x = (y+log(y))./y.^2;
b = 1+1./y-2*x.*y;
r = b./y.^2;
d = NaN(size(y));
ok = b~=0;
d(ok) = y(ok).^2./b(ok);
fprintf('y      x     dx/dy    dy/dx\n')
fprintf('%d %7.4f %8.4f %8.4f\n',[y;x;r;d])

%% 【06】 E45 取对数时漏掉的零点
x = [0 1 2];
p = sqrt(x+4)./(x+2).^4;
w = 1-x;
a = 0.5./(x+4)-4./(x+2);
d = p.*w.^2.*(w.*a-3);
b = p.*w.^3.*(a-3./w);
fprintf('x     log rule     product\n')
fprintf('%d %12.6f %11.6f\n',[x;b;d])

%% 【07】 E49 导数有限而中间量溢出
x = [-400 0 1 400];
u = 2*x;
b = 2*(sinh(u)./cosh(u));
d = 2*tanh(u);
fprintf('   x     ratio     direct\n')
fprintf('%4d %9.5f %10.5f\n',[x;b;d])

%% 【08】 E50 绝对值不能填上原式的孔
x = [-2 -1 0 1 2];
ok = x~=-1 & x~=1;
z = x(ok);
d = NaN(size(x));
d(ok) = 1./(z+1);
fprintf(' x ok       d\n')
fprintf('%2d %2d %7.3f\n',[x;ok;d])

%% 【09】 E51 什么时候能反查双曲余弦
x = [0 0.5 1];
u = sinh(2*x);
ok = u>1;
d = NaN(size(x));
d(ok) = 2*cosh(2*x(ok))./sqrt(u(ok).^2-1);
fprintf('  x      u ok       d\n')
fprintf('%3.1f %6.3f %2d %7.3f\n',[x;u;ok;d])

%% 【10】 E54 根式被余弦包住时
f = @(t) sin(cos(sqrt(sin(2*t)))).^2;
b = pi/2;
h = [1e-2 1e-4 1e-6];
p = (f(h)-f(0))./h;
q = (f(b)-f(b-h))./h;
fprintf('    h      at 0   at pi/2\n')
fprintf('%.0e %9.5f %9.5f\n',[h;p;q])

%% 【11】 E56 重复使用积法则
f = @(t) t.*sin(2*t);
t = pi/8;
h = [0.1 0.01 0.001];
d = 4*cos(2*t)-4*t*sin(2*t);
s = (f(t+h)-2*f(t)+f(t-h))./h.^2;
fprintf('    h     exact      est\n')
fprintf('%5.3f %9.6f %9.6f\n',[h;d+0*h;s])

%% 【12】 E57 隐式曲线的上下两支
x = [1 1];
y = [1 -1];
p = -x.^3./(2*y.^3);
d = -9*x.^2./(4*y.^7);
r = 3*x.^2+6*y.^2.*p.^2+2*y.^3.*d;
fprintf(' y      p       d   r\n')
fprintf('%2d %6.2f %7.2f %3g\n',[y;p;d;r])

%% 【13】 E58 每求一次导数多一个因子
x = -1;
n = 0:4;
d = (-2).^n.*factorial(n)./(3+2*x).^(n+1);
fprintf('n   derivative\n')
fprintf('%d %12g\n',[n;d])

%% 【14】 E60 把两种小角放回各自分母
t = [-0.1 -0.01 0.001 0.01 0.1];
y = t.^3./(sin(t).*tan(3*t).^2);
fprintf('     t         y        9y\n')
fprintf('%6.3f %9.6f %9.6f\n',[t;y;9*y])

%% 【15】 E61 平方三角函数的切线
a = pi/6;
h = [-0.02 0 0.02];
x = a+h;
m = -12*cos(2*a)*sin(2*a);
y = 3*cos(2*x).^2;
z = 3/4+m*h;
fprintf('    h    curve     line\n')
fprintf('%5.2f %8.5f %8.5f\n',[h;y;z])

%% 【16】 E64 交叉项对法线的影响
r = sqrt(8/7);
x = [2 r];
y = [1 -2*r];
a = 2*x+y;
b = x+4*y;
m = -a./b;
n = NaN(size(x));
ok = a~=0;
n(ok) = b(ok)./a(ok);
fprintf('      x   tangent   normal\n')
fprintf('%7.4f %9.4f %8.4f\n',[x;m;n])

%% 【17】 E69 不要漏掉另一半周期
a = atan(1/sqrt(3));
x = a+[0 1]*pi;
y = sin(x)+sqrt(3)*cos(x);
m = cos(x)-sqrt(3)*sin(x);
fprintf('   x/pi      y          m\n')
fprintf('%7.4f %6.2f %10.2e\n',[x/pi;y;m])

%% 【18】 E70 从指定斜率倒找椭圆上的点
r = sqrt(12/7);
y = [r -r];
x = -2*y;
x = [x x];
y = [y y(2) y(1)];
e = x.^2+3*y.^2-12;
m = -x./(3*y);
fprintf('   x     y      e       m\n')
fprintf('%5.2f %5.2f %6.0e %7.3f\n',[x;y;e;m])
