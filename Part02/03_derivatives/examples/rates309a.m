%% 【01】 R01　立方体的棱长和体积
x = 10;
dx = 0.6;
dt = 1;
dV = 3*x^2*dx;
x1 = x+dx*dt;
gain = x1^3-x^3;
fprintf('dV/dt = %.3f mm^3/s\n',dV)
fprintf('gain = %.3f mm^3\n',gain)

%% 【02】 R02　圆形光斑的面积增长率
r = [6 12];
dr = 0.5;
dA = 2*pi*r*dr;
fprintf('r_mm   dA_mm^2/s\n')
fprintf('%4.0f   %9.4f\n',[r;dA])
fprintf('ratio = %.1f\n',dA(2)/dA(1))

%% 【03】 R03　从正方形面积反查边长
A = 81;
dx = 0.25;
x = sqrt(A);
dA = 2*x*dx;
fprintf('x = %.1f mm\n',x)
fprintf('back = %.1f mm^2\n',x^2)
fprintf('dA/dt = %.2f mm^2/s\n',dA)
fprintf('wrong = %.2f\n',2*A*dx)

%% 【04】 R04　由直径读数求球体积变化率
D = 24;
dr = 0.5;
r = D/2;
dD = 2*dr;
v1 = 4*pi*r^2*dr;
v2 = pi/2*D^2*dD;
fprintf('via r = %.4f mm^3/s\n',v1)
fprintf('via D = %.4f mm^3/s\n',v2)
fprintf('wrong = %.4f\n',4*pi*D^2*dr)

%% 【05】 R05　球面面积怎样随半径改变
r = 6;
dr = 0.2;
S = 4*pi*r^2;
dS = 8*pi*r*dr;
fprintf('dS/dt = %.4f cm^2/min\n',dS)
fprintf('area = %.6f /min\n',dS/S)
fprintf('radius = %.6f /min\n',dr/r)

%% 【06】 R06　矩形两个方向同时伸长
a = 30;
b = 12;
da = 0.8;
db = 0.25;
p = da*b;
q = a*db;
dA = p+q;
fprintf('length = %.2f mm^2/s\n',p)
fprintf('width  = %.2f mm^2/s\n',q)
fprintf('total  = %.2f mm^2/s\n',dA)

%% 【07】 R07　圆柱水箱的流量与液位
r = 0.4;
q = 24/1000;
areaM2 = pi*r^2;
dh = q/areaM2;
fprintf('rise = %.6f m/min\n',dh)
fprintf('rise = %.3f mm/min\n',1000*dh)
fprintf('back = %.2f L/min\n',1000*areaM2*dh)

%% 【08】 R08　三角形两边与夹角同时变化
a = 4;
b = 6;
th = pi/3;
w = 0.1;
da = [0 0 0.4];
db = [0 0.2 0.2];
u = (da*b+a*db)*sin(th)/2;
v = a*b*cos(th)*w/2;
dA = u+v;
fprintf('angle = %.6f cm^2/min\n',v)
fprintf('   rods      total\n')
fprintf('%8.6f  %8.6f\n',[u;dA])

%% 【09】 R09　在椭圆两侧反求坐标速度
x1 = 3;  y1 = 2; dy1 = 1;
x2 = -3; y2 = 2; dx2 = 3;
dx1 = -9*y1*dy1/(4*x1);
dy2 = -4*x2*dx2/(9*y2);
x = [x1 x2];
y = [y1 y2];
fprintf('curve = %.0f %.0f\n',4*x.^2+9*y.^2)
fprintf('dx1 = %+.2f cm/s\n',dx1)
fprintf('dy2 = %+.2f cm/s\n',dy2)

%% 【10】 R10　球面上缺失的速度分量
x = 2; y = 3; z = 6;
dx = 4; dy = 2;
dz = -(x*dx+y*dy)/z;
okSum = x*dx+y*dy+z*dz;
badSum = x*dx+y*dy+z*abs(dz);
fprintf('dz = %+.6f mm/s\n',dz)
fprintf('signed = %.2f mm^2/s\n',okSum)
fprintf('using abs = %.2f mm^2/s\n',badSum)

%% 【11】 R11　随高度改变的引力
R = 6400;
W0 = 810;
h = 800;
dh = 2000/1000;
W = W0*(R/(R+h))^2;
dW = -2*W*dh/(R+h);
alt = -2*W0*R^2*dh/(R+h)^3;
fprintf('W = %.2f N\n',W)
fprintf('dW = %+.6f N/s\n',dW)
fprintf('alt = %+.6f N/s\n',alt)

%% 【12】 R12　双曲线上的横向速度
x = 6; y = 3;
dy = -0.5;
dx = -x*dy/y;
alt = -18*dy/y^2;
fprintf('xy = %.1f cm^2\n',x*y)
fprintf('dx = %+.2f cm/s\n',dx)
fprintf('alt = %+.2f cm/s\n',alt)

%% 【13】 R13　雷达站测得的斜距
h = 3;
s = 5;
dx = 450;
x = sqrt(s^2-h^2);
ds = x*dx/s;
fprintf('x = %.1f km\n',x)
fprintf('after  = %+.1f km/h\n',ds)
fprintf('before = %+.1f km/h\n',x*(-dx)/s)

%% 【14】 R14　从表面积减少反求直径
D = 12;
dS = -6*pi;
dD = dS/(2*pi*D);
r = D/2;
dr = dS/(8*pi*r);
fprintf('dD = %+.3f mm/min\n',dD)
fprintf('speed = %.3f mm/min\n',abs(dD))
fprintf('dr = %+.3f mm/min\n',dr)

%% 【15】 R15　影长与影尖位置
H = 4.8; h = 1.2;
x = 6; dx = 0.9;
s = H*x/(H-h);
ell = s-x;
ds = H*dx/(H-h);
dell = ds-dx;
fprintf('tip = %.2f m\n',s)
fprintf('shadow = %.2f m\n',ell)
fprintf('tip rate = %.2f m/s\n',ds)
fprintf('growth = %.2f m/s\n',dell)

%% 【16】 R16　把两船位置换到同一时刻
t = 12-10;
dx = -18; dy = 16;
x = 60+dx*t;
y = dy*t;
s = hypot(x,y);
p = x*dx/s;
q = y*dy/s;
ds = p+q;
fprintf('x y s = %.0f %.0f %.0f km\n',x,y,s)
fprintf('east  = %+.1f km/h\n',p)
fprintf('north = %+.1f km/h\n',q)
fprintf('total = %+.1f km/h\n',ds)
