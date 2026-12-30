%% 【01】 U41　同一条棱的两种误差
a = 12;
da = 0.03;
dV = 3*a^2*da;
dS = 12*a*da;
rv = dV/a^3;
rs = dS/(6*a^2);
fprintf('    abs      rel    pct\n')
fprintf('%7.3f %8.5f %6.2f\n', ...
    [dV dS;rv rs;100*rv 100*rs])
fprintf('V_plus - V = %.6f mm^3\n',(a+da)^3-a^3)

%% 【02】 U42　圆片一周的长度
r = 18;
dr = [-0.09 0.09];
C = 2*pi*r;
dC = 2*pi*dr;
actual = 2*pi*(r+dr)-C;
fprintf('   dC_mm   true_mm    pct\n')
fprintf('%8.5f %9.5f %6.2f\n',[dC;actual;100*dC/C])

%% 【03】 U43　从大圆周长估计球的尺寸误差
c = 30*pi;
dc = 0.12;
dS = 2*c*dc/pi;
dV = c^2*dc/(2*pi^2);
rs = dS/(c^2/pi);
rv = dV/(c^3/(6*pi^2));
fprintf('    abs      rel     pct\n')
fprintf('%7.3f %8.5f %7.4f\n', ...
    [dS dV;rs rv;100*rs 100*rv])

%% 【04】 U44　半球罩的镀层
diam = 0.16;
r = diam*1000/2;
t = 25/1000;
dV = 2*pi*r^2*t;
shell = 2*pi/3*((r+t)^3-r^3);
fprintf('r = %.1f mm\n',r)
fprintf('linear = %.6f mL\n',dV/1000)
fprintf('shell  = %.6f mL\n',shell/1000)

%% 【05】 U45　圆筒侧壁少算了多少
r = 5;
h = 40;
t = [0.1 0.2];
dV = 2*pi*r*h*t;
wall = pi*h*((r+t).^2-r^2);
gap = wall-dV;
fprintf(' t_mm   dV_mm3  wall_mm3    gap\n')
fprintf('%5.2f %8.3f %9.3f %6.3f\n', ...
    [t;dV;wall;gap])

%% 【06】 U46　由倾角反算斜杆长度
h = 70;
a = deg2rad(30);
da = deg2rad([-0.5 0.5]);
L = h/sin(a);
dL = -L*cos(a)/sin(a)*da;
actual = h./sin(a+da)-L;
fprintf(' deg   dL_cm   true_cm     pct\n')
fprintf('%4.1f %7.4f %9.4f %7.3f\n', ...
    [rad2deg(da);dL;actual;100*dL/L])

%% 【07】 U47　恒压电阻的电流误差
V = 6;
R = 1200;
dR = [-24 24];
I = V/R;
dI = -I*dR/R;
rel = (V./(R+dR)-I)/I;
fprintf('R_pct  dI_pct   true_pct\n')
fprintf('%5.1f %7.2f %10.5f\n', ...
    100*[dR/R;dI/I;rel])

%% 【08】 U48　管径偏差怎样影响流量
D = 2;
dD = [-0.06 0.06];
u = dD/D;
linear = 4*u;
actual = (1+u).^4-1;
fprintf('D_pct  dQ_pct   true_pct\n')
fprintf('%5.1f %7.2f %10.5f\n', ...
    100*[u;linear;actual])

%% 【09】 U49　六条微分法则
c = 3;
x = 2;
dx = -0.1;
u = x^2;
v = x+1;
du = 2*x*dx;
dv = dx;
n = 4;
p = u*dv+v*du;
q = (v*du-u*dv)/v^2;
d = [0 c*du du+dv p q n*x^(n-1)*dx];
fprintf('case     value\n')
fprintf('%4d %10.6f\n',[1:6;d])

%% 【10】 U50　正弦近似能用到几度
err = @(t) 100*abs(t./sin(t)-1);
a = deg2rad(12);
b = fzero(@(t) err(t)-1,deg2rad([10 20]));
d = [13.98 13.99];
fprintf('at 12 deg = %.6f %%\n',err(a))
fprintf('limit = %.8f rad\n',b)
fprintf('limit = %.6f deg\n',rad2deg(b))
fprintf('  deg   err_pct\n')
fprintf('%5.2f %9.6f\n',[d;err(deg2rad(d))])

%% 【11】 U51　从导数图读出切线的斜率
a = 2;
fa = 7;
slope = 3;
x = [1.8 2.2];
dx = x-a;
L = fa+slope*dx;
fprintf('   x     dx   approx\n')
fprintf('%4.1f %6.2f %8.2f\n',[x;dx;L])

%% 【12】 U52　只知道一个函数值和导数式
a = 3;
ga = -7;
gp = @(x) sqrt(x.^2+7);
x = [2.95 3.05];
L = ga+gp(a)*(x-a);
fprintf('slope at a = %.2f\n',gp(a))
fprintf('    x     slope   approx\n')
fprintf('%5.2f %9.5f %8.2f\n',[x;gp(x);L])
