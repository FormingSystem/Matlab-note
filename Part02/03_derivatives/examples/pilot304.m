%% 【01】 把四个条件排成四行
A = [0 0 0 1; 0 0 1 0; ...
     1 1 1 1; 3 2 1 0];
b = [0;0;1;0];
c = A\b;
p = c.';
fprintf('rank = %d\n',rank(A))
fprintf('p = [%g %g %g %g]\n',p)
fprintf('residual = %g\n',max(abs(A*c-b)))

%% 【02】 按剩余距离验高度和切线
h = 6; L = 60;
x = [60 45 30 15 0];
r = x/L;
p = [-2 3 0 0];
y = h*polyval(p,r);
m = (h/L)*polyval(polyder(p),r);
fprintf(' x     r       y       m\n')
fprintf('%2d %5.2f %7.4f %7.4f\n', ...
    [x;r;y;m])

%% 【03】 时间增加，剩余距离减小
h = 6; L = 60; v = 360;
t = (0:2.5:10)/60;
x = L-v*t;
r = x/L;
w = -6*h*v/L*r.*(1-r);
a = 6*h*v^2/L^2*(1-2*r);
fprintf(' min    x       w      a\n')
fprintf('%4.1f %4.0f %7.2f %6.0f\n', ...
    [60*t;x;w;a])

%% 【04】 加密采样能否取得端点峰值
h = 6; L = 60; v = 360;
n = [4 8 16];
K = 6*h*v^2/L^2;
t = (L/v)./n;
r = 1-v*t/L;
a = K*(1-2*r);
fprintf(' n  min   inner   peak\n')
fprintf('%2d %5.3f %6.1f %6.1f\n', ...
    [n;60*t;abs(a);K*ones(size(n))])

%% 【05】 连续下界与整公里候选
h = 11000/1000; v = 480; k = 1385;
Lmin = v*sqrt(6*h/k);
L = [floor(Lmin) round(Lmin,2) ceil(Lmin)];
a = 6*h*v^2./L.^2;
fprintf('limit = %.9f km\n',Lmin)
fprintf('  km      peak    ok\n')
fprintf('%6.2f %9.3f %3d\n',[L;a;a<=k])

%% 【06】 米与秒的独立验算
H = 11000;
V = 480*1000/3600;
K = 1385*1000/3600^2;
T = sqrt(6*H/K);
D = V*T;
fprintf('K = %.8f m/s^2\n',K)
fprintf('T = %.6f s\n',T)
fprintf('D = %.6f km\n',D/1000)

%% 【07】 换一组参数重做判定
h = 6; v = 360; k = 1800;
Lmin = v*sqrt(6*h/k);
L = [floor(Lmin) ceil(Lmin) 60];
a = 6*h*v^2./L.^2;
fprintf('limit = %.6f km\n',Lmin)
fprintf('km      peak   ok\n')
fprintf('%2d %9.3f %3d\n',[L;a;a<=k])

%% 【08】 从飞行时刻反查图上位置
h = 11; v = 480; k = 1385;
L = v*sqrt(6*h/k);
s = (0:4)/4;
t = (L/v)*s;
x = L*(1-s);
y = h*(1-3*s.^2+2*s.^3);
fprintf(' min     x      y\n')
fprintf('%6.3f %7.3f %7.4f\n', ...
    [60*t;x;y])

%% 【09】 同一点的两次变速通过
h = 6; L = 60;
r = 0.5;
dx = -360;
ddx = [0 240];
m = 6*h/L*r*(1-r);
q = 6*h/L^2*(1-2*r);
a = q*dx^2 + m*ddx;
fprintf('slope = %.2f\n',m)
fprintf('ddx = %3d   a = %2g\n',[ddx;a])

%% 【10】 两组数据共用一档
h = [4;8]; v = [360;300]; k = 1200;
L = 50:5:80;
a = 6*h.*v.^2./L.^2;
ok = a<=k;
use = all(ok,1);
j = find(use,1);
first = false(size(L));
if ~isempty(j)
    first(j) = true;
end
fprintf('%2d: %4.0f %4.0f  %d %d %d %d\n', ...
    [L;a;ok;use;first])

%% 【11】 从五个高度求三个二阶差分
h = 6; L = 48; v = 360; k = 1800;
t = (0:2:8)/60;
dt = 2/60;
r = 1-v*t/L;
y = h*r.^2.*(3-2*r);
a = diff(y,2)/dt^2;
peak = 6*h*v^2/L^2;
fprintf('min %d  a %8.1f\n', ...
    [60*t(2:end-1);a])
fprintf('inner %d  full %d\n', ...
    max(abs(a))<=k,peak<=k)
fprintf('peak = %.1f\n',peak)
