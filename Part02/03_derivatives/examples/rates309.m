%% 【01】 球的直径与半径变化率
D = 20;
dV = 80*pi;
r = D/2;
area = 4*pi*r^2;
dr = dV/area;
fprintf('r = %.1f cm\n',r)
fprintf('dV/dr = %.4f cm^2\n',area)
fprintf('dr/dt = %.4f cm/s\n',dr)

%% 【02】 直径加倍后的两笔读数
D = [20 40];
q = 80*pi;
r = D/2;
dr = q./(4*pi*r.^2);
bad = q./(4*pi*D.^2);
fprintf('D_cm  dr_cm/s  bad_cm/s\n')
fprintf('%4d %8.4f %9.4f\n',[D;dr;bad])

%% 【03】 用体积反求邻近时刻的半径
r0 = 10;
q = 80*pi;
V0 = (4*pi/3)*r0^3;
dt = [1 0.1 0.01];
r1 = (3*(V0+q*dt)/(4*pi)).^(1/3);
avg = (r1-r0)./dt;
dr = q/(4*pi*r0^2);
fprintf('dt_s  avg_cm/s  err_cm/s\n')
a = [dt;avg;avg-dr];
fprintf('%4.2f %9.6f %+10.3e\n',a)

%% 【04】 从梯脚速度求梯顶速度
L = 10;
x = 6;
dx = 0.4;
y = sqrt(L^2-x^2);
dy = -x*dx/y;
fprintf('y = %.2f m\n',y)
fprintf('dy/dt = %+.2f m/s\n',dy)
fprintf('speed = %.2f m/s\n',abs(dy))

%% 【05】 哪些位置能用除法
L = 10;
x = [6 10 11];
dx = 0.4;
valid = (x>=0) & (x<=L);
y = NaN(size(x));
y(valid) = sqrt(L^2-x(valid).^2);
ok = valid & (y>0);
dy = NaN(size(x));
dy(ok) = -dx*x(ok)./y(ok);
fprintf('x_m  valid   y_m   dy_m/s\n')
a = [x;valid;y;dy];
fprintf('%3d %6d %5.1f %+8.2f\n',a)

%% 【06】 按帧配对与错配
x = [6 8];
y = [8 6];
dx = [0.4 -0.3];
dy = -x.*dx./y;
bad = -x.*dx([2 1])./y;
err = x.*dx+y.*bad;
fprintf('id  dy_m/s  bad_m/s  err_m2/s\n')
a = [1:2;dy;bad;err];
fprintf('%2d %+7.3f %+8.3f %+9.3f\n',a)

%% 【07】 倒圆锥的水面半径与水深
R = 3;
H = 6;
h = 2;
q = pi/10;
r = (R/H)*h;
dh = q/(pi*r^2);
bad = q/(pi*r^2/3);
fprintf('r = %.2f m\n',r)
fprintf('dh/dt = %.3f m/min\n',dh)
fprintf('fixed r = %.3f m/min\n',bad)

%% 【08】 扣除排水量再换算液位
h = [2 2 4];
qin = pi*[0.15 0.05 0.15];
qout = pi*[0.05 0.15 0.05];
net = qin-qout;
r = h/2;
dh = net./(pi*r.^2);
fprintf('h_m  net_m3/min  dh_m/min\n')
a = [h;net;dh];
fprintf('%3d %+11.5f %+9.4f\n',a)

%% 【09】 从两个方向的速度求距离变化率
x = 3;
y = -4;
dx = -2;
dy = 2;
s = hypot(x,y);
ds = (x*dx+y*dy)/s;
fprintf('s = %.2f m\n',s)
fprintf('ds/dt = %+.2f m/s\n',ds)
fprintf('relative = %.4f m/s\n',hypot(dx,dy))

%% 【10】 距离为零时的左右差商
t = [-1 -0.1 0.1 1];
s1 = abs(t);
s2 = t.^2;
d1 = s1./t;
d2 = s2./t;
fprintf('t_s   d1_m/s   d2_m/s\n')
fprintf('%4.1f %+8.2f %+8.2f\n',[t;d1;d2])

%% 【11】 由直线速度求跟踪角速度
a = 4;
x = 3;
dx = 1.5;
theta = atan(x/a);
w = a*dx/(a^2+x^2);
turns = 60*w/(2*pi);
fprintf('angle = %.3f deg\n',rad2deg(theta))
fprintf('rate = %.4f rad/s\n',w)
fprintf('rpm = %.5f\n',turns)

%% 【12】 反求直线速度
a = 4;
x = [3 6];
w = 0.24;
theta = atan(x/a);
dx = a*w./cos(theta).^2;
back = a*dx./(a^2+x.^2);
fprintf('x_m  dx_m/s  rate_rad/s\n')
fprintf('%3d %7.3f %11.4f\n',[x;dx;back])

%% 【13】 T1　从四帧斜距求水平距离变化率
s = [5 3 2.9 5];
ds = [-0.8 0 0 0.8];
a = 3;
valid = s>=a;
x = NaN(size(s));
x(valid) = sqrt(s(valid).^2-a^2);
ok = valid & (x>0);
dx = NaN(size(s));
dx(ok) = s(ok).*ds(ok)./x(ok);
fprintf('id valid ok  dx_m/s\n')
z = [1:4;valid;ok;dx];
fprintf('%2d %5d %2d %+7.2f\n',z)

%% 【14】 T2　同一高度的两次经过
r = @(t) 2+0.1*t;
V = @(t) pi*(20+4*t);
h = @(t) V(t)./(pi*r(t).^2);
f = @(t) h(t)-6.5;
t = [fzero(f,[0 10]) fzero(f,[10 20])];
dh = 4./r(t).^2-0.2*h(t)./r(t);
fprintf('t_s      h_cm    dh_cm/s\n')
z = [t;h(t);dh];
fprintf('%8.5f %7.4f %+10.6f\n',z)
