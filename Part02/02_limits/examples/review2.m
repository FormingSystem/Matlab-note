%% 【01】 从三笔位置求两段平均速度
t = [0 1 2];
s = [0 2 4];
v = diff(s)./diff(t);
fprintf('%g %g %g\n',[t(1:2);t(2:3);v])

%% 【02】 同一基点的两组差商
p = @(t) 2*t;
q = @(t) 2*t+t.*(t-1).*(t-2);
a = 1;
h = [-1 -1/8 1/8 1];
m = (p(a+h)-p(a))./h;
n = (q(a+h)-q(a))./h;
fprintf('%6g %1g %8.6f\n',[h;m;n])

%% 【03】 配对相除与开方
x = [-0.1 -0.01 0.01 0.1];
u = 9+x;
v = x-2;
q = u./v;
r = sqrt(u);
fprintf('%5g %4g %5g %7.4f %6.4f\n',[x;u;v;q;r])

%% 【04】 原式和指定点值
x = [0.5 1 1.5];
raw = (x.^2-1)./(x-1);
filled = raw;
filled(x==1) = 2;
fprintf('%3g %3g %3g\n',[x;raw;filled])

%% 【05】 同样的两端，不同的中间值
x = 0:0.5:2;
u = x.^2+x;
v = 6*double(x>=1);
fprintf('%3g %4g %1g\n',[x;u;v])

%% 【06】 从左右两侧逼近切线斜率
f = @(x) x.^2-x;
a = 2;
h = [-0.5 -0.125 0.125 0.5];
q = (f(a+h)-f(a))./h;
fprintf('%6g %5g\n',[h;q])

%% 【07】 三笔位置对应两个平均速度
t = [1 2 3];
s = 5+(t-2).^2;
v = diff(s)./diff(t);
fprintf('%1g %1g %2g\n',[t(1:2);t(2:3);v])

%% 【08】 从速度差和位置二次差分复查
t = [1.5 2 2.5];
s = 4+t.^2;
dt = diff(t);
assert(dt(1)>0 && dt(1)==dt(2))
v = diff(s)./dt;
a = diff(v)/dt(1);
b = diff(s,2)/dt(1)^2;
fprintf('%g %g\n',v)
fprintf('%g %g %g\n',t(2),a,b)

%% 【09】 用禁点检验约分
x = [-5 -4 -3];
u = (x.^2-16)./(x+4);
v = x-4;
fprintf('%2g %3g %2g\n',[x;u;v])

%% 【10】 同一个角的两种表示
x = [0.5 1 1.5];
u = (x-1).^2;
q = u+pi/3;
y = [x; cos(q); cosd(q*180/pi); cosd(u+60)];
fprintf('%3g %8.6f %8.6f %8.6f\n',y)

%% 【11】 原式和约分后的输入范围
x = [-2.5 -2 -1.5 1 2];
d = x.^2+x-2;
f = (x.^2-4)./d;
g = (x-2)./(x-1);
fprintf('%4g %7g %7g %1d\n',[x;f;g;d~=0])

%% 【12】 当动点与基点重合
h = [-1/8 1/8 2^-54];
u = 2+h;
q = (u.^3-8)./h;
p = 12+6*h+h.^2;
fprintf('%8.3g %6g %7.5g %7.5g\n',[h;u-2;q;p])

%% 【13】 检查根号内外的变化
t = 9+[-1/8 1/8 2^-49];
z = t+7;
q = (sqrt(z)-4)./(t-9);
p = 1./(sqrt(z)+4);
fprintf('%8.3g %6g %7.5g %7.5g\n',[t-9;z-16;q;p])

%% 【14】 正负两端分别缩放
x = [-1e200 -5 5 1e200];
f = sqrt(x.^2-16)./(3*x-12);
g = sign(x).*sqrt(1-(4./x).^2);
g = g./(3-12./x);
fprintf('%7g %9g %9g\n',[x;f;g])

%% 【15】 对数前先查真数
t = [1e-2 1e-8 1e-18];
u = 1-exp(-t);
v = -expm1(-t);
fprintf('%5g %7.4g %8g %8g\n',[t;u;log(u);log(v)])

%% 【16】 相消与溢出分开查
x = [1 1e18 1e200];
r = sqrt(x.^2+6*x+1);
q = (6*x+1)./(r+x);
u = 1./x;
p = (6+u)./(sqrt(1+6*u+u.^2)+1);
fprintf('%6g %7g %7g %7g\n',[x;r-x;q;p])

%% 【17】 只计算允许的振荡项
x = [-0.2 -0.1 0 0.1 0.2];
y = NaN(size(x));
k = x~=0;
t = x(k);
y(k) = t.^2.*sin(1./t.^3);
fprintf('%4g %9.6f %4g\n',[x;y;x.^2])

%% 【18】 开半径与去心条件
e = 1/2;
d = e/4;
x = -1+(-2:2)*d/2;
a = abs(x+1);
k = a>0 & a<d;
r = abs((3-4*x)-7);
fprintf('%7g %1d %4g %1d\n',[x;k;r;r<e])

%% 【19】 实立方根的两侧检验
e = 1/2;
d = e^3/2;
x = d*[-1 -1/8 1/8 1];
y = nthroot(2*x,3);
k = abs(x)>0 & abs(x)<d;
fprintf('%10g %5g %1d %1d\n',[x;y;k;abs(y)<e])

%% 【20】 用一笔输入否定候选半径
e = 1;
x = -2+[-5 -2 2 5]/16;
a = abs(x+2);
p = a>0 & a<e/3;
q = a>0 & a<min(1,e/4);
r = abs(x.^2+x-2);
fprintf('%7g %1d %1d %10.8f\n',[x;p;q;r])

%% 【21】 能求值与受约束分开标记
M = 6;
x = [-1.25 -1 -15/16 -3/4 0];
a = x+1;
k = a>0;
b = k & a<9/M^2;
y = NaN(size(x));
y(k) = 3./sqrt(a(k));
fprintf('%7g %1d %1d %3g\n',[x;k;b;y])

%% 【22】 把两条限制分列
x = [-4 -2 0 2 4];
a = x.^2-4;
b = x.^2-16;
k = a>=0 & b~=0;
y = NaN(size(x));
y(k) = sqrt(a(k))./b(k);
fprintf('%2g %1d %1d %3g\n',[x;a>=0;b~=0;y])

%% 【23】 由曲线高度差找交点
x = 0:0.25:1;
u = cos(sqrt(x));
v = exp(x-1);
fprintf('%4g %8.6f %8.6f %9.6f\n',[x;u;v;u-v])

%% 【24】 核对切点和两侧的高度差
x = [-1.5 -1 -0.5];
y = 7-3*x.^2;
z = 6*x+10;
fprintf('%4g %4g %1g %4g\n',[x;y;z;z-y])

%% 【25】 把两个截距分别代回
a = [-1 3];
y = 6./(a-1);
m = -6./(a-1).^2;
b = y-m.*a;
err = m.*a+b-y;
fprintf('%2g %2g %4g %4g %1g\n',[a;y;m;b;err])

%% 【26】 让四个区间共用起点
s = @(t) 2+6*t-2*t.^2;
b = [3 2 1.5 1.125];
h = b-1;
ds = s(b)-s(1);
fprintf('%5g %5g %7g %4g\n',[b;h;ds;ds./h])

%% 【27】 压力扰动与容积读数
V = @(p) 240./p;
p = 120;
h = [-1 1];
v = V(p+h);
q = (v-V(p))./h;
m = (-240/p^2)*ones(size(h));
fprintf('%2g %8.6f %9.6f %9.6f\n',[h;v;q;m])

%% 【28】 一个百分点和相对提高百分之一
P = @(p) 2+0.08*p+0.0005*p.^2;
p = 40;
b = [p+1 p*1.01];
h = b-p;
d = P(b)-P(p);
fprintf('%4g %3g %7.5f %7.5f\n',[b;h;d;0.12*h])

%% 【29】 先选出允许代入的基点
x = [0 1 2];
ok = x~=1;
u = x(ok)-1;
y = NaN(size(x));
m = NaN(size(x));
y(ok) = 5./u.^2;
m(ok) = -10./u.^3;
fprintf('%1g %3g %3g\n',[x;y;m])

%% 【30】 用下标配对六个估计区间
t = 0:2:10;
p = [75 65 45 35 35 15];
a = [1 1 2 3 4 5];
b = [2 3 4 5 6 6];
m = (p(b)-p(a))./(t(b)-t(a));
fprintf('%5g',t)
fprintf('\n')
fprintf('%5g',m)
fprintf('\n')

%% 【31】 不等时距下的跨段电流
t = [0 5 10 25 35];
Q = [0 4 9 39 58];
k = 3;
j = k-1:k+1;
dt = diff(t(j));
dQ = diff(Q(j));
I = dQ./dt;
fprintf('%2g %2g %1g\n',[dt;dQ;I])
fprintf('%g %g\n',sum(dQ)/sum(dt),mean(I))

%% 【32】 把点值留在误差带检查之外
x = [1.75 2 2.25];
u = x-2;
g = u.^2;
e = sign(u).*g;
e(u==0) = 7;
inside = abs(u)>0 & abs(u)<1;
bad = inside & (abs(e)>g);
fprintf('%4g %7g %1d %1d\n',[x;e;inside;bad])

%% 【33】 能分辨取整方式的输入
x = [-0.25 0 0.25 0.5];
u = 2*x;
a = floor(u)+floor(-u);
b = fix(u)+fix(-u);
fprintf('%5g %2g %1g\n',[x;a;b])
