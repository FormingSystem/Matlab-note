%% 【01】 L45、L46　积与商的对数导数
x = 0.5;
f = @(t) (t^2+1)^2*(t^3+3)^3;
g = @(t) exp(-2*t)*cos(t)^2/(t^2+2);
r = 4*x/(x^2+1)+9*x^2/(x^3+3);
s = -2-2*tan(x)-2*x/(x^2+2);
d = [f(x)*r g(x)*s];
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.4f %10.4f\n';
fprintf(fmt,[45 46;d;q(f) q(g)])

%% 【02】 L47、L48　平方根与三次根
x = 2;
f = @(t) sqrt((t-1)/(t^2+3));
g = @(t) sqrt(t*exp(2-t))*(t+2)^(1/3);
r = 1/(2*(x-1))-x/(x^2+3);
s = 1/(2*x)-1/2+1/(3*(x+2));
d = [f(x)*r g(x)*s];
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[47 48;d;q(f) q(g)])

%% 【03】 L49、L50　指数也随底数改变
x = 2;
f = @(t) t^(2*t);
g = @(t) t^(2/t);
a = f(x)*2;
b = g(x)*2/x^2;
d = [a*(1+log(x)) b*(1-log(x))];
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id   slope   check   fixed\n')
fmt = '%3d %7.3f %7.3f %7.3f\n';
fprintf(fmt,[49 50;d;q(f) q(g);a b])

%% 【04】 L51、L52　三角指数与根式底数
x = 1.5;
f = @(t) t^cos(t);
g = @(t) sqrt(t)^(2*t+1);
r = -sin(x)*log(x)+cos(x)/x;
s = log(x)+(2*x+1)/(2*x);
d = [f(x)*r g(x)*s];
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[51 52;d;q(f) q(g)])

%% 【05】 L53、L54　以三角函数为底
x = 0.6;
f = @(t) cos(t)^(2*t);
g = @(t) sin(t)^log(2*t);
r = 2*log(cos(x))-2*x*tan(x);
s = log(sin(x))/x+log(2*x)*cot(x);
d = [f(x)*r g(x)*s];
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[53 54;d;q(f) q(g)])

%% 【06】 L55、L56　对数在幂的哪一层
x = 2;
f = @(t) t^log(3*t);
g = @(t) log(t)^sin(t);
r = (log(x)+log(3*x))/x;
s = cos(x)*log(log(x))+sin(x)/(x*log(x));
d = [f(x)*r g(x)*s];
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[55 56;d;q(f) q(g)])

%% 【07】 L57　隐式对数关系
x = 2;
y = 0;
F = @(u,v) v-log((u^2+v^2)/4);
d = 2*x/(x^2+y^2-2*y);
h = 1e-4;
solveY = @(u) fzero(@(v) F(u,v),[-1 1]);
q = (solveY(x+h)-solveY(x-h))/(2*h);
fprintf('residual = %g\n',F(x,y))
fprintf('slope = %.7f\n',d)
fprintf('check = %.7f\n',q)

%% 【08】 L58　同一横坐标的两条分支
x = [2 2];
y = [1 3];
r = (x-1).^2-(y-2).^2;
d = (x-1)./(y-2);
fprintf(' x  y  r  slope\n')
fprintf('%2d %2d %2d %5d\n',[x;y;r;d])

%% 【09】 L59　对数的高阶导数
x = 5;
n = 1:5;
d = (-1).^(n-1).*factorial(n-1)./(x-3).^n;
v = zeros(size(n));
v(1) = 1/(x-3);
for k = 2:5
    v(k) = -(k-1)*v(k-1)/(x-3);
end
fprintf(' n    formula   recurrence\n')
fprintf('%2d %10.5f %12.5f\n',[n;d;v])

%% 【10】 L60　多项式乘对数
a = 1;
b = 0;
for k = 5:-1:1
    b = a+k*b;
    a = k*a;
end
x = 3;
fprintf('a = %d   b = %d\n',a,b)
fprintf('sixth = %g\n',a/x)
fprintf('check = %g\n',factorial(5)/x)

%% 【11】 L61　原点附近的对数差商
h = [-1e-3 1e-3 -1e-17 1e-17];
z = 1+3*h;
a = log(z)./h;
b = log1p(3*h)./h;
fprintf('     h one    direct     log1p\n')
fmt = '%6.0e %3d %9.6f %9.6f\n';
fprintf(fmt,[h;z==1;a;b])

%% 【12】 L62　底数从下方趋于一
n = [10 1000 1e6 1e18];
z = 1-2./n;
a = z.^n;
b = exp(n.*log1p(-2./n));
fprintf('     n one     power     log1p\n')
fmt = '%6.0e %3d %9.6f %9.6f\n';
fprintf(fmt,[n;z==1;a;b])
fprintf('limit = %.6f\n',exp(-2))

%% 【13】 L63、L64　线性输入和指数输入
x = 0.2;
f = @(t) asin(3*t);
g = @(t) asec(exp(2*t));
d = [3/sqrt(1-9*x^2) 2/sqrt(exp(4*x)-1)];
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[63 64;d;q(f) q(g)])

%% 【14】 L65、L66　根号和平方作内层
x = [3 -1];
f = @(t) atan(sqrt(t-2));
g = @(t) atan(2*t^2);
a = x(1);
b = x(2);
r = 1/(2*(a-1)*sqrt(a-2));
s = 4*b/(1+4*b^4);
h = 1e-5;
q = @(u,t) (u(t+h)-u(t-h))/(2*h);
fprintf(' id   x     slope     check\n')
fmt = '%3d %3d %9.5f %9.5f\n';
fprintf(fmt,[65 66;x;r s;q(f,a) q(g,b)])

%% 【15】 L67、L68　平方在外和根号在内
x = 0.25;
f = @(t) atan(2*t)^2;
g = @(t) acos(sqrt(2*t));
r = 4*atan(2*x)/(1+4*x^2);
s = -1/sqrt(2*x*(1-2*x));
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[67 68;r s;q(f) q(g)])

%% 【16】 L69、L70　乘积与对数复合
x = 0.4;
f = @(t) asin(t)*log(3*t);
g = @(t) log(atan(t^2));
r = log(3*x)/sqrt(1-x^2)+asin(x)/x;
s = 2*x/((1+x^4)*atan(x^2));
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[69 70;r s;q(f) q(g)])
x = -0.4;
old = q(g);
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf('old %10.6f  new %10.6f\n',old,q(g))

%% 【17】 L71、L72　指数与反正切的复合
x = 0.5;
f = @(t) exp(asin(2*t^2));
g = @(t) atan(t-sqrt(t+2));
r = f(x)*4*x/sqrt(1-4*x^4);
u = sqrt(x+2);
s = (1-1/(2*u))/(1+(x-u)^2);
h = 1e-5;
q = @(v) (v(x+h)-v(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[71 72;r s;q(f) q(g)])

%% 【18】 L73、L74　负半轴上的符号
x = [-4 4];
a = acot(x/2)+acot(2./x);
C = @(u) pi/2-atan(u);
b = C(x/2)+C(2./x);
d = -2./(abs(x).*sqrt(x.^2-4));
fprintf('  x   M/pi   C/pi     slope\n')
fmt = '%3d %6.2f %6.2f %9.6f\n';
fprintf(fmt,[x;a/pi;b/pi;d])

%% 【19】 L75、L76　消去两项和保留两层根号
x = 0.5;
f = @(t) t*asin(t/2)+sqrt(4-t^2);
g = @(t) acos(asin(t/2));
r = asin(x/2);
s = -1/(sqrt(4-x^2)*sqrt(1-r^2));
h = 1e-5;
q = @(u) (u(x+h)-u(x-h))/(2*h);
fprintf(' id      slope      check\n')
fmt = '%3d %10.6f %10.6f\n';
fprintf(fmt,[75 76;r s;q(f) q(g)])

%% 【20】 L77、L78　对数商与反正切
f = @(t) atan(t/2)+log(sqrt((t-2)/(t+2)));
g = @(t) atan(sqrt((2-t)/(2+t)));
x = [-3 1];
r = 4*x(1)^2/(x(1)^4-16);
s = -1/(2*sqrt(4-x(2)^2));
h = 1e-5;
q = @(u,t) (u(t+h)-u(t-h))/(2*h);
fprintf(' id   x     slope     check\n')
fmt = '%3d %3d %9.5f %9.5f\n';
fprintf(fmt,[77 78;x;r s;q(f,-3) q(g,1)])

%% 【21】 L79　导数过零的位置
f = @(t) sqrt(4-t.^2).*asin(t/2);
d = @(t) 1-t.*asin(t/2)./sqrt(4-t.^2);
a = fzero(d,[0 1.99]);
x = [0 a-0.1 a a+0.1];
fprintf('      x      f       d\n')
fmt = '%7.4f %7.4f %8.4f\n';
fprintf(fmt,[x;f(x);d(x)+0])

%% 【22】 L80　导数变号和曲线谷底
x = [-1 0 1 2 3];
u = x.^2-2*x;
y = atan(u);
d = (2*x-2)./(1+u.^2);
fprintf(' x      y       d\n')
fprintf('%2d %7.4f %7.4f\n',[x;y;d])

%% 【23】 L81　由余弦反求角度
x = [-0.6 0.6];
y = acos(x);
d = -1./sin(y);
h = 1e-5;
q = (acos(x+h)-acos(x-h))/(2*h);
fprintf('   x    angle   slope   check\n')
fmt = '%4.1f %7.4f %7.4f %7.4f\n';
fprintf(fmt,[x;y;d;q])

%% 【24】 L82　同一个正割值的两种反解
x = [-2 2];
b = asec(x);
a = b;
a(x<0) = 2*pi-b(x<0);
u = 1./(x.*sqrt(x.^2-1));
v = 1./(abs(x).*sqrt(x.^2-1));
fprintf(' x  a/pi  b/pi     da     db\n')
fmt = '%2d %5.3f %5.3f %6.3f %6.3f\n';
fprintf(fmt,[x;a/pi;b/pi;u;v])
fprintf('both pass: %d\n', ...
    all(abs(sec([a b])-[x x])<1e-12))

%% 【25】 L83　原导数为零的反例
h = [1 1e-3 1e-6];
a = h.^3./h;
b = nthroot(h,3)./h;
fprintf('     h     cube     root\n')
fprintf('%6g %8g %8.1f\n',[h;a;b])

%% 【26】 L84　先由输出反查输入
x = [2 7];
y = [7 9];
m = [2/5 1/3];
target = 7;
fprintf(' x  y   slope   inverse\n')
fprintf('%2d %2d %7.4f %8.4f\n',[x;y;m;1./m])
fprintf('target = %d   dx/dy = %.1f\n', ...
    target,1/m(y==target))

%% 【27】 L85　先解方程再求倒数
f = @(t) t+exp(2*t);
h = 1e-5;
y = 1+[-h 0 h];
x = arrayfun(@(s) fzero(@(t) f(t)-s, ...
    [-1 1]),y);
d = 1/(1+2*exp(2*x(2)));
fprintf('   y           x\n')
fprintf('%.5f   %+.8f\n',[y;x])
fprintf('slope = %.7f\n',d)
fprintf('check = %.7f\n',(x(3)-x(1))/(2*h))

%% 【28】 L86　用区间固定反函数分支
f = @(t) t.^3+2*sin(t)+3*cos(t);
I = [-0.25 0.25];
h = 1e-5;
invF = @(s) fzero(@(t) f(t)-s,I);
a = invF(3);
m = 3*a^2+2*cos(a)-3*sin(a);
q = (invF(3+h)-invF(3-h))/(2*h);
fprintf('range = %.4f to %.4f\n',f(I))
fprintf('input near zero: %d\n',abs(a)<1e-12)
fprintf('slope = %.7f\n',1/m)
fprintf('check = %.7f\n',q)

%% 【29】 L87　变底变指数时两项的贡献
x = 0.5;
f = 1+x^2;
g = sin(x);
y = f^g;
a = g*f^(g-1)*2*x;
b = log(f)*y*cos(x);
u = @(t) (1+t^2)^sin(t);
h = 1e-5;
q = (u(x+h)-u(x-h))/(2*h);
fprintf('value = %.6f\n',y)
fprintf('base  = %.6f\n',a)
fprintf('power = %.6f\n',b)
fprintf('sum %.6f  check %.6f\n',a+b,q)

%% 【30】 L88　三类幂的两项对照
x = 0.5;
f = [x 2 sin(x)];
g = [4 x 2*x];
u = [1 0 cos(x)];
v = [0 1 2];
a = g.*f.^(g-1).*u;
b = log(f).*f.^g.*v;
fprintf('    base    power      sum\n')
fmt = '%8.5f %8.5f %8.5f\n';
fprintf(fmt,[a;b;a+b])
