%% 【01】 E73 从表中取出外层的斜率
x = [-1 2];
f = [4 -2]; df = [3 5];
g = [2 -1]; dg = [-2 4];
ia = find(x==-1);
ib = find(x==2);
k = find(x==g(ib));
s = df(ia)+dg(ia);
p = df(ib)*g(ib)+f(ib)*dg(ib);
d = (df(ia)*g(ia)-f(ia)*dg(ia))/g(ia)^2;
c = df(k)*dg(ib);
fprintf('sum product quotient chain\n')
fprintf('%3g %7g %8g %5g\n',s,p,d,c)

%% 【02】 E76 对称输入下的内层因子
x = [-2 2];
u = 1-x.^2;
v = u.^2+u;
d = (2*u+1).*(-2*x);
fprintf(' x  u  h   dh\n')
fprintf('%2g %2g %2g %4g\n',[x;u;v;d])

%% 【03】 E78 同一函数调用两次
g = @(u) u.^2-2;
dg = @(u) 2*u;
x = [0 2];
u = 1+g(x);
d = dg(u).*dg(x);
bad = dg(x).^2;
fprintf('x   u   dh  bad\n')
fprintf('%g %3g %4g %4g\n',[x;u;d;bad])

%% 【04】 E81 带绝对值的对数
x = [0.5 1 2];
u = x.^2-1;
ok = u~=0;
d = nan(size(x));
d(ok) = 2*x(ok)./u(ok);
fprintf('  x    u        dh\n')
fprintf('%3.1f %5.2f %8.4f\n',[x;u;d])

%% 【05】 E84 先判定根号里的商
x = [-2 -1 0 2 3];
g = x-2;
ok = g~=0;
r = nan(size(x));
r(ok) = (x(ok)+1)./g(ok);
val = ok & r>=0;
use = ok & r>0;
d = nan(size(x));
d(use) = -3./(2*g(use).^2.*sqrt(r(use)));
fprintf(' x val use       dh\n')
fprintf('%2g %3d %3d %8.4f\n',[x;val;use;d])

%% 【06】 E86 区间变化和指定位置的变化
f = @(x) x+2*sin(x);
x = [1 2 3];
avg = diff(f(x))./diff(x);
s = [1 4];
d = 1+2*cos(s);
fprintf('avg  %9.5f %9.5f\n',avg)
fprintf('inst %9.5f %9.5f\n',d)

%% 【07】 E88 由方向或过点条件反求切线
a = [0 -1];
v = 2*exp(-a);
m = -v;
b = v-m.*a;
err = m.*a+b-v;
fprintf(' a       m      b   err\n')
fprintf('%2g %7.3f %6.3f %5g\n',[a;m;b;err])

%% 【08】 E89 两条斜率记录和一个位置
a = (-2-4)/(2*(7-1));
b = 4-2*a;
c = 8-25*a-5*b;
p = [a b c];
v = polyval(polyder(p),[1 7]);
s = polyval(p,5);
fprintf('a b c: %g %g %g\n',p)
fprintf('v_mm_s: %g %g\n',v)
fprintf('s_mm: %g\n',s)

%% 【09】 E90 两项衰减合成的脉冲
t0 = log(4)/1.5;
t = t0+[-0.1 0 0.1];
p = exp(-t/2);
q = exp(-2*t);
v = 8*(p-q);
d = -4*p+16*q;
fprintf('  t_ms      V    V/ms\n')
fprintf('%6.4f %6.4f %8.4f\n',[t;v;d])

%% 【10】 E91 衰减包络下的振动
t = [0 0.5];
B = 6*exp(-t/2);
w = 2*t+pi/3;
s = B.*cos(w);
v = B.*(-0.5*cos(w)-2*sin(w));
a = B.*(-3.75*cos(w)+2*sin(w));
fprintf('   mm     mm/s    mm/s^2\n')
fprintf('%7.4f %8.4f %8.4f\n',[s;v;a])
f = @(u) 6*exp(-u/2).*cos(2*u+pi/3);
h = 1e-5;
d = (f(0.5+h)-f(0.5-h))/(2*h);
fprintf('at 0.5 s: %.4f mm/s\n',d)

%% 【11】 E92 距离增加时的速度方向
t = [0 2];
for k = [1 -1]
    u = t+k;
    x = hypot(3,4*u);
    v = 16*u./x;
    a = 144./x.^3;
    fprintf('v_mm_s: %7.4f %7.4f\n',v)
    fprintf('a_mm_s2: %6.4f %6.4f\n',a)
end

%% 【12】 E95 从累计质量求局部线密度
M = @(x) x.*(3+2*sqrt(x));
b = 4;
z = b+[-0.01 0.01];
avg = (M(b)-M(0))/b;
rho = 3+3*sqrt(b);
near = diff(M(z))./diff(z);
fprintf('avg:   %.6f g/m\n',avg)
fprintf('local: %.6f g/m\n',rho)
fprintf('near:  %.6f g/m\n',near)

%% 【13】 E96 边际成本能否精确计价
C = @(x) 600+8*x-0.02*x.^2+0.0002*x.^3;
x = 50;
m = 8-0.04*x+0.0006*x^2;
extra = diff(C([x x+1]));
fprintf('estimate: %.4f yuan\n',m*1)
fprintf('next:     %.4f yuan\n',extra)
fprintf('gap:      %.4f yuan\n',extra-m*1)

%% 【14】 E97 按当前规模增长的模拟负载
k = log(600/400)/2;
N = @(t) 400*exp(k*t);
t0 = log(4000/400)/k;
m = ceil(t0);
fprintf('N5: %.2f\n',N(5))
fprintf('rate: %.2f/min\n',k*N(5))
fprintf('time: %.4f min\n',t0)
fprintf('%2d min: %.2f\n',[m-1 m;N([m-1 m])])

%% 【15】 E98 半衰期和剩余电压
t0 = -4*log(75/1200)/log(2);
t = [0 4 10 t0];
v = 1200*2.^(-t/4);
fprintf('  s         mV\n')
fprintf('%3g %10.3f\n',[t;v])

%% 【16】 E99 由已损失的比例估计衰减常数
k = -log(1-0.40)/4;
t = -log(1-0.90)/k;
r = exp(-k*[4 t]);
fprintf('k: %.5f/h\n',k)
fprintf('total: %.2f h\n',t)
fprintf('left: %.2f h\n',t-4)
fprintf('lost: %.2f %.2f\n',1-r)

%% 【17】 E100 冷却时减半的量
room = 22;
k = log((48-room)/(74-room))/8;
t0 = log((30-room)/(74-room))/k;
t = [0 8 16 t0];
T = room+(74-room)*exp(k*t);
fprintf('   min   degC\n')
fprintf('%6.2f %6.2f\n',[t;T])

%% 【18】 E101 体积增加时表面积怎样变
a = 6;
dV = 27;
da = dV/(3*a^2);
dS = 12*a*da;
fprintf('edge: %.2f cm/min\n',da)
fprintf('area: %.2f cm^2/min\n',dS)
fprintf('volume: %.2f cm^3/min\n',3*a^2*da)

%% 【19】 E102 锥形料斗中的上升速度
h = 5;
b = 8/20;
flow = 10;
dh = flow/(pi*b^2*h^2);
r = b*h;
fprintf('radius: %.2f cm\n',r)
fprintf('rise: %.4f cm/s\n',dh)
fprintf('flow: %.2f cm^3/s\n',pi*r^2*dh)

%% 【20】 E103 两个方向的速度和测距变化率
t = 1;
x = 4*t; y = 5+3*t;
s = hypot(x,y);
ds = (4*x+3*y)/s;
z = t+[-0.001 0.001];
d = diff(hypot(4*z,5+3*z))./diff(z);
fprintf('range rate: %.4f m/s\n',ds)
fprintf('relative:   %.4f m/s\n',hypot(4,3))
fprintf('estimate:   %.4f m/s\n',d)

%% 【21】 E105 转过一个小角度时的光点速度
a = pi/3;
da = -0.02;
x = 2.4/tan(a);
v = -2.4*da/sin(a)^2;
t = [-0.001 0.001];
z = 2.4./tan(a+da*t);
q = diff(z)./diff(t);
fprintf('distance: %.4f m\n',x)
fprintf('speed: %.6f m/s\n',v)
fprintf('check: %.6f m/s\n',q)
