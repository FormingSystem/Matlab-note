%% 【01】 三个电阻值和一个越界值
V = @(R) 5*R./(1000+R);
R = [0 1500 2000 4000];
v = V(R);
allowed = R>=0 & R<=2000;
fprintf('%4d  %.4f  %d\n',[R;v;allowed])
disp(V(-1000))

%% 【02】 行、列输入与返回的形状
f = @(x) x.^2;
bad = @(x) x^2;
x = [0 1 2];
fprintf('%d  %d\n',bad(2),f(2))
try
    bad(x);
catch err
    fprintf('%d\n',~isempty(err.identifier))
end
disp(f(x))
disp(size(f(x.')))
c = @(x) 3*ones(size(x));
disp(c(x))

%% 【03】 在同一横坐标处比较两种高度
f = @(x) x.^2;
for step = [1 0.5]
    x = 0:step:2;
    y = f(x);
    straight = interp1(x,y,0.5,'linear');
    fprintf('%3.1f  %.2f  %.2f\n', ...
        step,straight,f(0.5))
end

%% 【04】 先选取实数输入再求值
x = [-1 0 1 2 3];
ok = x>=0 & x~=2;
y = nan(size(x));
y(ok) = sqrt(x(ok))./(x(ok)-2);
fprintf('%2d  %d  %7.3f\n',[x;ok;y])
disp(isreal(sqrt(-1)))

%% 【05】 乘零能否挡住无效值
x = [-1 0 1 exp(1)];
valid = x>0;
bad = (x>0).*log(x);
y = nan(size(x));
y(valid) = log(x(valid));
disp(isreal(log(-1)))
disp(log(0))
disp(isnan(bad(2)))
disp(y)

%% 【06】 删点以后谁和谁相邻
x = -1:3;
f = @(x) (x.^2-1)./(x-1);
y = f(x);
keep = isfinite(y);
disp(y)
disp(x(keep))
disp(interp1(x(keep),y(keep),1))
disp(isnan(f(1)))

%% 【07】 把原点和另一个点一起搬过去
f = @(x) sqrt(x);
g = @(x) 2*f((x-3)/4)+1;
s = [0 1 4];
x = 3+4*s;
disp([s.' f(s).' x.' g(x).'])
disp(g(7)==2*f(1)+1)

%% 【08】 把横向系数改成负数
f = @(s) sqrt(s);
g = @(x) 2*f((x-3)/(-4))+1;
x = [-13 -1 3 7];
ok = x<=3;
y = nan(size(x));
y(ok) = g(x(ok));
disp([x.' ok.' y.'])

%% 【09】 指数与对数的底
x = [-1 0 1];
y = exp(x);
disp(y)
disp(log(y))
disp([log(100) log10(100)])
disp(log(8)/log(2))

%% 【10】 反求时保留哪一支
f = @(x) x.^2;
g = @(y) sqrt(y);
x = [-2 0 2];
disp([x.' f(x).' g(f(x)).'])
y = [0 1 4];
disp(f(g(y)))
disp([g(4) 1/f(4)])

%% 【11】 由电压反求记录时段内的时刻
u0 = 4;
tau = 2;
stop = 4;
V = @(t) u0*exp(-t/tau);
u = [0 V(stop) 2 u0 5];
ok = u>=V(stop) & u<=u0;
t = nan(size(u));
t(ok) = -tau*log(u(ok)/u0);
t(u==u0) = 0;
fprintf('%.4f  %d  %.4f\n',[u;ok;t])
disp(all(abs(V(t(ok))-u(ok))<=1e-12))

%% 【12】 R1 区间与视窗
fig = figure('Visible','off');
ax = axes(fig);
f = @(x) x.^2;
h = fplot(ax,f,[-2 3]);
xlim(ax,[0 1])
disp(h.XRange)
disp(xlim(ax))
disp(f(4))
delete(fig)

%% 【13】 D1 稀疏点漏峰
f = @(x) sinpi(x).^2;
x = 0:2;
y = f(x);
z = [0.5 1.5];
disp(y)
disp(interp1(x,y,z))
disp(f(z))

%% 【14】 P1 筛选根式与对数
x = [-1 0 1 2 3 4];
ok = x>=0 & x<3;
y = nan(size(x));
y(ok) = sqrt(x(ok))+log(3-x(ok));
fprintf('%2d  %d  %7.4f\n',[x;ok;y])

%% 【15】 R2 变换后的坐标
f = @(s) sqrt(s);
g = @(x) 3-f((2-x)/2);
s = [0 1 4];
x = 2-2*s;
disp([s.' f(s).' x.' g(x).'])
disp(isreal(g(3)))

%% 【16】 D2 反函数的分支
f = @(x) (x-1).^2;
x = [-1 0 1];
y = f(x);
bad = 1+sqrt(y);
good = 1-sqrt(y);
disp([x.' y.' bad.' good.'])
disp(isequal(f(bad),y))
disp(isequal(good,x))

%% 【17】 P2 由电压反求时刻
V = @(t) 6*exp(-t/3);
u = [6 3 V(6) 0.5 0];
ok = u>=V(6) & u<=V(0);
t = nan(size(u));
t(ok) = -3*log(u(ok)/6);
t(u==6) = 0;
fprintf('%.4f  %d  %.4f\n',[u;ok;t])
disp(all(abs(V(t(ok))-u(ok))<=1e-12))
