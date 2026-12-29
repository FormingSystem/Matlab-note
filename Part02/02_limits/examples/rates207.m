%% 【01】 第三秒附近的电压
U = @(t) 6*exp(-t/3);
a = 3;
h = [-1 -0.1 -0.01 0.01 0.1 1];
t = a+h;
q = (U(t)-U(a))./(t-a);
fprintf('%g %.6f %.6f\n',[h;U(t);q])

%% 【02】 从割线到切线
f = @(x) x.^2+1;
a = 2;
x = [1 1.9 1.99 2.01 2.1 3];
q = (f(x)-f(a))./(x-a);
s = x+a;
fprintf('%.2f %.2f %.2f\n',[x;q;s])

%% 【03】 动点和增量的两种写法
f = @(x) 6./x;
a = 3;
h = [-1 -0.25 0.25 1];
x = a+h;
p = (f(x)-f(a))./(x-a);
q = (f(a+h)-f(a))./h;
s = -2./(3+h);
fprintf('%g %g %.3f %.3f %.3f\n',[h;x;p;q;s])

%% 【04】 两点重合时的差商
a = 3;
h = [1e-8 1e-14 1e-16];
x = a+h;
d = x-a;
q = NaN(size(d));
k = d~=0;
q(k) = (6./x(k)-2)./d(k);
s = -2./(3+d);
fmt = '%g %.17g\n  %.3g %.6f %.6f\n';
fprintf(fmt,[h;x;d;q;s])

%% 【05】 折点两侧的割线
f = @(x) abs(x-2);
a = 2;
h = [1 0.5 0.25];
L = (f(a-h)-f(a))./(-h);
R = (f(a+h)-f(a))./h;
S = (f(a+h)-f(a-h))./(2*h);
fprintf('%g %g %g %g\n',[h;L;R;S])

%% 【06】 从放手到落地之前
H = 60;
b = sqrt(H/4.9);
t = [1 2 b];
s = 4.9*t.^2;
v = 9.8*t;
w = -v;
fprintf('%.4f %.2f %.3f %.3f\n',[t;s;v;w])

%% 【07】 换一个求导点
f = @(x) x.^2-6*x+5;
a = [2 3 4];
h = 0.25;
q = (f(a+h)-f(a))/h;
m = 2*a-6;
fprintf('%g %g %g %g\n',[a;f(a);q;m])

%% 【08】 减错基点高度
f = @(x) x.^2-6*x+5;
a = 2;
h = [-0.25 -0.125 0.125 0.25];
q = (f(a+h)-f(a))./h;
w = (f(a+h)-(-4))./h;
fprintf('%g %g %g\n',[h;q;w])

%% 【09】 根式相减前后
a = 4;
h = [-1e-4 1e-4 1e-16];
x = a+h;
d = x-a;
k = d~=0;
q = NaN(size(x));
q(k) = (1./sqrt(x(k))-0.5)./d(k);
r = -1./(sqrt(a)*sqrt(x).*(sqrt(a)+sqrt(x)));
fmt = '%g %.17g\n  %.3g %.7f %.7f\n';
fprintf(fmt,[h;x;d;q;r])

%% 【10】 差商离极限有多远
a = 4;
x = a+[1e-2 1e-6 1e-10 1e-14];
d = x-a;
q = (1./sqrt(x)-0.5)./d;
r = -1./(2*sqrt(x).*(2+sqrt(x)));
e = abs(q+1/16);
b = abs(r+1/16);
fprintf('%.3g %.4g %.4g\n',[d;e;b])

%% 【11】 两条直线都经过切点
a = 4;
y = a^2-6*a+5;
m = 2*a-6;
k = [2 -2 2];
b = [-11 5 -10];
point = k*a+b==y;
slope = k==m;
fprintf('%g %g %d %d\n',[k;b;point;slope])

%% 【12】 成本增加多少
C = @(x) 120+4*x+0.02*x.^2;
a = 50;
h = [0.5 1 5 10];
d = C(a+h)-C(a);
q = d./h;
p = (4+0.04*a)*h;
e = d-p;
fprintf('%g %.3f %.2f %g %.3f\n',[h;d;q;p;e])

%% 【13】 固定第三秒查全表
t = [1 2 3 4 5];
u = [310 222 160 114 78];
j0 = 3;
h = t-t(j0);
v = u-u(j0);
q = NaN(size(t));
k = h~=0;
q(k) = v(k)./h(k);
fprintf('%g %g %g %g\n',[t;h;v;q])

%% 【14】 相邻区间与中心估计
t = [1 2 3 4 5];
u = [310 222 160 114 78];
q = diff(u)./diff(t);
L = t(1:4);
R = t(2:5);
fprintf('%g %g %g\n',[L;R;q])
p = (q(2)+q(3))/2;
s = (u(4)-u(2))/(t(4)-t(2));
fprintf('%g %g\n',p,s)

%% 【15】 左右时距不相等
t = [2 3 5];
u = [222 160 78];
h = diff(t);
q = diff(u)./h;
p = mean(q);
s = (u(3)-u(1))/(t(3)-t(1));
w = sum(h.*q)/sum(h);
fprintf('%g %g\n',q)
fprintf('%g %g %g\n',p,s,w)

%% 【16】 步长和电压分辨率
U = @(t) 6*exp(-t/3);
h = [1 0.1 0.01 0.001 0.0001];
L = U(3-h);
R = U(3+h);
q = (R-L)./(2*h);
p = (round(1000*R)-round(1000*L))./(2000*h);
s = (round(100*R)-round(100*L))./(200*h);
fprintf('%g %.6f %g %g\n',[h;q;p;s])

%% 【17】 同一个基点的四条割线
f = @(x) x.^2+4*x+1;
a = -1;
x = [-2 -1.25 -1 -0.75 0];
d = x-a;
k = d~=0;
m = NaN(size(x));
m(k) = (f(x(k))-f(a))./d(k);
fprintf('%g %g %g\n',[x;d;m])

%% 【18】 直线在另一个位置也过曲线
x = [-2 0 1 2];
f = x.^3-2*x+3;
l = x+1;
fprintf('%g %g %g %g\n',[x;f;l;f-l])

%% 【19】 到达地面的时刻
H = 44.1;
b = sqrt(H/4.9);
t = [0 1 b];
y = H-4.9*t.^2;
v = -9.8*t;
fprintf('%.3f %.3f %.3f\n',[t;y;v])

%% 【20】 同一高度的两次经过
t = [0 1 3 5 6];
H = 12*t-2*t.^2;
v = 12-4*t;
fprintf('%g %g %g\n',[t;H;v])

%% 【21】 共用一笔位置的四段运动
s = @(t) (t-2).^2/2+1;
a = [0 2 4 4];
b = [4 4 5 6];
d = s(b)-s(a);
v = d./(b-a);
fprintf('%g %g %g %g\n',[a;b;d;v])

%% 【22】 加到基点后还剩多少
h = [-1 -1/8 1/8 1 2^(-52)];
x = 5+h;
d = x-5;
k = d~=0;
q = NaN(size(x));
q(k) = (sqrt(3*x(k)+1)-4)./d(k);
s = 3./(sqrt(3*x+1)+4);
fprintf('%.3g %g %g %.3f %.3f\n',[h;x;d;q;s])

%% 【23】 先查原式再查差商
x = [-2 1 2 3];
k = x~=-2;
m = k & x~=2;
q = NaN(size(x));
s = q;
q(m) = (x(m).^2./(x(m)+2)-1)./(x(m)-2);
s(k) = (x(k)+1)./(x(k)+2);
fprintf('%g %d %d %.5f %.5f\n',[x;k;m;q;s])

%% 【24】 三个基点共用一个步长
a = [-1 3 4];
h = 1/2;
f = @(x) x.^2-6*x+7;
q = (f(a+h)-f(a))./h;
m = 2*a-6;
fprintf('%g %g %g %g\n',[a;q;m;q-m])

%% 【25】 基点可用还要查动点
a = [0 2 3 4];
h = 1;
k = a~=3;
m = k & (a+h~=3);
v = NaN(size(a));
q = v;
v(k) = 7./(3-a(k)).^2;
q(m) = 7./((3-a(m)-h).*(3-a(m)));
fprintf('%g %g %g %g\n',[a;a+h;v;q])

%% 【26】 反排两列还是只反排一行
x = [3 -1];
y = [-1 5];
u = fliplr(x);
v = fliplr(y);
a = diff(y)/diff(x);
b = diff(v)/diff(u);
c = diff(v)/diff(x);
fprintf('%g %g %g\n',[a b c])

%% 【27】 更换原点再算速度
h = [-0.5 0.5];
s = @(t) 5*t-2*t.^2;
r = @(t) s(t)-10;
a = (s(2+h)-s(2))./h;
b = (r(2+h)-r(2))./h;
v = -3;
fprintf('%g %g %g %g %g\n',[s(2) a v abs(v)])
fprintf('%g %g %g %g %g\n',[r(2) b v abs(v)])

%% 【28】 两种写法核对速度方向
h = [-1 -0.25 0.25 1];
s = @(t) 8-24./(t+2);
t = 2+h;
q = (s(t)-s(2))./h;
u = 6./(4+h);
fprintf('%g %g %.5f %.5f\n',[h;t;q;u])

%% 【29】 不同基点的同一差商
h = [-1 -0.01 0.01 1];
f = @(x) sqrt(2*x);
g = @(x) sqrt(16+2*x);
p = (f(8+h)-f(8))./h;
q = (g(h)-g(0))./h;
fprintf('%g %.6f %.6f\n',[h;p;q])

%% 【30】 下一块板的成本
cost = @(x) 120+2*x+x.^2/64;
d = [8 1];
inc = cost(64+d)-cost(64);
avg = inc./d;
est = 4*d;
a = [d;inc;avg;est;inc-est];
fprintf('%g %.8g %.8g %g %g\n',a)

%% 【31】 按区间成对取端点
t = [1 1.5 2 2.5 3];
u = [96 78 64 53 44];
l = [1 2 3 3];
r = [3 3 4 5];
dt = t(r)-t(l);
rate = (u(r)-u(l))./dt;
fprintf('%g %g %g %g\n',[t(l);t(r);dt;rate])

%% 【32】 长度随时间的平均变化
t = [0 2 4 6 8];
u = [0 24 64 120 192];
s = diff(u)./diff(t);
a = [t(1:end-1);t(2:end);s];
fprintf('%g %g %g\n',a)
fprintf('mean = %g\n',mean(s(1:2)))

%% 【33】 三种相位下的差商
n = [1 5 25 125];
h = 2./(n*pi);
u = 2./(2*n*pi+pi/2);
v = 2./(2*n*pi+3*pi/2);
s = @(z) sin(2./z);
a = [n;s(h);u;s(u);v;s(v)];
fprintf('%g %.4f %.4f %.0f %.4f %.0f\n',a)

%% 【34】 检查差商的大小
h = [-0.1 -0.01 -0.001 0 0.001 0.01 0.1];
k = h~=0;
s = NaN(size(h));
s(k) = h(k).*sin(2./h(k));
fprintf('%g %.7f %g\n',[h;s;abs(h)])

%% 【35】 右端时刻改变以后
t = [1 2 3 4 5];
u = [310 222 160 114 78];
for r = [4 5]
    k = [2 3 r];
    s = diff(u(k))./diff(t(k));
    v = (u(r)-u(2))/(t(r)-t(2));
    fprintf('%g %g %g %g %g\n',[t(r) s mean(s) v])
end
