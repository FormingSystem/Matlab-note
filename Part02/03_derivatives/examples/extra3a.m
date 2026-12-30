%% 【01】 X01 两条切线围成的等边三角形
t = [-1 1]*sqrt(3)/2;
y = 2-t.^2;
m = -2*t;
b = y-m.*t;
u = -b./m;
base = u(2)-u(1);
side = sqrt(u.^2+b(1)^2);
fprintf('       t   x_base     side\n')
fprintf('%8.5f %8.5f %8.5f\n',[t;u;side])
fprintf('base = %.5f\n',base)

%% 【02】 X02 同一点处的公切线
x = [0.5 1 1.5];
f = x.^3-2*x+2;
g = 3*x.^2-5*x+3;
lineY = 1+(x-1);
z = [x;f;g;lineY];
fprintf('   x      f      g   line\n')
fprintf('%4.1f %6.3f %6.3f %6.3f\n',z)

%% 【03】 X03 抛物线两条切线的交点
a = 2; b = -3; c = 4;
t = [-1 3];
y = a*t.^2+b*t+c;
m = 2*a*t+b;
d = y-m.*t;
u = (d(2)-d(1))/(m(1)-m(2));
v = m*u+d;
mid = (t(1)+t(2))/2;
fprintf('x = %g, midpoint = %g\n',u,mid)
fprintf('y1 = %g, y2 = %g\n',v)

%% 【04】 X04 含余切的分式与原式禁点
x = [pi/12 pi/6];
h = 1e-5;
F = @(u) sin(2*u).^2./(1+cot(2*u)) + ...
    cos(2*u).^2./(1+tan(2*u));
q = (F(x+h)-F(x-h))/(2*h);
d = -2*cos(4*x);
fprintf(' x(rad)      diff   formula\n')
fprintf('%7.4f %9.5f %9.5f\n',[x;q;d])

%% 【05】 X05 差商定义的函数再求导
a = pi/6;
h = [1e-2 1e-3 1e-4];
g = @(u) sec(2*u);
num = g(a+h)-2*g(a)+g(a-h);
q = num./h.^2;
d = 4*g(a)*(tan(2*a)^2+g(a)^2);
fprintf('h(rad)     second\n')
fprintf('%6.4f %10.5f\n',[h;q])
fprintf('formula = %.5f\n',d)

%% 【06】 X06 从立方根差商反求系数
a = 18; b = 27;
x = [-1e-2 1e-2 1e-18];
v = a*x+b;
r = nthroot(v,3);
raw = (r-3)./x;
alt = a./(r.^2+3*r+9);
fprintf('       x    direct    factored\n')
fprintf('%8.0e %9.5f %11.5f\n',[x;raw;alt])

%% 【07】 X07 反三角函数的主值与双曲恒等式
x = [-1 0 1 10];
u = 2*x;
s = tanh(u);
L = asin(s);
R = atan(sinh(u));
fprintf('  x    asin(rad)    atan(rad)\n')
fprintf('%3d %12.9f %12.9f\n',[x;L;R])
fprintf('last tanh == 1: %d\n',s(end)==1)

%% 【08】 X08 沿切线向前的车灯光线
p = [1 -150 -10000];
t = sort(roots(p)).';
y = t.^2/100;
dx = 75-t;
hitY = y+t.*dx/50;
z = [t;y;dx;hitY];
fprintf(' t(m)  y(m) dx(m)  hitY(m)\n')
fprintf('%5.0f %5.0f %5.0f %8.0f\n',z)

%% 【09】 X09 四次三角幂的高阶导数
x = pi/24;
n = 1:4;
d = (8.^n/4).*cos(8*x+n*pi/2);
A = 1/4; B = 0;
r = zeros(size(n));
for k = n
    tmp = 8*B;
    B = -8*A;
    A = tmp;
    r(k) = A*cos(8*x)+B*sin(8*x);
end
fprintf('n    formula    updated\n')
fprintf('%d %10.5f %10.5f\n',[n;d;r])

%% 【10】 X10 将根式的增量换成横坐标增量
a = 4;
h = [-0.01 0.01 1e-4 1e-16];
x = a+h;
s = sqrt(2*x+1);
b = sqrt(2*a+1);
q = (x.^2-a^2)./(s-b);
v = (x+a).*(s+b)/2;
fprintf('     x-a       raw   reduced\n')
fprintf('%8.0e %9.5f %9.5f\n',[x-a;q;v])

%% 【11】 X11 抛物线内切圆的圆心与整圆检查
b = 5/2;
x = [-2 -sqrt(3) 0 sqrt(3) 2];
low = b-sqrt(4-x.^2);
gap = low-x.^2/2;
fprintf('       x      low      gap\n')
fprintf('%8.5f %8.5f %8.5f\n',[x;low;gap])
