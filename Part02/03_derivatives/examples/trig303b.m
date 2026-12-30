%% 【01】 水平振子的方向
w = 1; t = 5*pi/6;  % 向右为正，t 用秒，w 用 rad/s
x = -6*sin(t);
v = -6*cos(t);
a = 6*sin(t);
fprintf('+ right\nw = %g rad/s\nx = %.5f cm\n',w,x)
fprintf('v = %.5f cm/s\n',v)
fprintf('a = %.5f cm/s^2\n',a)
fprintf('a + w^2*x = %g cm/s^2\n',a+w^2*x)

%% 【02】 第一次通过平衡位置
t0 = atan(3/4);  % 向下为正
t = t0 + [0 pi/2 pi];
s = -3*cos(t)+4*sin(t);
v = 3*sin(t)+4*cos(t);
a = 3*cos(t)-4*sin(t);
fprintf('+ down\nt(s)    s(cm) v(cm/s) a(cm/s^2)\n')
fprintf('%.5f %5.2f %7.2f %9.2f\n',[t;s;v;a])
fprintf('max |s^2+v^2-25| = %.3g\n', ...
    max(abs(s.^2+v.^2-25)))

%% 【03】 摆臂伸出量的角度灵敏度
a = pi/6;
x = @(q) 1.2*sin(q);
d = 1.2*cos(a);
h = 0.001;
fprintf('x = %.6f m\n',x(a))
fprintf('dx/dq = %.6f m/rad\n',d)
fprintf('estimate = %.6f mm\n',1000*d*h)
fprintf('change = %.6f mm\n', ...
    1000*(x(a+h)-x(a)))

%% 【04】 斜率为零的功率设定
u = 0.75;
b = atan(u);
t = [0 b-0.01 b b+0.01 pi/2];
g = cos(t)+u*sin(t);
P = 12./g;
d = 12*(sin(t)-u*cos(t))./g.^2;
fprintf('rad     W        W/rad\n')
fprintf('%.5f %8.5f %9.5f\n',[t;P;d])

%% 【05】 正弦自变量与分母配对
x = [-1e-2 -1e-4 1e-4 1e-2];
y = sin(7*x)./(5*x);
fprintf('  x        ratio      error\n')
fprintf('%7g %10.8f %10.3g\n',[x;y;y-7/5])

%% 【06】 分母中的圆周率
x = [-1e-2 -1e-5 1e-5 1e-2];
y = sin(2*x)./sin(pi*x);
fprintf('  x        ratio\n')
fprintf('%7g %12.9f\n',[x;y])
fprintf('2/pi = %.9f\n',2/pi)

%% 【07】 两个正弦各自配对
t = [-1e-2 -1e-4 1e-4 1e-2];
a = sin(4*t)./(4*t);
b = sin(3*t)./(3*t);
y = sin(4*t)./sin(3*t);
fprintf('  t         ratio     regroup\n')
fprintf('%7g %10.8f %10.8f\n',[t;y;4*a./(3*b)])

%% 【08】 分母少一个幂
x = [-1e-2 -1e-4 1e-4 1e-2];
y = sin(5*x).^2./(2*x);
fprintf('  x        ratio       ratio/x\n')
fprintf('%7g %10.7f %10.6f\n',[x;y;y./x])

%% 【09】 一个会舍入成零的差
x = [1e-2 1e-5 1e-8 1e-9 -1e-9];
s = sin(2*x);
c = cos(2*x);
a = (s-s.*c)./x.^2;
p = s.*(1-c)./x.^2;
b = 2*s.*(sin(x)./x).^2;
fprintf('     x   direct factored    half\n')
fprintf('%6g %8.3g %8.3g %7.3g\n', ...
    [x;a;p;b])

%% 【10】 正割与常数相减
x = [1e-2 1e-5 1e-9 -1e-9];
a = (1-sec(3*x))./(5*x);
b = -2*sin(1.5*x).^2./(5*x.*cos(3*x));
fprintf('  x         direct    half\n')
fprintf('%7g %11.6g %11.6g\n',[x;a;b])

%% 【11】 正切换成正弦和余弦
x = [-1e-2 -1e-4 1e-4 1e-2];
a = tan(4*x)./(3*x);
b = sin(4*x)./(3*x.*cos(4*x));
fprintf('  x        tan        sin/cos\n')
fprintf('%7g %10.8f %10.8f\n',[x;a;b])

%% 【12】 分母是正切
t = [-1e-2 -1e-4 1e-4 1e-2];
a = sin(3*t)./tan(5*t);
b = sin(3*t).*cos(5*t)./sin(5*t);
fprintf('theta       ratio     rewrite\n')
fprintf('%7g %10.8f %10.8f\n',[t;a;b])

%% 【13】 提出分母中的一次因子
x = [-1e-2 -1e-4 1e-4 1e-2];
d = 2*x.^2-3;
y = sin(5*x)./(2*x.^3-3*x);
fprintf('  x        d          ratio\n')
fprintf('%7g %10.8f %10.8f\n',[x;d;y])

%% 【14】 两个因子共用平方分母
t = [-1e-2 -1e-4 1e-4 1e-2];
a = sin(4*t)./(4*t);
b = sin(7*t)./(7*t);
r = sin(4*t).*sin(7*t)./(2*t.^2);
fprintf('  t        direct     product\n')
fprintf('%7g %10.7f %10.7f\n',[t;r;14*a.*b])

%% 【15】 分母中两项同阶
t = [-1e-2 -1e-4 1e-4 1e-2];
q = tan(2*t)./t;
d = 3+q;
r = sin(2*t)./(3*t+tan(2*t));
fprintf('theta        d        ratio\n')
fprintf('%7g %10.8f %10.8f\n',[t;d;r])

%% 【16】 内外两层正弦
x = [-1e-2 -1e-4 1e-4 1e-2];
u = 3*sin(x);
a = sin(u)./u;
r = csc(2*x).*sin(u);
fprintf('  x          sin(u)/u    ratio\n')
fprintf('%7g %10.8f %10.8f\n',[x;a;r])

%% 【17】 用半角公式保留二阶项
x = [1e-2 1e-5 1e-9 -1e-9];
a = (cos(3*x)-1)./(4*x.^2);
b = -0.5*(sin(1.5*x)./x).^2;
fprintf('  x        direct    half\n')
fprintf('%7g %10.8f %10.8f\n',[x;a;b])

%% 【18】 正弦里面是平方
x = [-1e-2 -1e-4 1e-4 1e-2];
u = 3*x.^2;
r = sin(u)./(2*x);
fprintf('  x        u         ratio\n')
fprintf('%7g %9.3g %11.8f\n',[x;u;r])

%% 【19】 在非零角处识别公因子
h = [-1e-3 -1e-6 1e-6 1e-3];
x = pi/3+h;
d = sin(x)-sqrt(3)*cos(x);
r = (tan(x)-sqrt(3))./d;
fprintf('  h         ratio     sec\n')
fprintf('%7g %10.8f %10.8f\n',[h;r;sec(x)])

%% 【20】 先查实际偏移量
h = [-1e-3 -1e-6 1e-6 1e-3 1e-17];
x = -2+h;
u = x+2;
r = nan(size(x));
k = u~=0;
r(k) = sin(2*u(k))./(x(k).^2+x(k)-2);
fprintf('h      x+2       ratio\n')
fprintf('%7g %9.3g %11.8f\n',[h;u;r])

%% 【21】 余弦导数的四步循环
x = pi/6;
c = cos(x); s = sin(x);
cycle = [c -s -c s];
n = [0 1 2 3 101];
k = mod(n,4)+1;
fprintf('n    index   value\n')
fprintf('%3d    %d   %9.6f\n',[n;k;cycle(k)])

%% 【22】 一次因子与余弦的高阶导数
x = [0 pi/2 pi];
v = -x.*cos(x)-38*sin(x);
a = 1; b = 0; c = 0; d = 0;
for k = 1:38
    next = [c a+d -a c-b];
    a = next(1); b = next(2);
    c = next(3); d = next(4);
end
w = (a*x+b).*cos(x)+(c*x+d).*sin(x);
fprintf('  x         formula     recur\n')
fprintf('%.4f %9.5f %9.5f\n',[x;v;w])

%% 【23】 将三角试解代回方程
x = [0 pi/2 pi/4];
A = 1; B = 1;
y = A*sin(x)+B*cos(x);
d = A*cos(x)-B*sin(x);
dd = -y;
lhs = dd-3*d+2*y;
rhs = 4*sin(x)-2*cos(x);
fprintf('  x         left      right\n')
fprintf('%.4f %9.5f %9.5f\n',[x;lhs;rhs])

%% 【24】 远处与原点附近
x = [-1e-2 1e-2 1e-4 10 100 1000];
y = x.*sin(3./x);
fprintf('  x         value      bound\n')
fprintf('%7g %10.7f %10.5g\n',[x;y;abs(x)])

%% 【25】 检验导数恒等式
x = [-pi/3 pi/4 2*pi/3];
s = sin(x); c = cos(x);
a = -1-cot(x).^2;
b = -c./s.^2;
u = 1-2*cot(x); v = csc(x);
du = 2*v.^2; dv = -v.*cot(x);
w = (du.*v-u.*dv)./v.^2;
r = [a+v.^2;b-dv;w-c-2*s];
fprintf('max abs error\n')
fprintf('%.3g\n',max(abs(r),[],2))

%% 【26】 半圆与三角形的面积比
t = [0.4 0.04 0.004 0.0004];
r = 8*sin(t/2);
h = 8*cos(t/2);
A = pi*r.^2/2;
B = r.*h;
fprintf('angle       A/B       A/(A+B)\n')
fprintf('%7g %10.7f %10.7f\n',[t;A./B;A./(A+B)])

%% 【27】 弦长与弧长
t = [0.5 0.05 0.005 0.0005];
d = 12*sin(t/2);
s = 6*t;
fprintf('angle       d/s        s/d\n')
fprintf('%7g %10.8f %10.8f\n',[t;d./s;s./d])

%% 【28】 根式分母中的绝对值
x = [-1e-3 -1e-9 1e-9 1e-3];
d = 1-cos(4*x);
a = nan(size(x));
k = d>0;
a(k) = -3*x(k)./sqrt(d(k));
b = -3*x./(sqrt(2)*abs(sin(2*x)));
fprintf('  x         direct     half\n')
fprintf('%7g %10.7f %10.7f\n',[x;a;b])
