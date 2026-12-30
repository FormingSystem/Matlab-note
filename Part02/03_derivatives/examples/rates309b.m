%% 【01】 R17　沿相互垂直的直轨分离
t = [2.5 4];
x = 18*t;
y = 24*t;
s = hypot(x,y);
ds = (18*x+24*y)./s;
fprintf('  min    s_m   m/min\n')
fprintf('%5.1f %6.1f %7.2f\n',[t;s;ds])

%% 【02】 R18　墙上投影的高度
d = 15;
x = d-6;
dx = 1.2;
y = 1.8*d/x;
dy = -y*dx/x;
fprintf('x = %.1f m\n',x)
fprintf('y = %.1f m\n',y)
fprintf('dy/dt = %.3f m/s\n',dy)

%% 【03】 R19　错时出发的巡检员
t = 100;
lag = [40 0];
y = 1.5*(t+lag)+2*t;
s = hypot(180,y);
ds = y.*(1.5+2)./s;
fprintf('lag_s  gap_m      m/s\n')
fprintf('%5d %6.0f %8.5f\n',[lag;y;ds])

%% 【04】 R20　三个测距点与一辆车
a = 24;
x = a/2;
u = [a-x x];
du = [-6 6];
s = hypot(u,a);
ds = u.*du./s;
fprintf('C = %+.5f m/s\n',ds(1))
fprintf('D = %+.5f m/s\n',ds(2))
fprintf('B = %+.5f m/s\n',du(1))

%% 【05】 R21　底边也在变的三角形
A = 36;
h = 6;
dA = 1.8;
dh = 0.9;
b = 2*A/h;
byH = b*dh/2;
db = 2*(dA-byH)/h;
fprintf('b = %.2f cm\n',b)
fprintf('byH = %.2f cm^2/min\n',byH)
fprintf('db/dt = %.2f cm/min\n',db)

%% 【06】 R22　收绳与水平移动
x = 4;
s = hypot(x,3);
ds = -0.8;
dx = s*ds/x;
dt = 0.001;
pos = @(t) sqrt((s+ds*t).^2-3^2);
testV = (pos(dt)-pos(-dt))/(2*dt);
fprintf('rope = %.2f m\n',s)
fprintf('dx/dt = %.6f m/s\n',dx)
fprintf('check = %.6f m/s\n',testV)

%% 【07】 R23　同一竖线上错时释放
t = 2;
u = [t+2 t];
d = 4.9*u.^2;
v = 9.8*u;
s = d(1)-d(2);
ds = v(1)-v(2);
fprintf('fall = %.1f %.1f m\n',d)
fprintf('gap = %.1f m\n',s)
fprintf('rate = %.1f m/s\n',ds)

%% 【08】 R24　平行竖线上的两球间距
a = 78.4;
u = [4 2];
y = 4.9*(u(1)^2-u(2)^2);
dy = 9.8*(u(1)-u(2));
s = hypot(a,y);
ds = y*dy/s;
fprintf('vertical = %.1f m\n',y)
fprintf('distance = %.1f m\n',s)
fprintf('rate = %.2f m/s\n',ds)

%% 【09】 R25　从液面上升反推入流量
h = 2;
dh = 12/100;
outQ = 30000/100^3;
netQ = pi*h^2*dh/4;
inQ = netQ+outQ;
fprintf('net = %.6f m^3/min\n',netQ)
fprintf('out = %.6f m^3/min\n',outQ)
fprintf('in  = %.6f m^3/min\n',inQ)

%% 【10】 R26　沿正弦轨迹远离原点
x = 1;
dx = 3;
y = 2*sin(pi*x/3);
dy = (2*pi/3)*cos(pi*x/3)*dx;
s = hypot(x,y);
ds = (x*dx+y*dy)/s;
v = hypot(dx,dy);
fprintf('dy/dt = %.6f mm/s\n',dy)
fprintf('ds/dt = %.6f mm/s\n',ds)
fprintf('speed = %.6f mm/s\n',v)

%% 【11】 R27　梯形槽的水面宽度
len = 8;
b = 40/100;
k = (120-40)/80;
h = 30/100;
w = b+k*h;
dh = 0.28/(len*w);
fprintf('width = %.2f m\n',w)
fprintf('area = %.2f m^2\n',len*w)
fprintf('rise = %.2f cm/min\n',100*dh)

%% 【12】 R28　尖底水槽的上升速度
h = [40 20]/100;
w = (120/80)*h;
dh = 0.15./(5*w);
fprintf(' h_cm  w_cm  cm/min\n')
fprintf('%5.0f %5.0f %7.2f\n',100*[h;w;dh])

%% 【13】 R29　圆锥料堆的高度
h = 4;
k = [1.5/2 1.5];
r = k*h;
dh = 4.5./(pi*r.^2);
fprintf(' r_m      m/min\n')
fprintf('%4.1f %10.6f\n',[r;dh])

%% 【14】 R30　有两段斜坡的蓄水池
h = 1;
hFull = 2.5;
assert(0<h && h<2 && 2<hFull && hFull<3)
w = 4;
leftX = h*2/2;
rightX = h*6/2;
len = 4+leftX+rightX;
dh = 0.8/(w*len);
dhFull = 0.8/(w*13);
fprintf('length = %.1f m\n',len)
fprintf('area = %.1f m^2\n',w*len)
fprintf('h=%.5g m: %.6f m/min\n',h,dh)
fprintf('h=%.5g m: %.6f m/min\n',hFull,dhFull)

%% 【15】 R31　等边三角形标记的面积
a = 12;
da = 0.5;
h = sqrt(3)*a/2;
dh = sqrt(3)*da/2;
dA = sqrt(3)*a*da/2;
fromA = da*h/2;
fromH = a*dh/2;
fprintf('base = %.6f mm^2/s\n',fromA)
fprintf('high = %.6f mm^2/s\n',fromH)
fprintf('rate = %.6f mm^2/s\n',dA)

%% 【16】 R32　牵引线的仰角
h = 36;
s = 60;
dx = 2.5;
x = sqrt(s^2-h^2);
omega = -h*dx/(x^2+h^2);
fprintf('x = %.1f m\n',x)
fprintf('omega = %.6f rad/s\n',omega)
fprintf('omega = %.6f deg/s\n',rad2deg(omega))
