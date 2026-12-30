%% 【01】 两次对三角复合式求导
x = pi/6;
h = 1e-4;
f = @(t) sin(cos(2*t));
u = cos(2*x);
v = -2*sin(2*x);
d = cos(u)*v;
dd = -sin(u)*v^2-4*u*cos(u);
q = (f(x+h)-f(x-h))/(2*h);
r = (f(x+h)-2*f(x)+f(x-h))/h^2;
fprintf('       first      second\n')
fprintf('%12.6f%12.6f\n',[d q;dd r])

%% 【02】 根式的四次幂
x = 4;
h = 1e-4;
f = @(t) (2+sqrt(t))^4;
u = 2+sqrt(x);
d = 2*u^3/sqrt(x);
dd = 3*u^2/x-u^3/x^(3/2);
q = (f(x+h)-f(x-h))/(2*h);
r = (f(x+h)-2*f(x)+f(x-h))/h^2;
fprintf('       first      second\n')
fprintf('%12.6f%12.6f\n',[d q;dd r])

%% 【03】 三角函数的平方根
x = pi/6;
h = 1e-4;
f = @(t) sqrt(sin(t));
u = sin(x);
d = cos(x)/(2*sqrt(u));
dd = -sqrt(u)/2-cos(x)^2/(4*u^(3/2));
q = (f(x+h)-f(x-h))/(2*h);
r = (f(x+h)-2*f(x)+f(x-h))/h^2;
fprintf('       first      second\n')
fprintf('%12.6f%12.6f\n',[d q;dd r])

%% 【04】 负指数嵌入指数函数
x = 0;
h = 1e-4;
f = @(t) exp(exp(-t));
u = exp(-x);
d = -u*exp(u);
dd = u*(1+u)*exp(u);
q = (f(x+h)-f(x-h))/(2*h);
r = (f(x+h)-2*f(x)+f(x-h))/h^2;
fprintf('       first      second\n')
fprintf('%12.6f%12.6f\n',[d q;dd r])

%% 【05】 三为底的指数曲线
f = @(t) 3^t;
x = 1;
h = 1e-5;
y = f(x);
m = y*log(3);
q = (f(x+h)-f(x-h))/(2*h);
b = y-m*x;
fprintf('y = %.6f   m = %.6f\n',y,m)
fprintf('b = %.6f   q = %.6f\n',b,q)

%% 【06】 立方项在根号里面
f = @(t) sqrt(5+4*t^3);
x = 1;
h = 1e-5;
y = f(x);
m = 6*x^2/y;
q = (f(x+h)-f(x-h))/(2*h);
b = y-m*x;
fprintf('y = %.6f   m = %.6f\n',y,m)
fprintf('b = %.6f   q = %.6f\n',b,q)

%% 【07】 两层正弦的切线
f = @(t) sin(sin(2*t));
x = pi/2;
h = 1e-5;
u = sinpi(2*x/pi);
y = sin(u);
m = cos(u)*cospi(2*x/pi)*2;
q = (f(x+h)-f(x-h))/(2*h);
b = y-m*x;
fprintf('y = %.6f   m = %.6f\n',y,m)
fprintf('b = %.6f   q = %.6f\n',b,q)

%% 【08】 一次因子和指数因子
f = @(t) t*exp(-2*t^2);
x = 1;
h = 1e-5;
y = f(x);
m = (1-4*x^2)*exp(-2*x^2);
q = (f(x+h)-f(x-h))/(2*h);
b = y-m*x;
fprintf('y = %.6f   m = %.6f\n',y,m)
fprintf('b = %.6f   q = %.6f\n',b,q)

%% 【09】 一个周期内的全部水平切点
a = asin(0.5);
x = sort([a pi-a pi/2 3*pi/2]);
y = sin(x).^2-sin(x);
d = (2*sin(x)-1).*cos(x);
ok = abs(d)<1e-14;
fprintf('    x/pi        y   flat\n')
fprintf('%8.4f%9.4f%7d\n',[x/pi;y;ok])

%% 【10】 与给定直线垂直的切线
k = -3/2;
m = -1/k;
x = ((2/m)^2-1)/4;
y = sqrt(4*x+1);
d = 2/y;
fprintf('x = %.2f  y = %.2f\n',x,y)
fprintf('m = %.6f   k*d = %.2f\n',m,k*d)

%% 【11】 外层导数的求值位置
x = [-1 2];
df = [7 5];
g2 = -1;
dg2 = -3;
i = find(x==g2);
fprintf('outer at %d: %d\n',g2,df(i))
fprintf('chain = %d\n',df(i)*dg2)
fprintf('same x = %d\n',df(x==2)*dg2)

%% 【12】 只给定一点的函数值与导数
x = 1;
f = 4;
df = -3;
u = 9-2*f;
du = -2*df;
d = du/(2*sqrt(u));
fprintf('x = %g   u = %g   du = %g\n',x,u,du)
fprintf('slope = %.3f\n',d)

%% 【13】 交换两个函数的调用次序
x = [1 2 3];
f = [3 1 2];
g = [2 3 1];
df = [5 -1 4];
dg = [-2 7 3];
i = find(x==1);
j = find(x==g(i));
k = find(x==f(i));
fprintf('   u  outer inner  slope\n')
M = [g(i) df(j) dg(i) df(j)*dg(i); ...
     f(i) dg(k) df(i) dg(k)*df(i)];
fprintf('%4d%7d%6d%7d\n',M.')

%% 【14】 再次调用同一个函数
x = [1 2 3];
f = [3 1 2];
g = [2 3 1];
df = [5 -1 4];
dg = [-2 7 3];
i = find(x==2);
j = find(x==3);
a = df(x==f(i))*df(i);
b = dg(x==g(j))*dg(j);
fprintf('f at %d, %d: %d\n',x(i),f(i),a)
fprintf('g at %d, %d: %d\n',x(j),g(j),b)

%% 【15】 幂在输入端和输出端
p = 3;
x = 2;
h = 1e-5;
f = @(t) t+1;
df = @(t) 1;
F = @(t) f(t^p);
G = @(t) f(t)^p;
a = df(x^p)*p*x^(p-1);
b = p*f(x)^(p-1)*df(x);
q = (F(x+h)-F(x-h))/(2*h);
r = (G(x+h)-G(x-h))/(2*h);
fprintf('    derivative    check\n')
fprintf('%14.5f%9.5f\n',[a b;q r])

%% 【16】 指数在输入端和输出端
x = 0;
h = 1e-5;
f = @(t) 3*t-1;
df = @(t) 3;
F = @(t) f(exp(2*t));
G = @(t) exp(2*f(t));
a = df(exp(2*x))*2*exp(2*x);
b = 2*df(x)*exp(2*f(x));
q = (F(x+h)-F(x-h))/(2*h);
r = (G(x+h)-G(x-h))/(2*h);
fprintf('    derivative    check\n')
fprintf('%14.5f%9.5f\n',[a b;q r])

%% 【17】 参数改变斜率，截距不变
k = [-2 0 2];
f0 = 4;
df0 = -1;
ddf0 = 3;
dg = k+df0;
ddg = k.^2+ddf0;
m = k*f0+df0;
fprintf('   k  dg ddg   m   b\n')
fprintf('%4d%4d%4d%4d%4d\n', ...
    [k;dg;ddg;m;f0*ones(size(k))])

%% 【18】 三层调用各取一个导数
x = [0 2 5];
h0 = 2;
g2 = 5;
dh = 3;
dg = -4;
df = [7 8 6];
d = df(x==g2)*dg*dh;
fprintf('0 -> %d -> %d\n',h0,g2)
fprintf('slope = %d\n',d)

%% 【19】 二阶导数中重复出现的项
x = 1;
h = 1e-4;
f = @(u) u^2+u;
df = @(u) 2*u+1;
ddf = @(u) 2;
F = @(t) t*f(2*t^2);
u = 2*x^2;
d = f(u)+4*x^2*df(u);
dd = 12*x*df(u)+16*x^3*ddf(u);
r = (F(x+h)-2*F(x)+F(x-h))/h^2;
fprintf('first = %.6f\n',d)
fprintf('second = %.6f\n',dd)
fprintf('check = %.6f\n',r)

%% 【20】 同一个函数连续用三次
x = 0;
f = @(t) -2*t+t^2;
df0 = -2;
F = @(t) f(2*f(3*f(t)));
d = 6*df0^3;
h = 1e-5;
q = (F(x+h)-F(x-h))/(2*h);
fprintf('slope = %g\n',d)
fprintf('check = %.5f\n',q)

%% 【21】 乘法夹在三层调用之间
x = 1;
nodes = [2 3 4];
y = [3 4 5];
d = [1 -2 3];
u = y(nodes==2*x);
du = d(nodes==2*x)*2;
v = y(nodes==x*u);
dv = d(nodes==x*u)*(u+x*du);
w = y(nodes==x*v);
dw = d(nodes==x*v)*(v+x*dv);
fprintf('   value   slope\n')
fprintf('%8d%8d\n',[u v w;du dv dw])
