%% 【01】 抬高一条电压曲线
v = @(t) 2+0.5*sin(2*pi*t);
up = @(t) v(t)+0.3;
t = 0:0.25:1;
fprintf('%.2f  %.1f  %.1f\n',[t;v(t);up(t)])

%% 【02】 信号晚到和采集晚开始
v = @(t) 2+0.5*sin(2*pi*t);
late = @(t) v(t-0.25);
start = @(t) v(t+0.25);
t = 0:0.25:1;
a = [t;v(t);late(t);start(t)];
fprintf('%.2f  %.1f  %.1f  %.1f\n',a)

%% 【03】 放大全部还是只放大偏差
v = @(t) 2+0.5*sin(2*pi*t);
t = [0 0.25 0.75];
u = v(t);
whole = 2*u;
swing = 2+2*(u-2);
fprintf('%.2f  %.1f  %.1f  %.1f\n', ...
    [t;u;whole;swing])

%% 【04】 余弦的高度和周期
x = (0:4)*pi/2;
u = cos(x);
a = 2*u;
b = cos(2*x);
fprintf('%.2f  %2d  %2d  %2d\n', ...
    [x;round(u);round(a);round(b)])

%% 【05】 根函数的两种反射
x = [-4 -1 0 1 4];
p = NaN(size(x));
q = NaN(size(x));
p(x>=0) = -sqrt(x(x>=0));
q(x<=0) = sqrt(-x(x<=0));
fprintf('%2g  %3g  %3g\n',[x;p;q])

%% 【06】 从旧点算新坐标
s = [0 1 4];
x = 1-s/2;
y = 3-2*sqrt(s);
z = 3-2*sqrt(2*(1-x));
fprintf('%d  %4.1f  %2d  %2d\n',[s;x;y;z])

%% 【07】 用顶点检查括号
x = [0 1 2 3];
a = 4*x.^2-16*x+17;
b = (2*(x-2)).^2+1;
c = (2*x-2).^2+1;
fprintf('%d  %2d  %2d  %2d\n',[x;a;b;c])

%% 【08】 从中线和周期恢复电压
lo = 0.8;
hi = 3.2;
mid = (hi+lo)/2;
amp = (hi-lo)/2;
P = 5-1;
v = @(t) mid+amp*sin(2*pi*(t-1)/P);
t = 1:5;
fprintf('%d  %.2f\n',[t;v(t)])
pred = v(1.5);
fprintf('%.4f  %.4f\n',pred,abs(2.87-pred))

%% 【09】 折叠输出和折叠输入
f = @(x) x-1;
x = [-2 -1 0 1 2];
a = abs(f(x));
b = f(abs(x));
fprintf('%2d  %2d  %d  %2d\n',[x;f(x);a;b])

%% 【10】 折线漏掉的零点
x = [0 2];
f = @(x) x-1;
a = interp1(x,abs(f(x)),1);
b = abs(interp1(x,f(x),1));
u = [0 1 2];
c = interp1(u,abs(f(u)),1);
fprintf('%d  %d  %d\n',a,b,c)

%% 【11】 同一输入的和差积商
f = @(x) sqrt(x);
g = @(x) sqrt(4-x);
x = [-1 0 1 4 5];
ok = x>=0 & x<=4;
u = NaN(size(x));
w = NaN(size(x));
u(ok) = f(x(ok));
w(ok) = g(x(ok));
q = NaN(size(x));
use = ok & w~=0;
q(use) = u(use)./w(use);
a = [x;u+w;u-w;u.*w;q];
fprintf('%2g %5.2f %5.2f %5.2f %5.2f\n',a)

%% 【12】 约分后仍须排除的点
x = [-1 0 1 2];
p = x.^2-x;
q = x-1;
y = NaN(size(x));
ok = q~=0;
y(ok) = p(ok)./q(ok);
fprintf('%2g  %3g  %2g\n',[x;y;x])

%% 【13】 传函数与传数值
apply = @(op,x) op(x);
f = @(u) u.^2;
g = @(x) x+1;
h = @(x) f(g(x));
v = h([1 3]);
fprintf('%d  %d\n',isa(h,'function_handle'), ...
    isa(v,'function_handle'))
x = [1 2];
fprintf('%d  %2d  %2d\n',[x;apply(h,x);apply(v,x)])
fprintf('%d  %d\n',3,apply(h,3))

%% 【14】 交换两次调用的顺序
f = @(u) u.^2;
g = @(x) x+2;
x = [-1 0 1 2];
a = f(g(x));
b = g(f(x));
fprintf('%2d  %2d  %2d  %2d\n',[x;a;b;f(x).*g(x)])

%% 【15】 两层实根的允许输入
x = [-1 0 1 4 9 10];
u = NaN(size(x));
y = NaN(size(x));
inner = x>=0;
u(inner) = sqrt(x(inner));
ok = inner & u<=3;
y(ok) = sqrt(3-u(ok));
fprintf('%2d  %4.2f  %d  %4.2f\n',[x;u;ok;y])

%% 【16】 平方不能恢复丢失的定义域
x = [-4 0 4];
g = @(x) sqrt(x);
f = @(u) u.^2;
raw = f(g(x));
ok = x>=0;
y = NaN(size(x));
y(ok) = f(g(x(ok)));
fprintf('%2g  %3g  %3g\n',[x;real(raw);y])

%% 【17】 从角度到余弦的平方
h = @(x) 2*x+1;
g = @cos;
f = @(v) v.^2;
x = [-0.5 0];
u = h(x);
v = g(u);
y = f(v);
fprintf('%.1f  %.4f  %.4f\n',[u;v;y])

%% 【18】 从计数到温升
toV = @(n) n*0.001;
toI = @(v) (v-0.5)/0.25;
rise = @(i) 2*i.^2;
model = @(n) rise(toI(toV(n)));
n = [500 750 1000 1250];
v = toV(n);
i = toI(v);
ok = i>=0 & i<=2;
y = NaN(size(n));
y(ok) = model(n(ok));
fprintf('%4d  %.2f  %d  %3g\n',[n;v;i;y])

%% 【19】 表中查到的值用作下一次输入
key = [0 2 5 8];
F = [4 7 9 1];
G = [5 8 3 0];
[ok,k] = ismember(G,key);
y = NaN(size(key));
y(ok) = F(k(ok));
fprintf('%d  %d  %d  %3g\n',[key;G;k;y])

%% 【20】 从端点和另一点还原根式
x = [-1 0 3];
p = @(x) 5-2*sqrt(x+1);
q = @(x) 5-sqrt(4*(x+1));
fprintf('%2d  %d  %d\n',[x;p(x);q(x)])

%% 【21】 反向测量的周期波形
v = @(s) 3+2*sin(2*pi*(s-2)/8);
y = @(t) 3-(v(t+1)-3)/2;
t = [0 1 3 5 7];
fprintf('%d  %.3f  %.3f\n',[t;v(t+1);y(t)])

%% 【22】 两种绝对值的实数范围
x = [-2 -1 0 1 2];
a = NaN(size(x));
b = NaN(size(x));
i = x>=1;
j = abs(x)>=1;
a(i) = abs(sqrt(x(i)-1)-1);
b(j) = sqrt(abs(x(j))-1)-1;
fprintf('%2g  %3g  %3g\n',[x;a;b])

%% 【23】 同一对函数的商与复合
x = [-1 0 1 2 3];
q = NaN(size(x));
y = NaN(size(x));
a = x>=0 & x~=2;
q(a) = sqrt(x(a))./(2-x(a));
b = x<=2;
y(b) = sqrt(2-x(b));
fprintf('%2g  %6.3f  %5.3f\n',[x;q;y])

%% 【24】 拆开表达式逐层检查
x = [-2 -1 0 1 2];
h = @(x) x.^2-1;
g = @(u) sqrt(u);
f = @(v) 1./v;
u = h(x);
v = NaN(size(x));
y = NaN(size(x));
a = u>=0;
v(a) = g(u(a));
b = a & v~=0;
y(b) = f(v(b));
fprintf('%2d  %2d  %5.3f  %5.3f\n',[x;u;v;y])

%% 【25】 用折线的节点复查读图
x = [-2 0 2 4];
F = [2 0 1 3];
G = [0 1 3 0];
f = @(q) interp1(x,F,q,'linear');
g = @(q) interp1(x,G,q,'linear');
fprintf('%g  %g  %g\n',2,g(2),f(g(2)))
fprintf('%g  %g  %g\n',2,f(2),g(f(2)))
fprintf('%g  %g  %g\n',-2,g(-2),f(g(-2)))
fprintf('%g  %g  %g\n',-2,f(-2),g(f(-2)))

%% 【26】 延时启动与限幅
t = [0 2 3 5 6];
H = @(s) double(s>=0);
r = @(s) s.*H(s);
u = 2*r(t-2);
v = 2*r(t-5);
fprintf('%d  %d  %d  %d\n',[t;u;v;u-v])

%% 【27】 两次线性标定
f = @(u) 2*u+1;
g = @(x) 3*x-4;
x = [0 1 2];
fprintf('%d  %2d  %2d\n',[x;f(g(x));g(f(x))])

%% 【28】 用正负配对拆出奇偶部分
f = @(x) x.^2+3*x-2;
x = -2:2;
e = (f(x)+f(-x))/2;
o = (f(x)-f(-x))/2;
fprintf('%2d  %2d  %2d  %2d  %2d\n', ...
    [x;f(x);e;o;e+o])
