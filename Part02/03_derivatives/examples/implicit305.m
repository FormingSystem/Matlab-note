%% 【01】 同一个横坐标的两个点
F = @(x,y) x.^2+y.^2-25;
x = [3 3 3];
y = [4 -4 3];
r = F(x,y);
fprintf(' x   y    F\n')
fprintf('%2d %3d %4d\n',[x;y;r])

%% 【02】 只对允许的输入开方
x = [-6 -5 3 5 6];
ok = abs(x)<=5;
u = NaN(size(x));
u(ok) = sqrt(25-x(ok).^2);
v = -u;
fprintf(' x ok  upper  lower\n')
fprintf('%2d %2d %6g %6g\n',[x;ok;u;v])

%% 【03】 竖线与叶形线的三个交点
x = 2;
y = [-2-sqrt(6) -2+sqrt(6) 4];
r = x^3+y.^3-9*x*y;
fprintf('        y    abs(F)\n')
fprintf('%9.5f  %8.1e\n',[y;abs(r)])

%% 【04】 把两点代回导数关系
x = [3 3];
y = [4 -4];
m = -x./y;
b = y-m.*x;
e = 2*x+2*y.*m;
fprintf(' y    slope     b  err\n')
fprintf('%2d %8.3f %6.2f %3g\n',[y;m;b;e])

%% 【05】 用显式分支验算两条斜率
x = 3;
h = 1e-4;
u = @(t) sqrt(25-t.^2);
q = (u(x+h)-u(x-h))/(2*h);
d = -x/u(x);
fprintf('       rule     check\n')
fprintf('up %9.5f %9.5f\n',d,q)
fprintf('dn %9.5f %9.5f\n',-d,-q)

%% 【06】 验点之后再除
x = [3 0 5 3];
y = [4 5 0 3];
on = x.^2+y.^2==25;
A = 2*x; B = 2*y;
use = on & B~=0;
vertical = on & B==0 & A~=0;
m = NaN(size(x));
m(use) = -A(use)./B(use);
fprintf('x y on vert slope\n')
fprintf('%d %d %2d %4d %5g\n', ...
    [x;y;on;vertical;m])

%% 【07】 叶形线上的切点和交叉点
x = [4.5 2 0];
y = [4.5 4 0];
A = 3*x.^2-9*y;
B = 3*y.^2-9*x;
m = NaN(size(x));
ok = B~=0;
m(ok) = -A(ok)./B(ok);
fprintf('  x   y     A     B    m\n')
fprintf('%3g %3g %5g %5g %4g\n',[x;y;A;B;m])

%% 【08】 水平切点的三个检查
x = nthroot(54,3);
y = x^2/3;
r = x^3+y^3-9*x*y;
A = 3*x^2-9*y;
B = 3*y^2-9*x;
fprintf('x y   %.6f %.6f\n',x,y)
fprintf('abs(F)  %.2e\n',abs(r))
fprintf('abs(A)  %.2e\n',abs(A))
fprintf('B       %.6f\n',B)

%% 【09】 一次只改一个坐标
F = @(x,y) x.^3+y.^3-9*x.*y;
x = 2; y = 4;
h = [0.1 0.01 0.001];
a = (F(x+h,y)-F(x-h,y))./(2*h);
b = (F(x,y+h)-F(x,y-h))./(2*h);
fprintf('   h        A        B\n')
fprintf('%5g %9.5f %8.5f\n',[h;a;b])

%% 【10】 内层角的变化与乘积的两项
x = [0 pi/2];
y = [0 pi/4];
u = x+2*y;
F = sin(u)-y.^2.*cos(x);
A = cos(u)+y.^2.*sin(x);
B = 2*cos(u)-2*y.*cos(x);
m = -A./B;
miss = -cos(u)./B;
fprintf(' abs(F)    slope     miss\n')
fprintf('%7.1e %9.5f %8.5f\n', ...
    [abs(F);m;miss])

%% 【11】 用原方程检查候选切线
F = @(x,y) sin(x+2*y)-y.^2.*cos(x);
x = pi/2; y = pi/4;
m = (y^2-1)/2;
h = [0.1 0.01 0.001];
good = abs(F(x+h,y+m*h)./h);
bad = abs(F(x+h,y-0.5*h)./h);
fprintf('    h     good      bad\n')
fprintf('%5g %9.5f %8.5f\n',[h;good;bad])

%% 【12】 网格上的行和列
x = [-1 0 1 2];
y = [-1 0 1];
[X,Y] = meshgrid(x,y);
Z = X.^2+4*Y.^2-5;
fprintf('size %d by %d\n',size(Z))
fprintf('x=%g y=%g F=%g\n', ...
    X(3,1),Y(3,1),Z(3,1))
disp(Z)

%% 【13】 用两个方向向量检查垂直
x = 1; y = 1;
A = 2*x; B = 8*y;
t = [B -A];
n = [A B];
fprintf('t = [%g %g]\n',t)
fprintf('n = [%g %g]\n',n)
fprintf('dot = %g\n',dot(t,n))
fprintf('slopes = %g %g\n', ...
    t(2)/t(1),n(2)/n(1))

%% 【14】 上支和下支的二阶导数
x = [1 1 0];
y = [2 -2 17^(1/4)];
m = -x.^3./y.^3;
q = -3*(x.^2+y.^2.*m.^2)./y.^3;
simple = -51*x.^2./y.^7;
fprintf(' x    y       m       q\n')
fprintf('%2d %5.2f %7.3f %8.5f\n', ...
    [x;y;m;q])
fprintf('err %.1e\n',max(abs(q-simple)))

%% 【15】 沿同一支取三个等距点
f = @(x) (17-x.^4).^(1/4);
x = 1;
h = [0.1 0.01 0.001 1e-9];
q = (f(x+h)-2*f(x)+f(x-h))./h.^2;
exact = -51/128;
fprintf('    h       d2   abs(err)\n')
fprintf('%5g %9.5f %9.2e\n', ...
    [h;q;abs(q-exact)])

%% 【16】 T1 先检查配对再求斜率
x = [3 4]; y = [4;-3];
F = @(s,t) s.^2+t.^2-25;
wrong = F(x,y);
disp(wrong)
x = x(:); y = y(:);
assert(isequal(size(x),size(y)))
r = F(x,y);
assert(all(r==0 & y~=0))
m = -x./y;
fprintf('x y  F     slope\n')
fprintf('%d %2d %d %9.5f\n',[x y r m].')

%% 【17】 T2 左右两点能否分属两支
h = [0.5 0.25 0.125];
u = sqrt(1+h.^2);
mixed = (-u-2+u)./h.^2;
upper = (u-2+u)./h.^2;
fprintf('    h  mixed    upper\n')
fprintf('%5g %6.1f %9.6f\n', ...
    [h;mixed;upper])
fprintf('factor %g %g\n', ...
    abs(mixed(2:end)./mixed(1:end-1)))
