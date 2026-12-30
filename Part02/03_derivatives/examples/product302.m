%% 【01】 把导数相乘会怎样
x = [0 2/3 1 2];
wrong = 1 .* (2*x);
ref = 3*x.^2;
fprintf('    x   wrong     ref\n')
fprintf('%5.2f %7.3f %7.3f\n',[x;wrong;ref])

%% 【02】 面积增量的三部分
x = 2;
h = [0.5 0.1 -0.1 -0.01];
du = h;
dv = (x+h).^2 - x^2;
a = x^2*du./h;
b = x*dv./h;
c = du.*dv./h;
s = ((x+h).^3-x^3)./h;
assert(max(abs(a+b+c-s)) < 1e-11)
fprintf('    h   a    b      c      s\n')
fprintf('%5.2f %3g %5.2f %6.3f %6.3f\n',[h;a;b;c;s])

%% 【03】 同一列的四个数
x = [-1 0 2];
u = x+1;
v = x.^2;
du = ones(size(x));
dv = 2*x;
left = du.*v;
right = u.*dv;
d = left + right;
assert(isequal(d,3*x.^2+2*x))
fprintf('x   U''V   UV''   sum\n')
fprintf('%2d %4d %5d %5d\n',[x;left;right;d])

%% 【04】 一次式乘自然指数
x = [-1 0 1];
f = @(x) (2*x+1).*exp(x);
dn = @(x,n) (2*x+1+2*n).*exp(x);
assert(isequal(f(x),dn(x,0)))
fprintf(' x     f      d1      d2\n')
rows = [x;f(x);dn(x,1);dn(x,2)];
fprintf('%2d %6.2f %7.2f %7.2f\n',rows)
fprintf('d5(0) = %g\n',dn(0,5))

%% 【05】 根式的两种算法与右差商
t = [1 4 9];
a = 4; b = -2;
d1 = (a+b*t)./(2*sqrt(t)) + b*sqrt(t);
d2 = (a/2)./sqrt(t) + (3*b/2)*sqrt(t);
assert(max(abs(d1-d2))<1e-12)
fprintf('t %g  d %.4f  %.4f\n',[t;d1;d2])
h = [1e-2 1e-4 1e-6];
s = @(a) sqrt(h).*(a+b*h)./h;
fprintf('a=4  %g %g %.6g\n',s(4))
fprintf('a=0  %g %g %g\n',s(0))

%% 【06】 只给一个位置的数据
x0 = 9;
g0 = -6; dg0 = 2;
u0 = sqrt(x0);
du0 = 1/(2*u0);
y0 = u0*g0;
m = du0*g0 + u0*dg0;
fprintf('terms %g %g\n',du0*g0,u0*dg0)
fprintf('value %g slope %g\n',y0,m)
fprintf('line at 10: %g\n',y0+m*(10-x0))

%% 【07】 分母在动时的减号
x = [0 1 2];
u = x+1; v = x+2;
du = ones(size(x)); dv = du;
d = (v.*du-u.*dv)./v.^2;
q = @(t) (t+1)./(t+2);
h = 1e-4;
s = (q(x+h)-q(x-h))/(2*h);
fprintf('x    value     d    check\n')
fprintf('%d %8.4f %7.4f %7.4f\n',[x;q(x);d;s])
assert(max(abs(d-s))<1e-8)

%% 【08】 能算完的错配
x = [0 1 2];
u = x.^2+1; du = 2*x;
v = (x-1).'; dv = ones(size(v));
mix = v.*du-u.*dv;
fprintf('mix %d by %d\n',size(mix))
fprintf('mix(1,3) = %g\n',mix(1,3))
v = v.'; dv = dv.';
assert(isequal(size(x),size(u),size(du), ...
    size(v),size(dv)))
ok = v~=0;
d = NaN(size(x));
top = v.*du-u.*dv;
d(ok) = top(ok)./v(ok).^2;
fprintf('x %d  ok %d  d %g\n',[x;ok;d])

%% 【09】 相同输入，改变接收个数
p = [1 0 1]; q = [1 -1];
k = polyder(p,q);
[a,b] = polyder(p,q);
fprintf('k %g %g %g\n',k)
fprintf('a %g %g %g\n',a)
fprintf('b %g %g %g\n',b)
x = [0 1 2];
ok = polyval(q,x)~=0;
d = NaN(size(x));
z = x(ok);
d(ok) = polyval(a,z)./polyval(b,z);
fprintf('%g  prod %g  quot %g\n',[x;polyval(k,x);d])

%% 【10】 水平切线两侧的值
x = [-0.5 0 0.5];
v = x.^2+2*x+2;
y = exp(x)./v;
d = exp(x).*x.^2./v.^2;
fprintf('   x      y        d\n')
fprintf('%4.1f %9.6f %9.6f\n',[x;y;d])
fprintf('at zero: %g %g\n',y(2),d(2))

%% 【11】 先把分母除进去
x = [1 4 9];
u = 2*x.^2+6*sqrt(x);
du = 4*x+3./sqrt(x);
d = (x.*du-u)./x.^2;
ref = 2-3./x.^(3/2);
fprintf('x %g  %.5f  %.5f\n',[x;d;ref])
assert(max(abs(d-ref))<1e-12)

%% 【12】 约分前标出原式的缺口
p = [1 0 -1]; q = [1 -1];
k = polyder(p,q);
[a,b] = polyder(p,q);
x = [0 1 2];
ok = polyval(q,x)~=0;
d = NaN(size(x));
z = x(ok);
d(ok) = polyval(a,z)./polyval(b,z);
fprintf('k %g %g %g\n',k)
fprintf('a %g %g %g\n',a)
fprintf('b %g %g %g\n',b)
fprintf('%d  prod %g  quot %g\n',[x;polyval(k,x);d])

%% 【13】 电压与电流同时改变
t = [0 1 2];
U = 6+t; I = 2-t;
dU = ones(size(t)); dI = -dU;
P = U.*I;
dP = dU.*I+U.*dI;
ok = I~=0;
R = NaN(size(t)); dR = R;
R(ok) = U(ok)./I(ok);
dR(ok) = (I(ok).*dU(ok)-U(ok).*dI(ok))./I(ok).^2;
fprintf('t   P  dP   R  dR\n')
fprintf('%d %3g %3g %3g %3g\n',[t;P;dP;R;dR])

%% 【14】 交换分子和分母
x = [-2 0 2 3];
u = x.^2-4; v = x+2;
du = 2*x; dv = ones(size(x));
ok = u~=0;
d = NaN(size(x));
d(ok) = (u(ok).*dv(ok)-v(ok).*du(ok))./u(ok).^2;
fprintf('x %2d  ok %d  d %g\n',[x;ok;d])
assert(isequal(d(ok),-1./(x(ok)-2).^2))

%% 【15】 两种算法在相同输入上对照
x = [1 4];
a = -(x.^2+3*x)+(2-x).*(2*x+3);
b = -3*x.^2-2*x+6;
fprintf('K01 %g %g %g\n',[x;a;b])
p = x.^5-2*x.^3+4*sqrt(x);
d = 5*x.^4-6*x.^2+2./sqrt(x);
c = (d.*x.^2-p.*(2*x))./x.^4;
s = 3*x.^2-2-6*x.^(-5/2);
fprintf('K02 %g %g %g\n',[x;c;s])

%% 【16】 由两行系数求积的导数
x = [0 2];
a = [3 0 -4]; b = [1 -2];
c = [1 2 -3];
d = [1 0 1];
y = polyval(a,x).*polyval(b,x);
u = polyder(a,b);
v = polyder(c,d);
fprintf('K03 x=%g y=%g dy=%g\n',[x;y;polyval(u,x)])
fprintf('K04 x=%g dy=%g\n',[x;polyval(v,x)])

%% 【17】 在一处检验三个含指数的积
x = 1;
h = 1e-5;
g = @(t) [t^4*exp(t); ...
    (2*exp(t)-3)*(exp(t)+4); ...
    (2*t^2+3*t)*exp(t)];
q = (g(x+h)-g(x-h))/(2*h);
E = exp(x);
d = E*[4*x^3+x^4;4*E+5;2*x^2+7*x+3];
fprintf('K0%d %.5f %.5f\n',[5:7;d.';q.'])

%% 【18】 同一点的积和两个商
x = 1;
h = 1e-5;
g = @(t) [(2*sqrt(t)-t)*exp(t); ...
    (2*t-1)/exp(t);exp(t)/(4-exp(t))];
q = (g(x+h)-g(x-h))/(2*h);
E = exp(x);
r = sqrt(x);
d = [(1/r-1+2*r-x)*E; ...
    (3-2*x)/E;4*E/(4-E)^2];
fprintf('K%02d %.5f %.5f\n',[8:10;d.';q.'])

%% 【19】 用两个输出接收商的导数
x = [0 1];
[p1,q1] = polyder([-3 4],[2 5]);
d = polyval(p1,x)./polyval(q1,x);
fprintf('K11 %g %g\n',[x;d])
[p2,q2] = polyder([2 0 0 3 0],[1 -2]);
v = polyval(p2,x)./polyval(q2,x);
fprintf('K12 %g %g\n',[x;v])

%% 【20】 三次分母各自保留禁点
x = [-2 0 1];
p = x.^3+2*x-3;
q = x.^3-3*x+2;
a = nan(size(x));
b = nan(size(x));
i = p~=0;
j = q~=0;
a(i) = (-6*x(i).^3-9)./p(i).^2;
b(j) = -6*(x(j).^2-1)./q(j).^2;
fprintf('%g %.5f %.5f\n',[x;a;b])

%% 【21】 平方根出现在不同位置
s = [0 1 4];
k = s>0;
x = s(k);
r = sqrt(x);
a = nan(size(s));
b = nan(size(s));
a(k) = -3./x.^2+3./x.^(5/2);
b(k) = 1./(r.*(r+2).^2);
fprintf('%g %.5f %.5f\n',[s;a;b])
fprintf('K16 f(0) = %g\n',sqrt(0)/(sqrt(0)+2))

%% 【22】 负幂与根式的边界
x = [-1 0 1];
i = x~=0;
t = x(i);
a = nan(size(x));
b = nan(size(x));
c = nan(size(x));
a(i) = 2./t.^2-6./t.^3+18./t.^4;
b(i) = 1-1./t.^2+4./t.^3;
c(x>0) = 8*x(x>0)-1;
fprintf('%g %g %g %g\n',[x;a;b;c])
h = [1e-2 1e-4];
q = (2*h-sqrt(h)).*(2*h+sqrt(h))./h;
fprintf('h=%g right=%.5f\n',[h;q])

%% 【23】 检查三个乘积中的指数项
x = 1;
h = 1e-5;
f = @(t) [(2+exp(t))*(t-2*exp(t)); ...
    (2*t-exp(t))*sqrt(t);exp(t)*(2-t*exp(t))];
q = (f(x+h)-f(x-h))/(2*h);
E = exp(x);
d = [2+(x-3)*E-4*E*E; ...
    (2-E)*sqrt(x)+(2*x-E)/(2*sqrt(x)); ...
    2*E-(1+2*x)*E*E];
fprintf('K%d %.5f %.5f\n',[20:22;d.';q.'])

%% 【24】 立方根单独取负输入
h = 1e-5;
g = @(x) [exp(x)*(2*x-3*sqrt(x)); ...
    3*exp(x)/(8-2*exp(x)); ...
    (x^2-2*exp(x))*sqrt(x)];
q = (g(1+h)-g(1-h))/(2*h);
f = @(t) nthroot(t,3)/(t+2);
a = (f(-1+h)-f(-1-h))/(2*h);
E = exp(1);
d = [-E/2 24*E/(8-2*E)^2 4/3 2.5-3*E];
v = [q(1) q(2) a q(3)];
fprintf('K%d %.5f %.5f\n',[23:26;d;v])

%% 【25】 指数分式与参数分式
x = 1;
h = 1e-5;
A = 8; B = 3; C = 1;
f = @(t) [t^2*exp(t)/(t^2+2*exp(t)); ...
    A*t/(B*t^2-C*t^3)];
q = (f(x+h)-f(x-h))/(2*h);
E = exp(x);
d = [(x^4*E+4*x*E*E)/(x^2+2*E)^2; ...
    A*(2*C*x-B)/(B*x-C*x^2)^2];
fprintf('K%d %.5f %.5f\n',[27:28;d.';q.'])

%% 【26】 按两道原式分别筛选输入
x = [-2 -0.5 0 1 2];
k = 4;
a = nan(size(x));
b = nan(size(x));
i = (x~=0) & (x.^2~=k);
j = 2*x+1~=0;
a(i) = -2*k*x(i)./(x(i).^2-k).^2;
b(j) = (6*1+(-3)*2)./(2*x(j)+1).^2;
fprintf('%g %.5f %.5f\n',[x;a;b])

%% 【27】 乘积的一阶与二阶导数
x = 1;
h = 1e-4;
g = @(t) [t^3*exp(t);(1+sqrt(t))*exp(t)];
q = (g(x+h)-g(x-h))/(2*h);
r = (g(x+h)-2*g(x)+g(x-h))/h^2;
t = sqrt(x);
a = exp(x)*[x^3+3*x^2;1+t+1/(2*t)];
b = exp(x)*[x^3+6*x^2+6*x;1+t+1/t-1/(4*t^3)];
fprintf('K%d d1 %.4f %.4f\n',[31:32;a.';q.'])
fprintf('K%d d2 %.4f %.4f\n',[31:32;b.';r.'])

%% 【28】 商的一阶与二阶导数
x = 1;
h = 1e-4;
g = @(t) [t/(t^2+4);t/(2+sqrt(t))];
q = (g(x+h)-g(x-h))/(2*h);
r = (g(x+h)-2*g(x)+g(x-h))/h^2;
t = sqrt(x);
p = x^2+4; s = 2+t;
a = [(4-x^2)/p^2;(4+t)/(2*s^2)];
b = [2*x*(x^2-12)/p^3;-(6+t)/(4*t*s^3)];
fprintf('K%d d1 %.5f %.5f\n',[33:34;a.';q.'])
fprintf('K%d d2 %.5f %.5f\n',[33:34;b.';r.'])

%% 【29】 切点与商的斜率
u = [1 0 2];
v = [1 1];
a = 2;
y = polyval(u,a)/polyval(v,a);
[p,q] = polyder(u,v);
m = polyval(p,a)/polyval(q,a);
b = y-m*a;
fprintf('y = %g\n',y)
fprintf('m = %.6f\nb = %.6f\n',m,b)
fprintf('gap = %g\n',m*a+b-y)

%% 【30】 指数项在分母
a = 0;
u = 2*a+1;
v = 2+exp(a);
du = 2;
dv = exp(a);
m = (du*v-u*dv)/v^2;
b = u/v-m*a;
fprintf('m = %.6f\nb = %.6f\n',m,b)
fprintf('check = %.6f\n',(du-dv*u/v)/v)

%% 【31】 一对垂直的直线
a = 1;
u = [4 0];
v = [1 0 3];
y = polyval(u,a)/polyval(v,a);
[p,q] = polyder(u,v);
m = polyval(p,a)/polyval(q,a);
n = -1/m;
fprintf('T: %g %g\n',m,y-m*a)
fprintf('N: %g %g\n',n,y-n*a)
fprintf('dot = %g\n',[1 m]*[1;n])

%% 【32】 水平切线与竖直法线
a = 0;
y = a*(exp(a)-1);
m = exp(a)-1+a*exp(a);
t = [1 m];
n = [-m 1];
fprintf('point = %g %g\n',a,y)
fprintf('slope = %g\n',m)
fprintf('normal x = %g\n',a)
fprintf('dot = %g\n',t*n.')

%% 【33】 由一次商的导数求二阶值
a = 2;
u = [1 0 4];
v = [1 2];
[p,q] = polyder(u,v);
[r,s] = polyder(p,q);
dy = polyval(p,a)/polyval(q,a);
ddy = polyval(r,a)/polyval(s,a);
fprintf('dy = %g\nddy = %g\n',dy,ddy)
fprintf('check = %g\n',(a+2)*ddy+2*dy)

%% 【34】 按轮更新一次分子
x = 1;
A = 2;
B = -1;
for n = 0:4
    y = (A*x+B)/exp(x);
    z = (-1)^n*(2*x-1-2*n)/exp(x);
    fprintf('%d %3d %3d %9.5f %d\n', ...
        n,A,B,y,abs(y-z)<1e-12)
    B = A-B;
    A = -A;
end

%% 【35】 同一点的两种除法
f = 3; df = -2;
g = -1; dg = 4;
a = df*g+f*dg;
b = (df*g-f*dg)/g^2;
c = (dg*f-g*df)/f^2;
fprintf('(fg)'' = %g\n',a)
fprintf('(f/g)'' = %.6f\n(g/f)'' = %.6f\n',b,c)
fprintf('check = %.6f\n',b*g/f+c*f/g)

%% 【36】 分母中有一个和
g = 3; dg = -2; df = 5;
for f = [1 -3]
    a = 2*df-3*dg;
    b = df*g+f*dg;
    c = (df*g-f*dg)/g^2;
    fprintf('f = %g\n',f)
    fprintf('%g %g %.6f\n',a,b,c)
    if f+g == 0
        fprintf('undefined\n')
    else
        d = (dg*f-g*df)/(f+g)^2;
        fprintf('last = %.6f\n',d)
    end
end

%% 【37】 两个乘积项相消
a = 0;
g = -2;
dg = 2;
left = exp(a)*g;
right = exp(a)*dg;
fprintf('terms = %g %g\n',left,right)
fprintf('sum = %g\n',left+right)

%% 【38】 固定的函数值与变化的函数
a = 3;
h = 6;
dh = -1;
fixed = -h/a^2;
vary = (a*dh-h)/a^2;
fprintf('value = %g\n',h/a)
fprintf('fixed = %.6f\n',fixed)
fprintf('vary = %.6f\n',vary)
fprintf('change = %.6f\n',dh/a)

%% 【39】 两个读数确定一条切线
a = 4;
f = 2;
df = -3;
y = (a-1)*f;
m = f+(a-1)*df;
b = y-m*a;
fprintf('point = %g %g\n',a,y)
fprintf('m = %g\nb = %g\n',m,b)
fprintf('T(4) = %g\n',m*a+b)

%% 【40】 由一阶关系求二阶值
x = 1;
f = 3;
p = x^2+1;
df = p*f;
ddf = 2*x*f+p*df;
fprintf('df = %g\nddf = %g\n',df,ddf)
fprintf('check = %g\n',(2*x+p^2)*f)

%% 【41】 交换分子和分母
x = 3;
u = x-1;
g = 4; dg = -1;
p = g+u*dg;
a = (g-u*dg)/g^2;
b = (u*dg-g)/u^2;
fprintf('%.4g %.4g %.4g\n',p,a,b)
fprintf('sum = %g\n',a*g^2+b*u^2)

%% 【42】 用相同的左右两点验四式
F = @(x) 6-x;
Y = @(x) [x.^3.*F(x); F(x)./x.^3; ...
    x.^3./F(x); (2+x.*F(x))./sqrt(x)];
h = 1e-5;
d = (Y(4+h)-Y(4-h))/(2*h);
ref = [32; -5/128; 40; -13/8];
fprintf('  exact      estimate\n')
fprintf('%10.7f %11.7f\n',[ref d].')

%% 【43】 从切点回代外点
u = sort(roots([1 -4 3])).';
a = u-1;
y = (a-2)./(a+1);
m = 3./(a+1).^2;
b = y-m.*a;
v = m*0.5+b;
fprintf('a  y        m         b    T\n')
fprintf('%1g %2g %8.6g %9g %4g\n',[a;y;m;b;v])

%% 【44】 两支曲线上的平行切线
p = [3 1]; q = [1 2];
[s,t] = polyder(p,q);
a = [-4 0];
y = polyval(p,a)./polyval(q,a);
m = polyval(s,a)./polyval(t,a);
b = y-m.*a;
fprintf(' a   y slope intercept\n')
fprintf('%2g %3g %5g %9g\n',[a;y;m;b])

%% 【45】 在 x = 0 处只取四个数
p = [5 0 0 0 0 -7 0 3 -2];
q = [6 0 0 -1 0 0 4 5];
f = polyval(p,0);
df = polyval(polyder(p),0);
g = polyval(q,0);
dg = polyval(polyder(q),0);
fprintf('%g %g %g %g\n',f,df,g,dg)
fprintf('slope = %g\n',(df*g-f*dg)/g^2)

%% 【46】 指数项在 x = 0 处的贡献
n = @(x) 3-x+2*x.^2+2*x.*exp(x);
d = @(x) 2+4*x-x.^2-3*x.*exp(x);
q = @(x) n(x)./d(x);
h = 10.^(-1:-1:-4);
k = (q(h)-q(-h))./(2*h);
fprintf('h       slope\n')
fprintf('%.4f %12.8f\n',[h;k])

%% 【47】 功率变化的两项来源
u = 12; i = 0.8;
du = -0.25; di = 0.04;
a = du*i; b = u*di;
fprintf('P = %.2f W\n',u*i)
fprintf('U term = %.2f W/s\n',a)
fprintf('I term = %.2f W/s\n',b)
fprintf('sum = %.2f W/s\n',a+b)

%% 【48】 调高电压后功率的变化
u = 5; i = 0.6; k = -0.15;
s = i+u*k;
h = 0.02;
estimate = s*h;
model = (u+h)*(i+k*h)-u*i;
fprintf('slope = %g W/V\n',s)
fprintf('estimate = %g W\n',estimate)
fprintf('deltaP (linear I) = %g W\n',model)

%% 【49】 两个阻值下的分压灵敏度
r = [3 9];
v = @(x) 12*x./(3+x);
k = 36./(3+r).^2;
h = 0.1;
delta = v(r+h)-v(r);
fprintf('R V    k estimate   actual\n')
fprintf('%1g %1g %4g %8g %8.6f\n', ...
    [r;v(r);k;h*k;delta])

%% 【50】 帧率和每帧字节数
rate = 2400; bytes = 10;
dr = 120; db = -0.6;
a = dr*bytes; b = rate*db;
fprintf('load = %g B/s\n',rate*bytes)
fprintf('terms = %g %g B/s^2\n',a,b)
fprintf('sum = %g B/s^2\n',a+b)

%% 【51】 把三个因子取成同一个函数
x = [0 log(2)];
t = exp(x);
f = 2*t-1;
s = 3*f.^2.*(2*t);
y = 24*t.^3-24*t.^2+6*t;
fprintf('exp(x) cube slope expanded\n')
fprintf('%6g %4g %5g %8g\n',[t;f.^3;s;y])

%% 【52】 从相邻两项生成下一行
c = 1;
for n = 1:5
    c = [c 0]+[0 c];
    fprintf('%d:',n)
    fprintf(' %d',c)
    fprintf('\n')
end
p = conv([1 0 -1],[1 0 0 2]);
for n = 1:4
    p = polyder(p);
end
fprintf('order 4 at 1 = %g\n',polyval(p,1))

%% 【53】 逐次更新指数项前的系数
p = [1 -1 0];
for n = 1:5
    p = p+[0 polyder(p)];
    ref = [1 2*n-1 n*(n-2)];
    fprintf('%d: %d %d %d  %d\n', ...
        n,p,isequal(p,ref))
end

%% 【54】 两个倒数的允许输入
x = [-2 0 1 2 3];
g = x.^2-4;
a = nan(size(x)); b = a;
j = g~=0;
a(j) = -2*x(j)./g(j).^2;
k = x~=0;
b(k) = -3*x(k).^(-4);
fprintf(' x reciprocal      power\n')
fprintf('%2g %10.6g %10.6g\n',[x;a;b])
