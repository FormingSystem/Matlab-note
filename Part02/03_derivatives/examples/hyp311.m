%% 【01】 从两列指数算出和、差与商
x = [-log(2) 0 log(2)];
p = exp(x);
q = exp(-x);
s = (p-q)/2;
c = (p+q)/2;
r = s./c;
fprintf('   p    q      s     c     r\n')
fprintf('%4.1f %4.1f %6.2f %5.2f %5.1f\n', ...
    [p;q;s;c;r])

%% 【02】 零点两侧的三个倒数
x = [-log(2) 0 log(2)];
a = csch(x);
b = sech(x);
d = coth(x);
fprintf('  csch    sech    coth\n')
fprintf('%7.3f %7.3f %7.3f\n',[a;b;d])

%% 【03】 很小的输入还能保留吗
x = 1e-18;
p = exp(x);
q = exp(-x);
fprintf('p == q: %d\n',p==q)
fprintf('half diff: %g\n',(p-q)/2)
fprintf('sinh:      %g\n',sinh(x))

%% 【04】 商在两端的表现
x = [0 2 20 800];
a = sinh(x)./cosh(x);
b = tanh(x);
fprintf('  x     ratio      tanh  eq1\n')
fprintf('%3d %9.6f %9.6f %3d\n', ...
    [x;a;b;b==1])

%% 【05】 同高支点之间的净空
x = [-6 0 6];
a = 10;
h = 4;
u = x/a;
y = h+a*(cosh(u)-1);
fprintf('x_m     u    y_m\n')
fprintf('%3d %5.1f %7.4f\n',[x;u;y])
fprintf('sag_m: %.4f\n',y(3)-y(2))

%% 【06】 固定波长改变水深
g = 9.81;
L = 12;
d = [0.3 3 30];
u = 2*pi*d/L;
v0 = sqrt(g*L/(2*pi));
v = v0*sqrt(tanh(u));
fprintf(' d_m       u    v_mps  v/v0\n')
fprintf('%4.1f %7.3f %7.4f %6.4f\n', ...
    [d;u;v;v/v0])
fprintf('v0_mps: %.4f\n',v0)

%% 【07】 两个等价式在大输入处分开
x = [0 1 20];
a = cosh(x).^2-sinh(x).^2;
b = 1-tanh(x).^2;
c = sech(x).^2;
fprintf(' x   diff    1-t^2    sech^2\n')
fprintf('%2d %6.2f %9.2g %9.2g\n', ...
    [x;a;b;c])

%% 【08】 同一行的两组输入
x = [-1 0 2];
y = [1 2 -1];
a = sinh(x).*cosh(y);
b = cosh(x).*sinh(y);
e = abs(a+b-sinh(x+y));
fprintf('x+y       a       b    ok\n')
fprintf('%3d %8.4f %8.4f %4d\n', ...
    [x+y;a;b;e<1e-12])
fprintf('size: %d by %d\n',size(x+y.'))

%% 【09】 用差商检查复合函数的导数
x = [0.5 2];
u = sqrt(2*x);
d = sinh(u)./u;
f = @(t) cosh(sqrt(2*t));
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' x    u      d        q\n')
fprintf('%.1f  %2d %8.5f %8.5f\n',[x;u;d;q])
fprintf('near: %d\n',all(abs(q-d)<1e-8))

%% 【10】 右差商的两种写法
h = [1e-2 1e-6 1e-20];
u = sqrt(2*h);
q = (cosh(u)-1)./h;
r = (sinh(u/2)./(u/2)).^2;
fprintf('   h        q          r\n')
fprintf('%5.0e %10.7f %10.7f\n',[h;q;r])

%% 【11】 余弦型读数能还原符号吗
x = [-2 0 2];
u = cosh(x);
p = acosh(u);
q = asinh(sinh(x));
fprintf(' x    cosh    backC   backS\n')
fprintf('%2d %7.4f %7.3f %7.3f\n',[x;u;p;q])

%% 【12】 先选实数输入再作反演
v = [-1 -0.5 0 0.5 1 1.1];
ok = abs(v)<1;
u = NaN(size(v));
u(ok) = atanh(v(ok));
fprintf('    v  ok       u\n')
fprintf('%5.1f %3d %9.5f\n',[v;ok;u])

%% 【13】 对数中的小正数消失了
x = [-1 -1e10];
a = sqrt(x.^2+1);
w = x+a;
b = log(w);
c = asinh(x);
fprintf('   w         log      asinh\n')
fprintf('%8.4g %9.4f %9.4f\n',[w;b;c])
fprintf('odd: %.4f\n',-asinh(-x(2)))

%% 【14】 倒数和反函数换序
x = [-2 0.5 2];
a = acsch(x);
b = asinh(1./x);
fprintf('  x      acsch   asinh(1/x)\n')
fprintf('%4.1f %10.6f %10.6f\n',[x;a;b])
fprintf('1/asinh(2): %.6f\n',1/asinh(2))

%% 【15】 负输入处的反双曲余割导数
x = [-2 2];
d = -1./(abs(x).*sqrt(1+x.^2));
h = 1e-5;
q = (acsch(x+h)-acsch(x-h))/(2*h);
fprintf(' x     formula     slope\n')
fprintf('%2d %11.7f %11.7f\n',[x;d;q])

%% 【16】 数学禁点和邻近的机器输入
a = pi/4;
x = [a-0.1 a-1e-9 a a+0.1];
v = sin(2*x);
ok = abs(v)<1;
d = NaN(size(x));
d(ok) = 2./cos(2*x(ok));
fprintf('   x-a     hit  ok     slope\n')
fprintf('%9.1e %3d %3d %9.4f\n', ...
    [x-a;x==a;ok;d])

%% 【17】 校正前后反查位移
raw = [1.98 2 2.5];
for add = [0 0.02]
    U = raw+add;
    ok = U>=2;
    r = NaN(size(U));
    r(ok) = 5*acosh(U(ok)/2);
    l = -r;
    l(r==0) = 0;
    back = 2*cosh([l(ok);r(ok)]/5);
    err = abs(back-U(ok));
    assert(all(err<1e-12,'all'))
    assert(all(isnan(l(~ok)) & isnan(r(~ok))))
    fprintf('%.2f %8.4f %8.4f %d\n', ...
        [U;l;r;U==2])
end

%% 【18】 限幅器的输出和斜率
u = [-800 -20 0 20 800];
p = 5*(sinh(u)./cosh(u));
q = 5*tanh(u);
fprintf('   u   old new  badP badQ\n')
fprintf('%4d %5g %3g %5d %4d\n', ...
    [u;p;q;~isfinite(p);~isfinite(q)])
fprintf('d: %.3g %.3g\n', ...
    5*(1-tanh(20)^2),5*sech(20)^2)
