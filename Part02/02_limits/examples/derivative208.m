%% 【01】 一行基点的高度与斜率
f = @(x) x.^3+2*x;
df = @(x) 3*x.^2+2;
x = [0 1 -1 2];
y = f(x);
m = df(x);
fprintf('%g %g %g\n',[x;y;m])

%% 【02】 一列步长和一行基点
f = @(x) x.^3+2*x;
x = [0 1 2];
h = [-0.1;-0.01;0.01;0.1];
q = (f(x+h)-f(x))./h;
fprintf('%d %d\n',size(q))
fprintf('%.2f %.4f %.4f %.4f\n',[h q].')

%% 【03】 两行等长时只算了三对
f = @(x) x.^3+2*x;
x = [0 1 2];
h = [-0.1 0.01 0.1];
p = (f(x+h)-f(x))./h;
d = h.';
q = (f(x+d)-f(x))./d;
fprintf('%.4f %.4f %.4f\n',p,q.')

%% 【04】 步长非零，动点却停在原处
f = @(x) x.^3+2*x;
x = 1;
h = [0.125 2^-55];
u = x+h;
q = (f(u)-f(x))./h;
fprintf('%g %g %g %g\n',[h;u==x;u-x;q])

%% 【05】 相邻差分属于哪个区间
x = [-2 -1 1 2];
y = x.^3-3*x+2;
dx = diff(x,1,2);
dy = diff(y,1,2);
m = dy./dx;
fprintf('%g %g %g %g\n', ...
    [x(1:end-1);x(2:end);dy;m])

%% 【06】 根式在端点能取值吗
x = [0 1 2 5];
y = NaN(size(x));
m = NaN(size(x));
ok = x>=1;
y(ok) = sqrt(x(ok)-1);
inside = x>1;
m(inside) = 1./(2*y(inside));
fprintf('%g %g %g\n',[x;y;m])

%% 【07】 分式要检查两个分母
f = @(x) (2-x)./(1+x);
x = [-2 -1 0 1];
h = 1;
u = x+h;
ok = x~=-1 & u~=-1;
q = NaN(size(x));
q(ok) = (f(u(ok))-f(x(ok)))/h;
fprintf('%g %g %g %g\n',[x;u;ok;q])

%% 【08】 导数值和转置后的高度
f = @(x) x.^3-3*x+2;
df = @(x) 3*x.^2-3;
a = [0 2];
y = f(a);
m = df(a);
fprintf('%g %g\n',m)
fprintf('%d %d\n',size(y.'))
fprintf('%g\n',y.')

%% 【09】 左边、右边和跨过基点的斜率
f = @(x) abs(x-1);
a = 1;
d = [1 0.125 0.0625];
L = (f(a-d)-f(a))./(-d);
R = (f(a+d)-f(a))./d;
C = (f(a+d)-f(a-d))./(2*d);
fprintf('%g %g %g %g\n',[d;L;R;C])

%% 【10】 有限步长下互不相等的差商
f = @(x) (x-1).^2;
a = 1;
d = [1 0.125 0.0625];
L = (f(a-d)-f(a))./(-d);
R = (f(a+d)-f(a))./d;
fprintf('%g %g %g\n',[d;L;R])

%% 【11】 竖直方向附近的两种符号
h = [-1 -0.125 -0.001 0.001 0.125 1];
u = nthroot(h,3);
v = u.^2;
fprintf('%g %g %g\n',[h;u./h;v./h])

%% 【12】 同一批时刻的四阶导数
t = [0 0.5 1 1.5];
s = t.^3-3*t+2;
v = 3*t.^2-3;
a = 6*t;
j = 6*ones(size(t));
b = zeros(size(t));
fprintf('%g %g %g %g %g %g\n',[t;s;v;a;j;b])

%% 【13】 用等间隔位置估计加速度
ms = 0:100:400;
t = ms/1000;
s = t.^3-3*t+2;
dt = (ms(2)-ms(1))/1000;
a = diff(s,2,2)/dt^2;
u = t(2:end-1);
fprintf('%g %.4f %.4f\n',[u;a;6*u])

%% 【14】 只改一个位置读数
ms = 0:100:400;
t = ms/1000;
s = t.^3-3*t+2;
z = s;
z(3) = z(3)+0.001;
e = diff(z-s,2,2)/0.1^2;
fprintf('%g %.4f\n',[ms(2:end-1);e])

%% 【15】 改变估计斜率的跨度
f = @(x) 1+(x.^3-3*x)/2;
a = -2:2;
d = [1/2; 1/8];
s = (f(a+d)-f(a-d))./(2*d);
fprintf('%g %.4f %.4f\n',[a;s])

%% 【16】 折线每一段的斜率
x = [-3 -2 -1 1 2 3];
y = [1 3 3 -1 -1 2];
dy = diff(y);
m = dy./diff(x);
fprintf('%g %g %g %g\n',[x(1:5);x(2:6);dy;m])

%% 【17】 在候选时刻估计生长速度
H = @(t) 15+60*t.^2./(4+t.^2);
a = [0.5 1 1.15 1.5 2 4];
h = 0.01;
v = (H(a+h)-H(a-h))/(2*h);
fprintf('%.2f %.3f\n',[a;v])

%% 【18】 同样两分钟内的读数变化
C = @(t) 100-80*2.^(-t/10);
t = [5 15 25];
r = (C(t+1)-C(t-1))/2;
fprintf('%g %.3f %.3f\n',[t;C(t);r])

%% 【19】 正弦曲线的跨点斜率
f = @(x) sin(2*x);
a = (0:4)*pi/8;
h = 0.001;
d = (f(a+h)-f(a-h))/(2*h);
q = 2*cos(2*a);
fprintf('%.4f %.5f %.5f\n',[a;d;q])

%% 【20】 指数衰减与斜率的比值
f = @(x) exp(-x);
a = [-1 0 1 2];
h = 0.001;
d = (f(a+h)-f(a-h))/(2*h);
r = d./f(a);
fprintf('%g %.5f %.5f %.6f\n',[a;f(a);d;r])

%% 【21】 对数曲线按比例选取步长
f = @(x) log(2*x);
a = [0.25 0.5 1 2 4];
h = a/100;
d = (f(a+h)-f(a-h))./(2*h);
r = a.*d;
fprintf('%g %.5f %.5f\n',[a;d;r])

%% 【22】 把一个斜率写到三个位置
k = 3; p = 4; b = 1;
x = [2 4 7];
u = @(x) k*(x-p)+b;
du = @(x) k*ones(size(x));
fprintf('%g %g %g\n',[x;u(x);du(x)])

%% 【23】 对照三个切点
x = [1 1.5 2];
f = @(x) 7+6*x-2*x.^2;
df = @(x) 6-4*x;
fprintf('%g %g %g\n',[x;f(x);df(x)])

%% 【24】 检查差商的两个输入
x = [-4 -3 0 2 3 4];
h = 1;
z = x+h;
a = abs(x)~=3;
b = a & abs(z)~=3 & z~=x;
fprintf('%g %d %d\n',[x;a;b])

%% 【25】 分别写回函数值和导数值
x = [0 1 2 5];
v = nan(size(x)); d = v;
i = x>=1; j = x>1;
v(i) = 2./(3+sqrt(x(i)-1));
a = sqrt(x(j)-1);
d(j) = -1./(a.*(3+a).^2);
fprintf('%g %.6f %.6f\n',[x;v;d])

%% 【26】 从五个位置估计加加速度
t = 1:5;
s = [0 4.5 6 7.5 12];
h = t(2)-t(1);
a = diff(s,2,2)/h^2;
ta = t(2:end-1);
j = (a(3)-a(1))/(ta(3)-ta(1));
fprintf('%g %g\n',[ta;a])
fprintf('%g %g\n',ta(2),j)

%% 【27】 同一点两侧的实立方根差商
h = [-1 -1/8 -1/64 1/64 1/8 1];
u = nthroot(h,3);
q = 2*u./h;
fprintf('%.6f %.3f %.1f\n',[h;u;q])

%% 【28】 同一左段接两种右段
h = [-1 -0.1 -0.01 0.01 0.1 1];
r = max(h,0);
q1 = 3*r./h;
q2 = 3*r.^2./h;
fprintf('%.2f %.2f %.2f\n',[h;q1;q2])

%% 【29】 把斜率换成直线倾角
m = [-2 0 2];
a = atand(m);
theta = mod(a,180);
fprintf('%g %.3f %.3f\n',[m;a;theta])
