%% 【01】 R33　移动平台间的斜距
t = [0 3];
x = 4*t;
y = 3*t;
s = sqrt(x.^2+y.^2+20^2);
ds = (4*x+3*y)./s;
fprintf(' t_s   dist_m   rate_m/s\n')
fprintf('%4d %8.2f %10.3f\n',[t;s;ds])

%% 【02】 R34　指针扫过的面积
r = [3 6];
omega = 2*pi/60;
dA = 0.5*r.^2*omega;
fprintf(' r_cm   cm^2/min\n')
fprintf('%5d %10.6f\n',[r;dA])
fprintf('ratio = %.1f\n',dA(2)/dA(1))

%% 【03】 R35　梯子与地面的夹角
L = 10;
x = 6;
dx = 0.4;
y = sqrt(L^2-x^2);
w = -dx/y;
fprintf('height = %.1f m\n',y)
fprintf('rate = %.5f rad/s\n',w)
fprintf('rate = %.5f deg/s\n',w*180/pi)

%% 【04】 R36　梯顶接近地面时
y = [8 2 0.2 0.02];
x = sqrt(100-y.^2);
dy = -0.4*x./y;
fprintf('   y_m       x_m       dy_m/s\n')
fprintf('%6.2f %10.6f %12.5f\n',[y;x;dy])

%% 【05】 R37　恒温下的体积收缩
P = 120;
V = 450;
dP = 12;
dV = -V*dP/P;
fprintf('dV = %.2f cm^3/min\n',dV)
fprintf('dP/P = %.3f /min\n',dP/P)
fprintf('dV/V = %.3f /min\n',dV/V)

%% 【06】 R38　半盆水有多深
a = 20;
q = 1.2*1000;
vol = @(z) pi*(a*z.^2-z.^3/3);
target = vol(a)/2;
h = fzero(@(z) vol(z)-target,[0 a]);
z = [h a/2];
frac = vol(z)/vol(a);
dh = q./(pi*z.*(2*a-z));
fprintf('  h_cm    frac    cm/min\n')
fprintf('%7.3f %7.4f %9.5f\n',[z;frac;dh])

%% 【07】 R39　并联电阻的温漂
R1 = 100;
R2 = 300;
R = 1/(1/R1+1/R2);
d1 = [0.8 0.4];
d2 = [0.4 0.8];
dR = (R/R1)^2*d1+(R/R2)^2*d2;
fprintf('R = %.2f ohm\n',R)
fprintf(' d1      d2    dR (ohm/s)\n')
fprintf('%4.1f %7.1f %9.4f\n',[d1;d2;dR])

%% 【08】 R40　绝热膨胀的体积变化率
P = 90;
V = 700;
dP = -9;
k = [1.4 1];
dV = -(dP/P)*V./k;
fprintf('   k   cm^3/min\n')
fprintf('%4.1f %10.3f\n',[k;dV])

%% 【09】 R41　两条斜交的导轨
t = [12 6];
x = 3*t;
y = 5*t;
c = cosd(60);
s = sqrt(x.^2+y.^2-2*c*x.*y);
ds = (3*x+5*y-(3*y+5*x)*c)./s;
fprintf('  t_s   gap_cm     cm/s\n')
fprintf('%5d %8.3f %8.4f\n',[t;s;ds])

%% 【10】 R42　从长度推算质量变化
L = 16;
dL = (18-10)/8;
W = 0.2*L^2.5;
B = 0.01*W^0.7;
dW = 0.2*2.5*L^1.5*dL;
dB = 0.01*0.7*W^(-0.3)*dW;
fprintf('W = %.3f g\n',W)
fprintf('B = %.6f g\n',B)
fprintf('dW = %.4f g/year\n',dW)
fprintf('dB = %.7f g/year\n',dB)

%% 【11】 R43　铰臂端点间距
a = 5;
b = 12;
theta = pi/2;
w = 3*pi/180;
s = sqrt(a^2+b^2-2*a*b*cos(theta));
ds = a*b*sin(theta)*w/s;
fprintf('gap = %.4f cm\n',s)
fprintf('omega = %.6f rad/s\n',w)
fprintf('rate = %.6f cm/s\n',ds)

%% 【12】 R44　同一根绳上的两滑块
h = 120;
x = 50;
dx = 3.9;
a = sqrt(h^2+x^2);
b = 280-a;
y = sqrt(b^2-h^2);
da = x*dx/a;
dy = -b*da/y;
fprintf('AP, PB = %.0f %.0f cm\n',a,b)
fprintf('QB = %.0f cm\n',y)
fprintf('AP rate = %.2f cm/s\n',da)
fprintf('QB rate = %.2f cm/s\n',dy)

%% 【13】 R45　相机的测距与仰角
a = 24;
h = 18;
dh = 5;
s = sqrt(a^2+h^2);
ds = h*dh/s;
w = a*dh/s^2;
fprintf('range = %.2f m\n',s)
fprintf('range rate = %.2f m/s\n',ds)
fprintf('tilt rate = %.6f rad/s\n',w)
fprintf('speed = %.2f m/s\n',sqrt(ds^2+(s*w)^2))

%% 【14】 R46　光斑沿直线的速度
d = 8;
x = [0 6];
w = 3*2*pi;
dx = (d+x.^2/d)*w;
fprintf(' x_m     m/min       m/s\n')
fprintf('%4d %10.4f %9.4f\n',[x;dx;dx/60])

%% 【15】 R47　由仰角反查飞行速度
h = 1.5;
theta = pi/6;
w = -pi/12;
x = h/tan(theta);
dx = -h*w/sin(theta)^2;
fprintf('x = %.5f km\n',x)
fprintf('speed = %.6f km/min\n',dx)
fprintf('speed = %.4f km/h\n',60*dx)

%% 【16】 R48　同一高度的升降速度
r = 8;
h = 16;
w = 2*pi/(3*60);
x = [1 -1]*sqrt(r^2-(h-10)^2);
dh = w*x;
fprintf('     x_m       dh_m/s\n')
fprintf('%8.4f %12.6f\n',[x;dh])

%% 【17】 R49　爬升中的雷达距离
t = 2/60;
vx = 120*cosd(30);
vy = 120*sind(30);
x = vx*t;
y = 1.5+vy*t;
s = sqrt(x^2+y^2);
ds = (x*vx+y*vy)/s;
fprintf('x = %.5f km\n',x)
fprintf('y = %.5f km\n',y)
fprintf('range = %.5f km\n',s)
fprintf('rate = %.5f km/h\n',ds)

%% 【18】 R50　不同航向的相对速度
t = 20/60;
u = 6-4*cosd(45);
v = -4*sind(45);
ds = sqrt(u^2+v^2);
s = ds*t;
fprintf('east = %.4f km/h\n',u)
fprintf('north = %.4f km/h\n',v)
fprintf('gap = %.5f km\n',s)
fprintf('rate = %.5f km/h\n',ds)

%% 【19】 R51　一个测距值对应两个位置
r = 30;
d = 50;
s = 50;
w = 6/r;
c = (r^2+d^2-s^2)/(2*r*d);
sn = [1 -1]*sqrt(1-c^2);
ds = r*d*w*sn/s;
fprintf('     sin       ds_m/s\n')
fprintf('%8.5f %12.6f\n',[sn;ds])

%% 【20】 R52　两根表针的针尖间距
a = 12;
b = 7;
theta = pi/3;
w = 2*pi/720-2*pi/60;
s = sqrt(a^2+b^2-2*a*b*cos(theta));
ds = a*b*sin(theta)*w/s;
fprintf('gap = %.6f mm\n',s)
fprintf('omega = %.6f rad/min\n',w)
fprintf('rate = %.6f mm/min\n',ds)

%% 【21】 R53　均匀包覆的球壳
r = [2 4 7];
k = 0.03;
A = 4*pi*r.^2;
dV = k*A;
dr = dV./A;
fprintf('r_mm  mm^3/min   mm/min\n')
fprintf('%4d %10.5f %9.5f\n',[r;dV;dr])
