%% 【01】 X23 球面镜的近轴交点
h = [2 1 0.25 -1];
u = sqrt(16-h.^2);
dx = u.^2/8-1;
dy = -u.*h/8;
s = -h./dy;
xr = -u+s.*dx;
fprintf('     h        s       xR\n')
fprintf('%6.2f %8.4f %8.4f\n',[h;s;xr])

%% 【02】 X24 两个函数同时趋于零
h = [-0.01 -1e-5 1e-5 0.01];
df = sin(2*h)./h;
dg = expm1(3*h)./h;
q = df./dg;
fprintf('      h      df      dg       q\n')
fprintf('%7.0e %7.4f %7.4f %7.4f\n',[h;df;dg;q])

%% 【03】 X25 三个正弦值的二阶差分
a = pi/6;
h = [1e-2 1e-5 1e-8 1e-10];
b = a+2*h;
d = sin(a+4*h)-2*sin(b)+sin(a);
raw = d./h.^2;
alt = -4*sin(b).*(sin(h)./h).^2;
fprintf('     h        raw        alt\n')
fprintf('%6.0e %10.3e %10.6f\n',[h;raw;alt])

%% 【04】 X26 三次曲线上的中点切线
a = [-2 -2 2];
b = [2 5 5];
c = [5 2 -2];
u = (a+b)/2;
p = [1 -5 -4 20];
y = polyval(p,u);
m = polyval(polyder(p),u);
yc = y+m.*(c-u);
fprintf('   u       m    c    yc\n')
fprintf('%4.1f %7.2f %4d %5.1f\n',[u;m;c;yc])

%% 【05】 X27 指数与根式恰有一个交点
kc = sqrt(6*exp(1));
k = kc*[0.99;1;1.01];
x = [1/12 1/6 1/3];
r = exp(3*x)-k.*sqrt(x);
fprintf('     k    left  center   right\n')
fprintf('%6.3f %7.4f %7.4f %7.4f\n',[k r].')

%% 【06】 X28 由全域不等式确定底数
b = [2;2.1];
x = [-1 -0.01 0 1];
gap = exp(b*x)-(1+2*x);
fprintf('     x     lnA=2   lnA=2.1\n')
fprintf('%6.2f %9.6f %9.6f\n',[x;gap])

%% 【07】 X29 反正切复合式的导数
a = 5/4;
p = sqrt(a^2-1);
b = a+p;
f = @(x) (x-atan(sin(2*x)./(b+cos(2*x))))/p;
x = [0 pi/4 pi/2];
h = 1e-5;
d = (f(x+h)-f(x-h))/(2*h);
g = 1./(a+cos(2*x));
fprintf(' x_rad      diff   formula\n')
fprintf('%6.3f %9.6f %9.6f\n',[x;d;g])

%% 【08】 X30 椭圆外两切线的斜率积
X = [sqrt(20) 3 5 4];
Y = [2 5 3 0];
A = X.^2-25;
C = Y.^2-9;
D = 4*(9*X.^2+25*Y.^2-225);
ok = (A~=0) & (D>0);
prodM = NaN(size(X));
prodM(ok) = C(ok)./A(ok);
fprintf('     X   Y   ok   product\n')
fprintf('%6.3f %3d %4d %9.4f\n',[X;Y;ok;prodM])

%% 【09】 X31 四次曲线的双切线
x = [-2 0 2];
y = (x.^2-4).^2+3*x-5;
m = 4*x.*(x.^2-4)+3;
b = y-m.*x;
fprintf('   x     y     m     b\n')
fprintf('%4d %5d %5d %5d\n',[x;y;m;b])

%% 【10】 X32 三条法线交于一点
X = 0;
Y = 9/4;
p = [8 0 (1-4*Y) -X];
t = sort(roots(p));
y = 2*t.^2;
err = X-t+4*t.*(Y-y);
fprintf('    t     y   residual\n')
fprintf('%5.1f %5.1f %10.2e\n',[t y err].')
fprintf('sum = %.3g\n',sum(t))

%% 【11】 X33 格点圆与平行直线
c = [0 1/8 -1/8 1/4];
k = round(-4*c);
m = -k;
n = -k;
d = abs(3*m-4*n+4*c)/5;
hit = d<=0.099;
fprintf('      c    k      d   hit\n')
fprintf('%7.3f %4d %6.3f %5d\n',[c;k;d;hit])

%% 【12】 X34 圆锥刚没入时水位的两侧速度
h = [6 11.9 12];
A = h.^2/4;
up = 2*A./(100-A);
wrong = 2*A/100;
after = 0;
fprintf(' h_cm   up_cm/s  wrong_cm/s\n')
fprintf('%5.1f %9.5f %11.5f\n',[h;up;wrong])
fprintf('after = %.3f cm/s\n',after)

%% 【13】 X35 由液面下降速度反推补液量
h = [8 4];
r = h/2;
S = pi*r.*hypot(h,r);
qin = 3;
dh = -0.25;
net = pi*r(1)^2*dh;
k = (qin-net)/S(1);
holdQ = k*S;
fprintf(' h_cm    S_cm2  Q_cm3/min\n')
fprintf('%5.1f %8.3f %10.4f\n',[h;S;holdQ])
