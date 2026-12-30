%% 【01】 充气球在两个时刻的半径
t = [0.1 1];
r = @(s) nthroot(1000+60*s,3);
L = @(s) 10+0.2*s;
est = L(t);
ref = r(t);
fprintf('s     L_cm   r_cm    err_cm\n')
fprintf('%.1f %.4f %.6f %+.6f\n', ...
    [t;est;ref;est-ref])

%% 【02】 由根号内的数反查输入
u = [8.7 9.6];
x = u-5;
a = 4;
f = @(x) sqrt(x+5);
m = 1/(2*f(a));
L = @(x) f(a)+m.*(x-a);
fprintf(' x     u      L       f\n')
fprintf('%3.1f  %3.1f %.6f %.6f\n',[x;u;L(x);f(x)])

%% 【03】 在基点两旁检验近似
x = [-5 0 3.7 4 4.6 11];
u = sqrt(x+5);
est = 3+(x-4)/6;
err = est-u;
test = (u-3).^2/6;
fprintf('  x      f       err     check\n')
fprintf('%4.1f %6.3f %.2e %.2e\n',[x;u;err;test])

%% 【04】 换基点时重建句柄
f = @(x) sqrt(x+5);
a = 4;
L = @(x) f(a)+(x-a)/(2*f(a));
a = 11;
M = @(x) f(a)+(x-a)/(2*f(a));
fprintf('old = %.6f\n',L(a))
fprintf('new = %.6f\n',M(a))
fprintf('ref = %.6f\n',f(a))

%% 【05】 为两种误差限分别求左右边界
e = @(x) 3+(x-4)/6-sqrt(x+5);
tol = [0.375 0.09375];
fprintf('  tol      lo       hi\n')
for b = tol
    g = @(x) e(x)-b;
    lo = fzero(g,[-5 4]);
    hi = fzero(g,[4 20]);
    fprintf('%.5f %8.5f %8.5f\n',b,lo,hi)
end

%% 【06】 从整点和边界读取合格标记
x = [0 1 9 10 0.0625 9.0625];
e = abs(3+(x-4)/6-sqrt(x+5));
b = 0.09375;
fprintf('  x       err      <  <=\n')
fprintf('%7.4f %.6f  %d   %d\n',[x;e;e<b;e<=b])

%% 【07】 单摆摆角的单位
d = 5;
t = deg2rad(d);
fprintf('rad      %+.7f\n',t)
fprintf('sin(rad) %+.7f\n',sin(t))
fprintf('sin(raw) %+.7f\n',sin(d))
fprintf('sind     %+.7f\n',sind(d))

%% 【08】 近轴光线的两个投影
d = [-5 0 5 20];
t = deg2rad(d);
s = 100;
side = s*(t-sin(t));
along = s*(1-cos(t));
fprintf('deg   side_mm  axial_mm\n')
fprintf('%3d  %+8.5f  %8.5f\n',[d;side;along])

%% 【09】 三次函数的实际增量与微分
a = 1;
dx = [0.5 0.05 -0.2 0];
f = @(x) x.^3-x+1;
change = f(a+dx)-f(a);
dy = (3*a^2-1)*dx;
gap = dy-change;
fprintf('  dx     delta     dy     gap\n')
fprintf('%+.2f %+.6f %+.2f %+.6f\n', ...
    [dx;change;dy;gap])

%% 【10】 输入重合与非零的微分
a = 1;
dx = eps(a)/4;
f = @(x) x.^3-x+1;
z = a+dx;
fprintf('actual dx = %.4g\n',z-a)
fprintf('delta     = %.4g\n',f(z)-f(a))
fprintf('dy        = %.4g\n',2*dx)

%% 【11】 由微分恢复根式近似值
a = 4;
dx = 0.6;
y = sqrt(a+5);
dy = dx/(2*y);
fprintf('dy       = %.6f\n',dy)
fprintf('estimate = %.6f\n',y+dy)
fprintf('direct   = %.6f\n',sqrt(a+dx+5))

%% 【12】 球体积的误差估计
r = 10;
dr = [-0.1 0.1];
V = @(x) 4*pi*x.^3/3;
dV = 4*pi*r^2*dr;
change = V(r+dr)-V(r);
pct = 100*max(abs(dV))/V(r);
fprintf('dr_cm   dV_cm3   delta_cm3\n')
fprintf('%+.1f  %+9.4f  %+9.4f\n',[dr;dV;change])
fprintf('estimate = %.3f %%\n',pct)

%% 【13】 传感器在零斜率处的盲点
u = 2;
du = [-0.02 0.02];
h = @(v) 50+100*(v-2).^2;
dh = 200*(u-2)*du;
change = h(u+du)-h(u);
fprintf('dU_V   dh_mm   delta_mm\n')
fprintf('%+.2f  %+.3f  %+.3f\n',[du;dh;change])

%% 【14】 T1　电阻耗散功率的误差
R = 10;
U = 2;
b = 0.02;
P = @(v) v.^2/R;
est = 2*U*b/R;
delta = P(U+[-b b])-P(U);
fprintf('nominal  %.5f W\n',P(U))
fprintf('estimate %.5f W\n',est)
fprintf('percent  %.3f %%\n',100*est/P(U))
fprintf('ends  %+.5f %+.5f W\n',delta)
fprintf('covers both = %d\n',max(abs(delta))<=est)

%% 【15】 T2　负载电流的近似区间
I = @(R) 12./R;
L = @(R) 2-(R-6)/3;
g = @(R) abs(I(R)-L(R))-0.02;
lo = fzero(g,[3 6]);
hi = fzero(g,[6 9]);
z = [lo hi];
ref = 6.03+[-1 1]*sqrt(0.3609);
fprintf(' root_ohm algebra  res_A\n')
fprintf('%.6f %.6f %+.1e\n',[z;ref;g(z)])
