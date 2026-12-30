%% 【01】 不等间隔的位置记录
t = [0 1 3 6];
s = [0 1 15 66];
dt = diff(t);
ds = diff(s);
v = ds./dt;
fprintf('from to   dt   ds    v\n')
table1 = [t(1:end-1); t(2:end); dt; ds; v];
fprintf('%4d %2d %4d %4d %4d\n',table1)

%% 【02】 行列相遇和重复时刻
t = [0 1 3 6];
s = [0; 1; 15; 66];
bad = diff(s)./diff(t);
fprintf('wrong size = %d by %d\n',size(bad))
fprintf('wrong (2,1) = %g\n',bad(2,1))
v = diff(s(:))./diff(t(:));
fprintf('paired = %g %g %g\n',v)
t = [0 1 1 6];
fprintf('valid time = %d\n',all(diff(t)>0))

%% 【03】 固定时刻的左右差商
s = @(t) 2*t.^2-t;
a = 3;
h = [1 0.1 0.01];
left = (s(a)-s(a-h))./h;
right = (s(a+h)-s(a))./h;
fprintf('    h    left   right\n')
fprintf('%5.2f %7.3f %7.3f\n',[h;left;right])
fprintf('slope = %g\n',4*a-1)

%% 【04】 由位置多项式得到速度和加速度
p = [1 -9 24 0];
vp = polyder(p);
ap = polyder(vp);
t = [0 2 3 4 6];
s = polyval(p,t);
v = polyval(vp,t);
a = polyval(ap,t);
fprintf(' t    s    v    a\n')
fprintf('%2d %4d %4d %4d\n',[t;s;v;a])

%% 【05】 折返处切段再算路程
p = [1 -9 24 0];
t = [0 2 4 6];
s = polyval(p,t);
ds = diff(s);
fprintf('changes = %d %d %d\n',ds)
fprintf('net = %d m\n',sum(ds))
fprintf('path = %d m\n',sum(abs(ds)))
few = polyval(p,[0 3 6]);
fprintf('sparse = %d m\n',sum(abs(diff(few))))

%% 【06】 方向与速率的增减
t = [1 2.5 3.5 5];
v = 3*(t-2).*(t-4);
a = 6*(t-3);
up = v.*a>0;
fprintf('   t       v      a   up\n')
fmt = '%4.1f %7.2f %6.1f %4d\n';
fprintf(fmt,[t;v;a;up])

%% 【07】 一段的质量和一点的线密度
m = @(x) 2*x+x.^2;
x = 1;
dx = [1 0.2 0.01];
part = m(x+dx)-m(x);
avg = part./dx;
fprintf('   dx     mass    mean\n')
fprintf('%5.2f %8.4f %7.3f\n',[dx;part;avg])
fprintf('local = %g g/m\n',2+2*x)
fprintf('from 0 = %g g/m\n',m(x)/x)

%% 【08】 累计净电荷与截面电流
t = [0 2 3 4 6];
Q = 6*t-t.^2;
I = 6-2*t;
fprintf(' t   mC   mA\n')
fprintf('%2d %4d %4d\n',[t;Q;I])
avg = (Q(4)-Q(2))/(t(4)-t(2));
fprintf('2 to 4 s = %g mA\n',avg)

%% 【09】 从毫库仑和毫秒换算电流
ms = [0 5 15];
mC = [2 3 2.5];
direct = diff(mC)./diff(ms);
t = ms*1e-3;
Q = mC*1e-3;
I = diff(Q)./diff(t);
fprintf('  mC/ms        A       mA\n')
fprintf('%7.3f %8.3f %8.1f\n',[direct;I;I*1e3])

%% 【10】 三种浓度共用一个反应速率
t = [0 2 3];
z = t./(t+2);
C = 2*z;
r = 2./(t+2).^2;
dA = -3*r;
dB = -r;
dC = 2*r;
fprintf(' t     dA     dB     dC      r\n')
fmt = '%2d %6.3f %6.3f %6.3f %6.3f\n';
fprintf(fmt,[t;dA;dB;dC;-dA/3])
fprintf('mean r = %.3f\n',(C(2)-C(1))/4)

%% 【11】 同温下的体积与压缩率
p = [100 200];
V = 1200./p;
dV = -1200./p.^2;
beta = -dV./V;
fprintf('  p    V      dV    beta\n')
fmt = '%3d %4.1f %7.3f %7.4f\n';
fprintf(fmt,[p;V;dV;beta])
fprintf('check = %g %g\n',p.*beta)

%% 【12】 整数记录和连续趋势
t = 0:4;
n = [20 29 47 66 103];
model = 20*1.5.^t;
rate = model*log(1.5);
fprintf(' h  count   model    rate\n')
fmt = '%2d %6d %7.2f %7.2f\n';
fprintf(fmt,[t;n;model;rate])
fprintf('1 to 3 h = %.2f per h\n',(n(4)-n(2))/2)

%% 【13】 同一倍数对应不同的每小时增量
t = [0 2 4];
N = 20*1.5.^t;
d = N*log(1.5);
next = 20*1.5.^(t+1)-N;
fprintf(' h    rate    gain     rel\n')
fmt = '%2d %7.3f %7.3f %7.4f\n';
fprintf(fmt,[t;d;next;d./N])

%% 【14】 中心到管壁之间的流速
R = 2;
r = [0 1 2];
v = 8*(1-(r/R).^2);
g = -16*r/R^2;
fprintf(' r   cm/s  (cm/s)/mm\n')
fprintf('%2d %6.1f %10.1f\n',[r;v;g])
fprintf('in 1/s = %g %g %g\n',10*g)

%% 【15】 截面上向外移一小段
v = @(r) 8*(1-(r/2).^2);
r = 1;
h = [0.5 0.1 0.01];
d = v(r+h)-v(r);
est = -4*h;
fprintf('   dr    exact    local\n')
fprintf('%5.2f %8.4f %8.4f\n',[h;d;est])

%% 【16】 总成本、平均成本和边际成本
C = @(n) 80+3*n+0.02*n.^2;
n = [20 50 100];
avg = C(n)./n;
mc = 3+0.04*n;
one = C(n+1)-C(n);
fprintf('  n    avg     mc   next\n')
fmt = '%3d %6.2f %6.2f %6.2f\n';
fprintf(fmt,[n;avg;mc;one])

%% 【17】 多生产一件与多生产一批
C = @(n) 80+3*n+0.02*n.^2;
n = 50;
k = [1 5 10];
exact = C(n+k)-C(n);
est = (3+0.04*n)*k;
fprintf(' k   exact     est    gap\n')
fmt = '%2d %7.2f %7.2f %6.2f\n';
fprintf(fmt,[k;exact;est;exact-est])

%% 【18】 用五个读数建立二次模型
t = 0:2:8;
y = [19.8 25.4 32 40.6 52.2];
[p,S,mu] = polyfit(t,y,2);
fit = polyval(p,t,[],mu);
fprintf('p  = %.4f %.4f %.4f\n',p)
fprintf('mu = %.4f %.4f\n',mu)
fprintf('residual norm = %.4f\n',S.normr)
fprintf('SSE = %.4f\n',sum((y-fit).^2))

%% 【19】 从标准化坐标换回分钟
t = 0:2:8;
y = [19.8 25.4 32 40.6 52.2];
[p,~,mu] = polyfit(t,y,2);
dp = polyder(p);
x = [2 4 6];
dz = polyval(dp,x,[],mu);
dt = dz/mu(2);
f = @(u) polyval(p,u,[],mu);
h = 0.001;
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' t   per z   per min   check\n')
fmt = '%2d %7.3f %9.3f %7.3f\n';
fprintf(fmt,[x;dz;dt;q])

%% 【20】 留出的温度与记录的区间斜率
t = 0:2:8;
y = [19.8 25.4 32 40.6 52.2];
[p,~,mu] = polyfit(t,y,2);
f = @(x) polyval(p,x,[],mu);
test = 28.4;
fprintf('estimate = %.2f degC\n',f(3))
fprintf('observed = %.2f degC\n',test)
fprintf('error = %.2f degC\n',f(3)-test)
a = diff(y)./diff(t);
fprintf('mean = %.1f %.1f %.1f %.1f\n',a)

%% 【21】 输出对输入的灵敏度
x = [1 2 8];
y = 10*x./(x+2);
d = 20./(x+2).^2;
rel = x.*d./y;
fprintf(' x      y     dy/dx   rel\n')
fmt = '%2d %6.3f %9.3f %5.2f\n';
fprintf(fmt,[x;y;d;rel])

%% 【22】 两个尺寸都随时间变化
t = [0 1 2];
w = 2+t;
len = 8-2*t;
area = w.*len;
first = len;
second = -2*w;
fprintf(' t  area   A   B   sum\n')
fmt = '%2d %5d %3d %3d %5d\n';
fprintf(fmt,[t;area;first;second;first+second])

%% 【23】 一个量的平衡值和两边的方向
x = [0 1 5 6 7];
d = x.*(3-0.5*x);
fprintf(' x    rate   zero\n')
fprintf('%2d %7.1f %6d\n',[x;d;d==0])

%% 【24】 两个变化率要同时为零
x = [0 0 2 2];
y = [0 3 0 3];
dx = x.*(3-y);
dy = y.*(x-2);
eq = (dx==0) & (dy==0);
fprintf(' x  y   dx   dy   both\n')
fmt = '%2d %2d %4d %4d %6d\n';
fprintf(fmt,[x;y;dx;dy;eq])

%% 【25】 由电荷记录计算三段平均电流
t = [0 2 5 9];
Q = [0 6 3 11];
dt = diff(t);
dQ = diff(Q);
I = dQ./dt;
fprintf('from  to    uC     mA\n')
fmt = '%4d %3d %5d %6.2f\n';
fprintf(fmt,[t(1:end-1);t(2:end);dQ;I])
fprintf('overall = %.4f mA\n',sum(dQ)/sum(dt))

%% 【26】 不同反向时刻产生相同记录
t = [0 2 3 5 6 9];
a = [3 -1 -1 2 2];
b = [3 1 -2 -1 3];
qa = [0 cumsum(a.*diff(t))];
qb = [0 cumsum(b.*diff(t))];
keep = ismember(t,[0 2 5 9]);
fprintf('ms   A   B  kept\n')
fprintf('%2d %3d %3d %5d\n',[t;qa;qb;keep])

%% 【27】 在一点相消的两项
t = [0 1 2];
I = 4-t;
R = 2+t;
U = I.*R;
a = -R;
b = I;
fprintf(' t  U   a   b  dU/dt\n')
fmt = '%2d %2d %3d %3d %6d\n';
fprintf(fmt,[t;U;a;b;a+b])
