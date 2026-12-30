%% 【01】 I37 同一条直线的两个切点
x = [1 -1];
y = [1 -1];
r = y.^2-x.^4.*(2-x.^2);
m = (4*x.^3-3*x.^5)./y;
b = y-m.*x;
fprintf(' x   y   r   m   b\n')
fprintf('%2d  %2d  %2d  %2d  %2d\n',[x;y;r;m;b])
f = @(u) u.^2.*sqrt(2-u.^2);
h = 1e-5;
q = (f(1+h)-f(1-h))/(2*h);
fprintf('upper at 1: %.7f\n',q)

%% 【02】 I38 过指定点的切线和水平切线
x = [3 8/3 8/3];
y = [-1 1 -1].*x.*sqrt(4-x);
m = x.*(8-3*x)./(2*y)+0;
b = y-m.*x;
fprintf('      x       y    m      b\n')
fmt = '%7.3f %7.3f %4.1f %6.3f\n';
fprintf(fmt,[x;y;m;b])
u = 1e-6;
fprintf('near 0: %.4f %.4f\n',sqrt(4-u)*[1 -1])

%% 【03】 I39 椭圆上支和下支的二阶导数
y = [2 -2];
d = -16./(9*y.^3);
h = 1e-3;
f = @(u) y.*sqrt(1-u.^2/9);
q = (f(h)-2*f(0)+f(-h))/h^2;
fprintf(' y      second       check\n')
fprintf('%2d %11.6f %11.6f\n',[y;d;q])

%% 【04】 I40 交叉项对二阶导数的贡献
x = [1 -1];
y = [1 -1];
D = x+3*y;
m = -(2*x+y)./D;
d = -(2+2*m+3*m.^2)./D;
s = -35./D.^3;
fprintf(' x       m        d        s\n')
fmt = '%2d %7.3f %8.5f %8.5f\n';
fprintf(fmt,[x;m;d;s])
fprintf('omit 2*m: %.5f\n',d(1)+2*m(1)/D(1))

%% 【05】 I41 同一横坐标上的两支
x = 0;
y = [0 pi];
m = 2*sin(x)./cos(y)+0;
d = (2*cos(x)+sin(y).*m.^2)./cos(y);
fprintf('    y/pi       m      d\n')
fprintf('%8.0f %7.0f %6.0f\n',[y/pi;m;d])
fprintf('cos(pi/2) = %.3g\n',cos(pi/2))
fprintf('cospi(0.5) = %g\n',cospi(0.5))

%% 【06】 I42 三次方与实数立方根
x = [2 1];
f = @(u) nthroot((u.^3-6)/2,3);
y = f(x);
d = -3*x./y.^5;
h = 1e-4;
q = (f(x+h)-2*y+f(x-h))/h^2;
fprintf(' x       y        d        q\n')
fmt = '%2d %7.3f %8.4f %8.4f\n';
fprintf(fmt,[x;y;d;q])

%% 【07】 I43 指数项的第二次求导
x = 0;
y = 1;
E = exp(y);
D = 2*x+E;
m = -2*y/D;
d = -(4*m+E*m^2)/D;
fprintf('first  = %.7f\n',m)
fprintf('second = %.7f\n',d)
fprintf('omit E*m^2: %.7f\n',-4*m/D)
fprintf('check  = %.7f\n',4/exp(2))

%% 【08】 I44 从原方程找纵坐标
x = 1;
y = 0;
D = 2*x+3*y^2;
m = -(2*x+2*y)/D;
d = -(2+4*m+6*y*m^2)/D;
u = [-1e-3 1e-3];
v = y+m*u+d*u.^2/2;
z = x+u;
r = z.^2+2*z.*v+v.^3-1;
fprintf('y = %g  m = %g  d = %g\n',y,m,d)
fprintf('  step     residual\n')
fprintf('%+.3f    %+.2e\n',[u;r])

%% 【09】 I45 两个横坐标上的水平切点
x = [-1 1];
p = x.^3-3*x;
fprintf('shift   x      z1      z2\n')
for k = [0 3]
    w = sqrt(9+4*(p+k));
    z = [(5-w)/2;(5+w)/2];
    fprintf('%5d %3d %7.3f %7.3f\n',[k k;x;z])
    fprintf('points = %d\n',2*nnz(z>0))
end

%% 【10】 I46 区分水平切点与交叉点
x = [0 1 1 2 0 2];
y = [2 1 sqrt(3) 2 0 0];
r = y.^2.*(4-y.^2)-3*x.^2.*(x-2).^2;
A = -12*x.*(x-2).*(x-1);
B = 4*y.*(2-y.^2);
flat = abs(r)<1e-12 & A==0 & B~=0;
fprintf(' x       y        B  flat\n')
fmt = '%2d %7.3f %8.3f %5d\n';
fprintf(fmt,[x;y;B;flat])

%% 【11】 I47 双纽线的四个水平切点
x = sqrt(6)*[-1 -1 1 1];
y = sqrt(2)*[-1 1 -1 1];
r = x.^2+y.^2;
err = r.^2-16*(x.^2-y.^2);
A = 4*x.*(r-8);
B = 4*y.*(r+8);
flat = abs(err)<1e-12 & abs(A)<1e-12 & B~=0;
fprintf('       x        y   flat\n')
fprintf('%8.4f %8.4f %6d\n',[x;y;flat])
fprintf('lines = %d\n',numel(unique(y(flat))))

%% 【12】 I48 平移椭圆在顶点处的切线
u = [9/5 3];
v = [8/5 0];
A = u/9;
B = v/4;
p = A.*u+B.*v;
fprintf('     A      B  pass  vertical\n')
fmt = '%6.3f %6.3f %5d %9d\n';
fprintf(fmt,[A;B;abs(p-1)<1e-12;B==0])
fprintf('last x = %.0f\n',1+1/A(end))

%% 【13】 I49 双曲线中的减号
u = [5 -4];
v = [9/4 0];
A = u/16;
B = -v/9+0;
p = A.*u+B.*v;
wrong = A.*u-B.*v;
fprintf('      A      B  test   wrong\n')
fmt = '%7.4f %6.2f %5.2f %7.3f\n';
fprintf(fmt,[A;B;p;wrong])
fprintf('last x = %.0f\n',-2+1/A(end))

%% 【14】 I50 两个截距的和
u = [0 1 2 3 4];
v = 4-u;
ok = u>0 & v>0;
X = 4*u(ok);
Y = 4*v(ok);
fprintf('  u    X    Y   sum\n')
fmt = '%3d %4d %4d %5d\n';
fprintf(fmt,[u(ok);X;Y;X+Y])
fprintf('excluded = %d\n',nnz(~ok))

%% 【15】 I51 半径方向与切向
x = [1 3 -2];
y = [5 1 -4];
u = x+2;
v = y-1;
p = u.*(-v)+v.*u;
fprintf(' x   y  radius   dot\n')
fmt = '%2d  %2d  %6.1f %5d\n';
fprintf(fmt,[x;y;hypot(u,v);p])

%% 【16】 I52 负数输入的实数分支
x = [-8 8];
t = nthroot(x,3);
y = t.^2;
m = 2*x./(3*y.^2);
fprintf(' x    y         m\n')
fprintf('%2d %4d %9.5f\n',[x;y;m])
z = (-8)^(2/3);
fprintf('power real = %d\n',isreal(z))
fprintf('zero gives NaN = %d\n',isnan(0/0))

%% 【17】 I53 经过圆心的两条直线
r = [2 1];
a = [1 1];
b = [-1 0];
u = -b.*r./hypot(a,b);
y = a.*r./hypot(a,b);
p = u.*a+y.*b;
fprintf('     x      y    r   dot\n')
fmt = '%6.3f %6.3f %4.1f %5.1f\n';
fprintf(fmt,[1+u;y;hypot(u,y);p])
fprintf('u = 0 line: b = %g\n',b(end))

%% 【18】 I54 过同一点的两族圆
a = 2;
b = 2;
u = [0 a*b^2/(a^2+b^2)];
y = [0 a^2*b/(a^2+b^2)];
s = u.^2+y.^2;
r1 = s-a*u;
r2 = s-b*y;
p = (2*u-a).*(2*u)+2*y.*(2*y-b);
fprintf(' x   y  r1  r2  dot\n')
fmt = '%2d %3d %3d %3d %4d\n';
fprintf(fmt,[1+u;y;r1;r2;p])

%% 【19】 I55 两个开口方向
c = [1 1 -1 -1];
u = [-1 1 -1 1];
y = c.*u.^2;
k = u.^2+2*y.^2;
m = 2*c.*u;
n = -u./(2*y);
fprintf(' x   y   k     m     n   mn\n')
fmt = '%2d %3d %3d %5.1f %5.1f %4.1f\n';
fprintf(fmt,[1+u;y;k;m;n;m.*n])

%% 【20】 I56 正交检验能否漏掉水平线
c = [1 -1 0];
x = [1 1 sqrt(5)];
y = c.*x.^4;
b = x.^2+4*y.^2;
p = (-4*c.*x.^3).*x+4*y;
fprintf('     x     y    b     dot\n')
fmt = '%6.3f %5.1f %4.1f %7.2f\n';
fprintf(fmt,[x;y;b;p])
fprintf('last y = %g\n',y(end))

%% 【21】 I57 具有共同焦点的两条曲线
u = 15/4*[-1 -1 1 1];
v = sqrt(63)/4*[-1 1 -1 1];
E = u.^2/25+v.^2/9;
H = u.^2/9-v.^2/7;
p = u.^2/(25*9)-v.^2/(9*7);
fprintf('     x      y   E   H  dot0\n')
fmt = '%6.2f %6.2f %3.0f %3.0f %5d\n';
fprintf(fmt,[1+u;v;E;H;abs(p)<1e-12])

%% 【22】 I58 由交角确定系数
x = 1;
c = 1;
d = -5/6;
a = nthroot(6,3);
u = nthroot(x+d,3);
y = 2/(x+c);
m = -2/(x+c)^2;
n = a/(3*u^2);
fprintf('a = %.7f\n',a)
fprintf('y1 = %.6f  y2 = %.6f\n',y,a*u)
fprintf('m = %.2f  n = %.2f\n',m,n)
fprintf('product = %.6f\n',m*n)

%% 【23】 I59 固定温度下的体积灵敏度
a = 2;
b = 0.5;
P = 3;
V = 2;
K = (P+a/V^2)*(V-b);
D = P+a/V^2-2*a*(V-b)/V^3;
s = -(V-b)/D;
p = @(v) K./(v-b)-a./v.^2;
h = 1e-4;
q = (p(V+h)-p(V-h))/(2*h);
fprintf('RT = %.4f\n',K)
fprintf('dV/dP = %.7f L/atm\n',s)
fprintf('dP/dV = %.7f atm/L\n',q)
fprintf('product = %.7f\n',q*s)

%% 【24】 I60 方程没有实点
[x,y] = meshgrid(0:0.1:4,-2:0.1:2);
u = x-2;
F = u.^2+u.*y+y.^2+1;
[lo,k] = min(F(:));
fprintf('min = %.1f\n',lo)
fprintf('x = %g  y = %g\n',x(k),y(k))
fprintf('zeros = %d\n',nnz(F==0))
fprintf('near 2: %d\n',nnz(abs(F-2)<1e-12))

%% 【25】 I61 两条平行的切线
x = sqrt(7)*[-1 1];
y = [0 0];
m = -(2*x-y)./(2*y-x);
b = y-m.*x;
fprintf('      x       m       b\n')
fprintf('%7.3f %7.3f %7.3f\n',[x;m;b])
fprintf('same slope: %d\n',m(1)==m(2))
same = m(1)==m(2) && b(1)==b(2);
fprintf('same line: %d\n',same)

%% 【26】 I62 法线上的第二个交点
t = [0 -26/31];
x = 1-t;
y = 3+5*t;
r = x.^2-x.*y+y.^2-7;
p = y-3+5*(x-1);
ok = abs(r)<1e-12 & abs(p)<1e-12;
fprintf('     t       x       y  ok\n')
fmt = '%6.3f %7.3f %7.3f %3d\n';
fprintf(fmt,[t;x;y;ok])
fprintf('second = (%g,%g)/31\n',31*x(2),31*y(2))

%% 【27】 I63 指定斜率选出哪一支
x = sqrt(3/2)*[-1 1];
y = -2*x;
w = x.*y;
r = w.^2+w-6;
A = (2*w+1).*y;
B = (2*w+1).*x;
m = -A./B;
fprintf('     x      y    xy    m  ok\n')
fmt = '%6.3f %6.3f %5.1f %4.1f %3d\n';
fprintf(fmt,[x;y;w;m;abs(r)<1e-12])

%% 【28】 I64 两条过外点的切线
m = [0 2/3];
b = 2-8*m;
x = -4*m.*b./(1+4*m.^2)+0;
y = m.*x+b;
r = x.^2+4*y.^2-16;
e = x+4*m.*y;
ok = abs(r)<1e-12 & abs(e)<1e-12;
fprintf('    m      b     x    y  ok\n')
fmt = '%5.2f %6.2f %5.1f %4.1f %3d\n';
fprintf(fmt,[m;b;x;y;ok])
fprintf('vertical min = %g\n',8^2)

%% 【29】 I65 乘去分母后要保留条件
y = [-1 0 2];
x = 2*y.^3+3*y;
m = y./(x+4*y.^3);
n = 1./(6*y.^2+3);
fprintf('  y        m        n   ok\n')
fmt = '%3d %8.5f %8.5f %4d\n';
fprintf(fmt,[y;m;n;y~=0])

%% 【30】 I66 在 x = 0 处求两阶导数
h = [1e-1 1e-2 1e-3];
f = @(x) besselj(0,2*x);
m = (f(h)-f(-h))./(2*h);
d = (f(h)-2*f(0)+f(-h))./h.^2;
fprintf('    h     first     second\n')
fmt = '%5.3f %9.5f %10.6f\n';
fprintf(fmt,[h;m;d])

%% 【31】 I67 光源与椭圆的切点
m = [2/3 -2/3];
b = 5*m;
H = m+b;
x = -4*m.*b./(1+4*m.^2);
y = m.*x+b;
r = x.^2+4*y.^2-16;
s = x+4*m.*y;
ok = abs(r)<1e-12 & abs(s)<1e-12;
fprintf('     m     H     x     y  ok\n')
fmt = '%6.3f %5.1f %5.1f %5.1f %3d\n';
fprintf(fmt,[m;H;x;y;ok])
fprintf('above: %.1f\n',H(H>0))
