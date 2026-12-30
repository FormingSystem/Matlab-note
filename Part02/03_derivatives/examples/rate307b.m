%% 【01】 V23　动量中两项都随时间改变
c = 3e8; m0 = 0.004; a = 2;
v = [0 0.6]*c;
p = @(u) m0*u./sqrt(1-(u/c).^2);
F = m0*a./(1-(v/c).^2).^(3/2);
h = 1e-5*c;
check = a*(p(v+h)-p(v-h))/(2*h);
fprintf(' v/c      F(N)     check\n')
fprintf('%4.1f %9.6f %9.6f\n',[v/c;F;check])

%% 【02】 V24　潮位的升降与时钟相位
t = [3 6 9 12];
w = pi/6;
H = @(s) 4+1.8*cos(w*(s-8.5));
d = -1.8*w*sin(w*(t-8.5));
h = 1e-4;
check = (H(t+h)-H(t-h))/(2*h);
fprintf(' h  depth     rate    check\n')
fmt = '%2d %6.3f %8.4f %8.4f\n';
fprintf(fmt,[t;H(t);d;check])

%% 【03】 V25　定温压缩的两种分母
P = [80 100]; C = 240;
V = C./P;
d = -C./P.^2;
beta = -d./V;
fprintf(' kPa    dV/dP     beta\n')
fprintf('%4d %8.5f %8.5f\n',[P;d;beta])
fprintf('time     first     last\n')
fprintf('ramp  %8.4f %8.4f\n',d*4)
fprintf('curve %8.4f %8.4f\n',d.*[2 6])

%% 【04】 V26　生成量和剩余量的两种写法
a = 3; k = 0.4;
t = [0 1 5 100];
x = a^2*k*t./(1+a*k*t);
d = a^2*k./(1+a*k*t).^2;
q = k*(a-x).^2;
fprintf('  t      x    slope    check\n')
fmt = '%3d %6.3f %8.5f %8.5f\n';
fprintf(fmt,[t;x;d;q])

%% 【05】 V27　翻倍间隔与无量纲指数
t = [0 2 3.5 4];
N = 120*2.^(t/2);
r = N*log(2)/2;
fprintf('hour     count     per_h\n')
fprintf('%4.1f %9.3f %9.3f\n',[t;N;r])

%% 【06】 V28　从初值和斜率恢复两个参数
M = 30; r = 12; k = 0.5;
b = r/(k*M-r);
a = M*(1+b);
t = [0 4 20];
n = a./(1+b*exp(-k*t));
d = k*n.*(1-n/a);
fprintf('a = %g   b = %g\n',a,b)
fprintf(' h     count     slope\n')
fprintf('%2d %9.4f %9.4f\n',[t;n;d])

%% 【07】 V29　相邻两段与三次模型
t = 0:2:12;
y = [20 24 27 34 41 54 70];
i = [3 5];
r = diff(y)./diff(t);
mid = (r(i-1)+r(i))/2;
[p,~,mu] = polyfit(t,y,3);
z = (t(i)-mu(1))/mu(2);
d = polyval(polyder(p),z)/mu(2);
fprintf('year   two_sec     cubic\n')
fprintf('%4d %9.4f %9.4f\n',[t(i);mid;d])
fprintf('mu = %.4f %.4f\n',mu)
fprintf('p %12.7f %12.7f\n',p)

%% 【08】 V29　同一批时刻上的两种模型
t = 0:2:12;
y = [20 24 27 34 41 54 70];
[p,~,mu] = polyfit(t,y,3);
u = [4 8 9];
z = (u-mu(1))/mu(2);
v = polyval(polyder(p),z)/mu(2);
w = 20*1.10.^u*log(1.10);
fprintf('year    cubic      exp\n')
fprintf('%4d %8.4f %8.4f\n',[u;v;w])
y9 = [polyval(p,z(3)) 20*1.10^9];
truth = 47;
fprintf('err  %8.4f %8.4f\n',y9-truth)

%% 【09】 V30　四次模型的横坐标
t = 0:2:12;
y = [12 15 14 18 19 24 27];
[p,~,mu] = polyfit(t,y,4);
fprintf('mu = %.4f %.4f\n',mu)
fprintf('p = %.7f\n',p)

%% 【10】 V30　原单位下的斜率检验
t = 0:2:12;
y = [12 15 14 18 19 24 27];
[p,~,mu] = polyfit(t,y,4);
u = 6; h = 1e-4;
z = (u-mu(1))/mu(2);
raw = polyval(polyder(p),z);
f = @(x) polyval(p,(x-mu(1))/mu(2));
check = (f(u+h)-f(u-h))/(2*h);
fprintf('raw     %.6f\n',raw)
fprintf('per_day %.6f\n',raw/mu(2))
fprintf('check   %.6f\n',check)
fprintf('secant  %.6f\n',(y(5)-y(3))/4)

%% 【11】 V31　管内速度与径向梯度
R = 0.5; K = 120;
r = [0 R/2 R];
v = K*(R^2-r.^2);
g = -2*K*r;
fprintf('   mm    mm/s     1/s\n')
fprintf('%5.2f %7.2f %7.2f\n',[r;v;g])

%% 【12】 V32　弦频对三个输入的灵敏度
L = 0.4; T = 64; r = 0.01;
f = @(x,y,z) sqrt(y./z)./(2*x);
f0 = f(L,T,r);
d = [-f0/L f0/(2*T) -f0/(2*r)];
u = [L T r];
delta = [-0.01 0.01 0.01];
v = u.*(1+delta);
a = [f(v(1),T,r) f(L,v(2),r) f(L,T,v(3))];
fprintf('f0 = %.1f Hz\n',f0)
fprintf('    slope     est  actual\n')
fmt = '%9.3f %7.3f %7.3f\n';
fprintf(fmt,[d;d.*u.*delta;a-f0])

%% 【13】 V33　多装一块板的实际增量
p = [0.0001 0.02 4 1200];
n = 80;
d = polyval(polyder(p),n);
k = polyval(p,n+1)-polyval(p,n);
fprintf('slope  %.4f\n',d)
fprintf('next   %.4f\n',k)
fprintf('gap    %.4f\n',k-d)

%% 【14】 V34　边际估计也可能偏高
p = [0.0002 -0.05 9 400];
n = [50 120];
d = polyval(polyder(p),n);
k = polyval(p,n+1)-polyval(p,n);
fprintf('  n    slope     next      gap\n')
fmt = '%3d %8.4f %8.4f %8.4f\n';
fprintf(fmt,[n;d;k;k-d])

%% 【15】 V35　人均产量的增减
x = [4 6 8];
p = @(t) t.*(12+6*t-0.5*t.^2);
A = p(x)./x;
d = 12+12*x-1.5*x.^2;
r = (d-A)./x;
next = p(x+1)./(x+1)-A;
fprintf(' x   avg  marg slope  next\n')
fmt = '%2d %5.1f %5.1f %5.1f %5.1f\n';
fprintf(fmt,[x;A;d;r;next])

%% 【16】 V36　低输入下的响应和灵敏度
x = [0.01 0.04 0.25 1 4];
R = @(u) 8+32./(1+sqrt(u));
d = -16./(sqrt(x).*(1+sqrt(x)).^2);
h = 1e-6;
q = (R(x+h)-R(x-h))/(2*h);
fprintf('    x     mV    slope    check\n')
fmt = '%5.2f %6.2f %8.3f %8.3f\n';
fprintf(fmt,[x;R(x);d;q])

%% 【17】 V37　复合对数中的等待时间
c = [1 2 5];
g = @(u) sqrt(16*u.^2-12*u);
f = @(u) 2*log((4*u+g(u))/3);
d = 2*(4+(16*c-6)./g(c))./(4*c+g(c));
h = 1e-5;
q = (f(c+h)-f(c-h))/(2*h);
fprintf(' c    time    slope    check\n')
fmt = '%2d %7.3f %8.4f %8.4f\n';
fprintf(fmt,[c;f(c);d;q])

%% 【18】 V38　平方根关系的增量
D = 9;
r = [0.25 1 4];
v = @(x) 2*sqrt(D*x);
d = sqrt(D./r);
dr = 0.1;
inc = v(r+dr)-v(r);
fprintf('   r  slope     est  actual\n')
fmt = '%4.2f %6.3f %7.4f %7.4f\n';
fprintf(fmt,[r;d;dr*d;inc])

%% 【19】 V39　压强与体积同时变化
P = 120; V = 20; n = 1; R = 8.314;
dP = 0.6; dV = -0.15;
T = @(u) (P+dP*u).*(V+dV*u)/(n*R);
terms = [V*dP P*dV];
d = sum(terms)/(n*R);
h = 0.01;
q = (T(h)-T(-h))/(2*h);
fprintf('terms %7.2f %7.2f\n',terms)
fprintf('K/min   %.6f\n',d)
fprintf('check   %.6f\n',q)

%% 【20】 V40　非负平衡与临界参数
r = 0.08; K = 6000;
b = [0.02 0.08 0.09];
p = K*(1-b/r);
ok = p>0;
q = max(0,p);
d = r*(1-q/K).*q-b.*q;
fprintf('   b    root  pos  residual\n')
fmt = '%4.2f %7.0f %4d %9.2g\n';
fprintf(fmt,[b;p;ok;d])

%% 【21】 V41　两个方程必须同时为零
a = 0.06; b = 0.002;
c = 0.04; d = 0.001;
x = [0 c/d c/d 0];
y = [0 a/b 0 a/b];
u = x.*(a-b*y);
v = y.*(d*x-c);
ok = abs(u)<1e-10 & abs(v)<1e-10;
fprintf(' x  y    dx    dy ok\n')
fmt = '%2d %2d %5.1f %5.1f %2d\n';
fprintf(fmt,[x;y;u;v;ok])

%% 【22】 V42　保留比例和下降速度
t = [0 1 3 7 15];
a = 0.2; b = 0.8; c = 0.5; k = 2;
R = a+b*(1+c*t).^(-k);
d = -b*k*c*(1+c*t).^(-k-1);
fprintf('day  fraction   per_day\n')
fmt = '%3d %9.5f %9.5f\n';
fprintf(fmt,[t;R;d])

%% 【23】 V43　目标距离与宽度
D = 160; W = 20;
f = @(d,w) log2(2*d./w);
I = f(D,W);
s = [1/D -1/W]/log(2);
inc = [f(D+1,W) f(D,W+1)]-I;
fprintf('I = %g bit\n',I)
fprintf('    slope     delta\n')
fprintf('%9.5f %9.5f\n',[s;inc])
