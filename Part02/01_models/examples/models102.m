%% 【01】 用半秒读数检验
t = [0 1 2];
u = [1 2 5];
f = @(t) 1+t.^2;
g = @(t) f(t)+t.*(t-1).*(t-2);
q = 0.5;
pred = [interp1(t,u,q,'linear') f(q) g(q)];
obs = 1.28;
err = obs-pred;
fprintf('%.3f  %6.3f\n',[pred;err])

%% 【02】 过首尾两点的直线
I = [1 2 3 4];
T = [22 29 38 52];
d = T-20;
m = (d(end)-d(1))/(I(end)-I(1));
b = d(1)-m*I(1);
v = m*I+b;
fprintf('%g  %g\n',m,b)
fprintf('%d  %2d  %2d  %2d\n',[I;d;v;d-v])
disp(sum((d-v).^2))

%% 【03】 四点的最小二乘直线
I = [1 2 3 4];
d = [2 9 18 32];
p = polyfit(I,d,1);
v = polyval(p,I);
r = d-v;
fprintf('%.1f  %.1f\n',p)
fprintf('%d  %2d  %4.1f  %4.1f\n',[I;d;v;r])
fprintf('%.2f\n',sum(r.^2))

%% 【04】 区间与阈值
I = [1 2 3 4];
d = [2 9 18 32];
p = polyfit(I,d,1);
q = [2.5 5];
fprintf('%.1f  %.2f\n',[q;polyval(p,q)])
edge = (20-p(2))/p(1);
gridI = 1:0.5:4;
k = find(polyval(p,gridI)>20,1);
fprintf('%.4f  %.1f\n',edge,gridI(k))

%% 【05】 缺项时的系数
x = [-1 0 2];
p = [2 0 -3 1];
a = polyval(p,x);
b = polyval([2 -3 1],x);
fprintf('%2d  %2d  %2d\n',[x;a;b])

%% 【06】 到达终点的时间
t = [0 1 2];
s = [18 16 10];
p = polyfit(t,s,2);
z = roots(p);
keep = imag(z)==0 & real(z)>=0 & real(z)<=4;
q = real(z(keep));
fprintf('%.0f  %.0f\n',sort(real(z)))
fprintf('%.2f  %d\n',q,abs(polyval(p,q))<1e-10)

%% 【07】 平方根和实立方根
x = [-8 0 4 8];
a = NaN(size(x));
ok = x>=0;
a(ok) = sqrt(x(ok));
b = nthroot(x,3);
fprintf('%2d  %5.2f  %5.2f\n',[x;a;b])
disp(isreal((-8).^(1/3)))

%% 【08】 距离翻倍
x = [1 2 4];
u = 12./x;
v = 12./x.^2;
fprintf('%d  %5.2f  %5.2f\n',[x;u;v])
disp([u(2)/u(1) v(2)/v(1)])

%% 【09】 只估计平方项系数
I = [1 2 3 4];
d = [2 9 18 32];
p = polyfit(I,d,1);
z = I.^2;
k = sum(z.*d)/sum(z.^2);
r1 = d-polyval(p,I);
r2 = d-k*z;
fprintf('%d  %d  %.6f\n',sum(z.*d),sum(z.^2),k)
fprintf('%.4f  %.4f\n',sum(r1.^2),sum(r2.^2))

%% 【10】 预留电流下的温升
I = [1 2 3 4];
d = [2 9 18 32];
p = polyfit(I,d,1);
z = I.^2;
k = sum(z.*d)/sum(z.^2);
q = 2.5;
pred = [polyval(p,q) k*q^2];
obs = 12.6;
fprintf('%.4f  %.4f\n',[pred;abs(obs-pred)])

%% 【11】 约分前后
x = [-2 -1 0 1];
num = x.^2+3*x+2;
den = x+1;
ok = den~=0;
y = NaN(size(x));
y(ok) = num(ok)./den(ok);
fprintf('%2d  %3g  %d\n',[x;y;x+2])

%% 【12】 根式在分母
x = [-3 -2 0 2 3];
z = 4-x.^2;
ok = z>0;
y = NaN(size(x));
y(ok) = 1./sqrt(z(ok));
fprintf('%2d  %d  %4g\n',[x;ok;y])

%% 【13】 信号的周期
t = [0 0.25 0.5 0.75 1];
w = 2*pi;
v = @(t) 2+0.5*sin(w*t);
fprintf('%.2f  %.2f  %.2f\n',[t;v(t);v(t+1)])
disp(max(abs(v(t+1)-v(t)))<1e-12)

%% 【14】 周期内的禁点
a = 0:60:360;
ok = mod(a,360)~=60 & mod(a,360)~=300;
y = NaN(size(a));
y(ok) = 1./(1-2*cosd(a(ok)));
fprintf('%3d  %5.2f\n',[a;y])

%% 【15】 正切与弧度
a = [0 45 90 135 180 270];
ok = mod(a-90,180)~=0;
y = NaN(size(a));
y(ok) = tand(a(ok));
fprintf('%3d  %3g\n',[a;y])
disp(isfinite(tan(pi/2)))

%% 【16】 变量在底数还是指数
x = [0 1 2 3 4];
a = x.^2;
b = 2.^x;
c = 0.5.^x;
fprintf('%d  %2d  %2d  %.4f\n',[x;a;b;c])

%% 【17】 指数与对数的对应
x = [0 0.5 1 2 4];
ok = x>0;
y = NaN(size(x));
y(ok) = log(x(ok))/log(2);
z = 2.^y;
fprintf('%3g  %3g  %3g\n',[x;y;z])

%% 【18】 R1 辨认函数
x = [-1 0 1 2];
fprintf('%2d  %2d  %2d  %4g\n', ...
    [x;x.^3;x.^4;3.^x])

%% 【19】 R2 读图与反比
x = [-2 -1 1 2];
fprintf('%2d  %5.2f  %5.2f\n', ...
    [x;1./x;1./x.^2])

%% 【20】 D1 先查原分母
x = [-2 0 2 4];
a = x+2;
ok = x~=2;
b = NaN(size(x));
b(ok) = (x(ok).^2-4)./(x(ok)-2);
fprintf('%2d  %2d  %3g\n',[x;a;b])

%% 【21】 P1 从两点到超限
t = [1 3];
y = [5 9];
m = diff(y)/diff(t);
b = y(1)-m*t(1);
q = 0:0.5:4;
v = m*q+b;
j = find(v>9,1);
fprintf('%g  %g\n',m,b)
fprintf('%.1f  %.1f\n',q(j),v(j))

%% 【22】 P2 线径与电阻
d = [0.5 1 2];
k = 80*d(1)^2;
r = k./d.^2;
fprintf('%.1f  %2g  %2g\n',[d;r;r.*d.^2])

%% 【23】 D2 残差的形状
x = [1 2 3];
y = [2;5;5];
p = polyfit(x(:),y,1);
wrong = y-polyval(p,x);
r = y-polyval(p,x(:));
disp(size(wrong))
disp(size(r))
fprintf('%.2f\n',sum(r.^2))

%% 【24】 P3 留出一笔再检验
x = [1 2 3];
y = [2 8 18];
p = polyfit(x,y,1);
z = x.^2;
k = sum(z.*y)/sum(z.^2);
r = [y-polyval(p,x);y-k*z];
q = 2.5;
pred = [polyval(p,q) k*q^2];
obs = 13.2;
fprintf('%.3f  %.3f  %.3f\n', ...
    [sum(r.^2,2) pred.' abs(obs-pred).'].')
