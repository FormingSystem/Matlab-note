%% 【01】 四次幂在 2 处的差商
a = 2;
h = [-0.1 -0.01 0.01 0.1];
f = @(x) x.^4;
q = (f(a+h)-f(a))./h;
fprintf('   h         slope\n')
fprintf('%6.2f %13.6f\n',[h;q])

%% 【02】 常值、一次幂和高次幂
x = [-2 0 2];
dc = zeros(size(x));
d1 = ones(size(x));
d2 = 2*x;
d4 = 4*x.^3;
fprintf(' x   dc  d1  d2   d4\n')
fprintf('%2d %4d %3d %3d %4d\n',[x;dc;d1;d2;d4])

%% 【03】 漏掉系数会在哪里露馅
x = [0 1 2];
good = 4*x.^3;
bad = x.^3;
fprintf(' x   good   bad\n')
fprintf('%2d %6d %5d\n',[x;good;bad])
fprintf('size = %d by %d\n',size(good))

%% 【04】 倒数幂和平方根的可用位置
x = [-4 0 4];
u = nan(size(x)); v = u;
i = x ~= 0;
j = x > 0;
u(i) = -2./x(i).^3;
v(j) = 1./(2*sqrt(x(j)));
fprintf(' x    du        dv\n')
fprintf('%2d %9.5f %8.3f\n',[x;u;v])

%% 【05】 实立方根的四次方与平方
x = [-8 -1 0 1 8];
r = nthroot(x,3);
f = r.^4; g = r.^2;
df = 4*r/3;
dg = nan(size(x));
k = x ~= 0;
dg(k) = 2./(3*r(k));
fprintf(' x   f  g    df      dg\n')
fprintf('%2d %3d %2d %7.3f %7.3f\n',[x;f;g;df;dg])

%% 【06】 负底数的两条计算路径
a = -8;
z = a^(1/3);
r = nthroot(a,3);
fprintf('z = %.4f %+.4fi\n',real(z),imag(z))
fprintf('r = %g\n',r)
fprintf('cubes = %.2f %g\n',real(z^3),r^3)
fprintf('real? %d %d\n',isreal(z),isreal(r))

%% 【07】 同一点的两条直线
a = 4; b = a*sqrt(a);
m = 1.5*sqrt(a);
x = [3 4 5];
T = b+m*(x-a);
N = b-(x-a)/m;
fprintf(' x    tangent  normal\n')
fprintf('%2d %9.3f %7.3f\n',[x;T;N])
fprintf('dot = %g\n',[1 m]*[-m;1])

%% 【08】 水平切线处的法线
a = 0;
m = 2*a;
t = [-1 0 1];
u = a - m*t;
v = a^2 + t;
fprintf('t    x    y\n')
fprintf('%2d %3d %4d\n',[t;u;v])

%% 【09】 逐项与按系数求导
p = [2 0 -1 0];
d = polyder(p);
x = [-1 0 2];
y = polyval(p,x);
v = polyval(d,x);
w = 6*x.^2-1;
fprintf('d = %d %d %d\n',d)
fprintf(' x   y   v   w\n')
fprintf('%2d %3d %3d %3d\n',[x;y;v;w])

%% 【10】 漏零、系数差和样本差
x = [0 1 2];
p = [2 0 -1 0];
lost = [2 -1 0];
v = polyval(polyder(p),x);
u = polyval(polyder(lost),x);
s = diff(polyval(p,x))./diff(x);
fprintf(' x   v   u\n')
fprintf('%2d %3d %3d\n',[x;v;u])
fprintf('diff(p) = %d %d %d\n',diff(p))
fprintf('secants = %g %g\n',s)

%% 【11】 从导数零点回到曲线
p = [1 0 -8 0 5];
d = polyder(p);
a = sort(roots(d));
b = polyval(p,a);
m = polyval(d,a);
fprintf(' x    y    slope\n')
fprintf('%3g %4g %7g\n',[a b m].')

%% 【12】 从位置到速度再到加速度
s = [1 -6 9 2];
v = polyder(s);
a = polyder(v);
t = [0 1 2 3 4];
S = polyval(s,t);
V = polyval(v,t);
A = polyval(a,t);
fprintf(' t    s    v    a\n')
fprintf('%2d %4d %4d %4d\n',[t;S;V;A])

%% 【13】 指数曲线在横坐标零处的斜率
h = [-0.01 -0.0001 0.0001 0.01];
u = (2.^h-1)./h;
v = (3.^h-1)./h;
w = (exp(h)-1)./h;
fprintf('      h     b=2    b=3    b=e\n')
fprintf('%7.4f %6.4f %6.4f %6.4f\n',[h;u;v;w])

%% 【14】 步长很小，差商反而为零
h = [1e-4 1e-10 1e-18];
u = (exp(h)-1)./h;
v = expm1(h)./h;
fprintf('   h     raw      expm1\n')
fprintf('%.0e %9.6f %9.6f\n',[h;u;v])
fprintf('rounded? %d\n',exp(h(end))==1)

%% 【15】 函数值、斜率与二阶导数
x = [-1 0 log(2) 1];
f = exp(x)-2*x;
d = exp(x)-2;
dd = exp(x);
fprintf('    x      f     df    ddf\n')
fprintf('%6.3f %6.3f %6.3f %6.3f\n',[x;f;d;dd])

%% 【16】 平行条件与重根
p = [1 0 -6 0 1];
d = polyder(p);
m = 4*exp(log(2));
c = d; c(end) = c(end)-m;
z = roots(c);
fprintf('target = %g\n',m)
fprintf('real(z)    imag(z)\n')
fprintf('%10.7f %+.2e\n',[real(z) imag(z)].')

%% 【17】 逐条验算平行切线
p = [1 0 -6 0 1];
m = 4*exp(log(2));
a = [-1 2];
b = polyval(p,a);
k = b-m*a;
err = polyval(polyder(p),a)-m;
fprintf(' x    y    m    k    err\n')
fprintf('%2g %4g %4g %4g %5g\n',[a;b;m+0*a;k;err])
fprintf('y = %gx %+g\n',[m+0*a;k])

%% 【18】 两种底数的左右差商
b = [2.70 2.74];
h = [-1e-3;1e-3;-1e-6;1e-6];
m = (b.^h-1)./h;
fprintf('%g %.4f %.4f\n',[h m].')
fprintf('e = %.6f\n',exp(1))

%% 【19】 交换一次项和二次项的系数
t = [0 2];
p = [-3 7 0];
q = [7 -3 0];
fprintf('%g %g\n',polyval(polyder(p),t))
fprintf('%g %g\n',polyval(polyder(q),t))

%% 【20】 在原位置留出无效项
x = [-1 0 1 4];
ok = x>0;
d = nan(size(x));
u = x(ok);
d(ok) = 3*sqrt(u)-2./u.^3;
fprintf('%g %d %g\n',[x;ok;d])

%% 【21】 先开实五次根再求整数幂
t = [-1 1];
u = nthroot(t,5);
d = -(2/5)*u.^(-7)+3*t.^2;
fprintf('%g %g %.1f\n',[t;u;d])

%% 【22】 漏掉一次项会改变每处斜率
t = -1:1;
p = [9 12 4];
q = [9 0 4];
d = polyval(polyder(p),t);
bad = polyval(polyder(q),t);
fprintf('%g %g %g\n',[t;d;bad])

%% 【23】 保留约分前排除的位置
x = [-1 0 2];
p = [-2 5 0];
d = polyval(polyder(p),x);
orig = d;
orig(x==0) = NaN;
fprintf('%g %g %g\n',[x;d;orig])

%% 【24】 实立方根和指数共用有效位置
v = [-1 0 1];
ok = v~=0;
u = nthroot(v(ok),3);
d = nan(size(v));
d(ok) = -2./u.^5-exp(v(ok));
fprintf('%g %g\n',[v;d])

%% 【25】 为两个自变量分别排列系数
x = 3;
t = 2;
px = [2*t -t^3 0];
pt = [-x 0 2*x^2 0];
a = polyval(polyder(px),x);
b = polyval(polyder(pt),t);
fprintf('x %g %g\n',polyval(px,x),a)
fprintf('t %g %g\n',polyval(pt,t),b)

%% 【26】 在两个位置沿两个方向求导
x = [2 4];
t = [4 2];
dx = @(x,t) -4*t./x.^3-1./t;
dt = @(x,t) 2./x.^2+x./t.^2;
v = [x;t;dx(x,t);dt(x,t)];
fprintf('%g %g %g %g\n',v)

%% 【27】 把切点代回两条候选直线
p = [1 -2 0 2];
x0 = 2;
y0 = polyval(p,x0);
m = polyval(polyder(p),x0);
b = y0-m*x0;
fprintf('%g %g %g\n',y0,m,b)
fprintf('%g %g\n',m*x0+b,m*x0+y0)

%% 【28】 同一点的高度和斜率
x = [0 log(2)];
y = 3*exp(x)-2*x;
m = 3*exp(x)-2;
fprintf('%.4f %.4f %.4f\n',[x;y;m])

%% 【29】 把曲线禁点与切线上有值的位置分开
x = [-2 0 2];
ok = x~=0;
y = nan(size(x));
y(ok) = 2*x(ok)+4./x(ok);
lineY = x-4;
fprintf('%g %g %g\n',[x;y;lineY])

%% 【30】 四次根在零处和正数处的斜率
x = [0 16];
y = 2*x.^(1/4)-x/4;
d = nan(size(x));
ok = x>0;
d(ok) = 0.5*x(ok).^(-3/4)-0.25;
fprintf('%g %g %g\n',[x;y;d])

%% 【31】 用斜率乘积检查负倒数
x = 0;
m = 3*x^2-1+3*exp(x);
n = -1/m;
fprintf('%g %g\n',m,n)
fprintf('%g %g\n',m*n,m*(1/m))

%% 【32】 检查法线经过的是哪一个点
x0 = 4;
y0 = x0^(5/2);
m = 2.5*x0^(3/2);
x = [0 x0];
n = y0-(x-x0)/m;
fprintf('%g %g %g\n',[x;n;y0-x/m])

%% 【33】 第二次求导应传哪一组系数
p = [0.002 0 -0.03 0 0 0 0];
d = polyder(p);
dd = polyder(d);
fprintf('%.3f %.3f\n',polyval(d,2),polyval(dd,2))

%% 【34】 在一和六十四处分辨两个负指数
r = [1 64];
d = r.^(-1/2)+r.^(-2/3);
dd = -0.5*r.^(-3/2)-(2/3)*r.^(-5/3);
fprintf('%g %.6f %.6f\n',[r;d;dd])

%% 【35】 比较速度为零和加速度为零的时刻
p = [1 -6 9 0];
d = polyder(p);
t = [1 2 3];
v = polyval(d,t);
a = polyval(polyder(d),t);
fprintf('%g %g %g\n',[t;v;a])

%% 【36】 瞬时斜率与下一分钟温升
p = [0.01 -0.2 3 25];
rate = polyval(polyder(p),5);
T = polyval(p,[5 6]);
fprintf('%.2f %.2f %.2f %.2f\n',rate,T,diff(T))

%% 【37】 把面积增量乘斜率再回到原模型
P = @(A) 1.5*A.^(3/4);
A = 16;
h = 1;
est = 1.125*A^(-1/4)*h;
gain = P(A+h)-P(A);
fprintf('%.5f %.5f %.5f\n',est,gain,est-gain)

%% 【38】 压强增大十千帕时的体积变化
P = 100;
V = 0.6;
k = P*V;
d = -k/P^2;
change = k/(P+10)-V;
fprintf('%.5f %.5f %.5f\n',d,d*10,change)

%% 【39】 在拟合曲线上求两处斜率
P = 20:10:80;
L = [113 120 129 130 127 124 111];
p = polyfit(P,L,2);
d = polyder(p);
r = polyval(d,[35 65]);
q = [2 6];
fitL = polyval(p,P(q));
e = L(q)-fitL;
fprintf('%.2f %.2f %.2f\n',p)
fprintf('%.2f %.2f\n',r)
fprintf('%g %g %.2f %.2f\n',[P(q);L(q);fitL;e])

%% 【40】 两处零斜率各对应一个高度
p = [1 -3 -9 1];
d = polyder(p);
a = sort(roots(d));
y = polyval(p,a);
m = polyval(d,a);
fprintf('%g %g %.1f\n',[a y m].')

%% 【41】 在未舍入的切点验斜率
a = log(5/2);
y = 2*exp(a)-5*a;
m = 2*exp(a)-5;
fprintf('%.9g\n',[a y m])

%% 【42】 按列保留切点和截距
a = [-2 2];
y = a.^3-9*a+2;
b = y-3*a;
fprintf('%g %g\n',[a;y;b].')

%% 【43】 约去步长前后对照
a = -2;
h = [-0.1 0.1 0.001 0];
q = (7./(a+h)-7/a)./h;
r = -7./(a*(a+h));
fprintf('%g %.5f %.5f\n',[h;q;r])

%% 【44】 同一点的值与两阶导数
p = [3 4 5];
d = polyder(p);
dd = polyder(d);
a = -1;
fprintf('%g\n',polyval(p,a))
fprintf('%g\n',polyval(d,a))
fprintf('%g\n',polyval(dd,a))

%% 【45】 让同次幂落在同一列
p = [-3 -12 -30];
d = polyder(p);
dd = polyder(d);
r = [0 0 dd]+2*[0 d]-p;
fprintf('%g %g %g\n',r)

%% 【46】 切点高度与斜率成对验算
p = [1 2 -3 -1 2];
x = [0 1];
y = polyval(p,x);
m = polyval(polyder(p),x);
fprintf('%g %g %g\n',[x;y;m])

%% 【47】 在接头核对两个多项式
left = [-3/4 0 1 0];
right = [-2 0 4];
x = 2;
yl = polyval(left,x);
yr = polyval(right,x);
ml = polyval(polyder(left),x);
mr = polyval(polyder(right),x);
fprintf('%g %g\n',[yl yr;ml mr])

%% 【48】 六百次幂差商的实际步长
h = [-1e-6 1e-6 1e-18];
x = 2+h;
dx = x-2;
q = ((x/2).^600-1)./dx;
fprintf('%.0e %.0e %.5f\n',[h;dx;q])

%% 【49】 先登记竖直法线再查斜线
for c = [0 1 3]
    a = 0;
    if c>1
        r = sqrt(2*(c-1));
        a = [a -r r];
    end
    fprintf('%g %d',c,numel(a))
    fprintf(' %g',a)
    fprintf('\n')
end
