%% 【01】 E107 立方根近似的两端
gap = @(x) 1+x-nthroot(1+3*x,3)-0.1;
a = fzero(gap,[-1/3 0]);
b = fzero(gap,[0 1]);
z = [a b];
l = sign(gap(z-1e-5));
r = sign(gap(z+1e-5));
fprintf('   boundary   L   R\n')
fprintf('%11.7f %3d %3d\n',[z;l;r])

%% 【02】 E108 一个负的输入增量
x = 2;
dx = -0.1;
f = @(z) z.^3-3*z+2;
dy = (3*x^2-3)*dx;
change = f(x+dx)-f(x);
fprintf('dy      %7.3f\n',dy)
fprintf('change  %7.3f\n',change)
fprintf('rest    %7.3f\n',change-dy)

%% 【03】 E109 拱形开孔的面积公差
w = 40;
b = 0.2;
A = @(x) 20*x+pi*x.^2/8;
d = (20+pi*w/4)*b;
z = A(w+[-b b])-A(w);
fprintf('estimate %8.4f\n',d)
fprintf('ends %8.4f %8.4f\n',z)
fprintf('pass %d\n',max(abs(z))<=10.29)

%% 【04】 E113 两个相近根式的差
x = [1e-3 1e-8];
a = sqrt(4+tan(x));
b = sqrt(4+sin(x));
p = (a-b)./x.^3;
v = sin(x/2)./(x/2);
q = (sin(x)./x).*v.^2./(2*(a+b).*cos(x));
fprintf('    x    direct   rewrite\n')
fprintf('%5g %9.6f %9.6f\n',[x;p;q])

%% 【05】 E116 切线截距的平方和
x = [1 -1 -1 1];
y = 3*sqrt(3)*[1 1 -1 -1];
p = nthroot(x,3);
q = nthroot(y,3);
a = 4*p;
b = 4*q;
d = hypot(a,b);
fprintf('    a       b   length\n')
fprintf('%5.1f %7.3f %8.3f\n',[a;b;d])

%% 【06】 T1 光电传感器脉冲
ms = [1 3 5];
t = ms*1e-3;
tc = 3e-3;
tau = 2e-3;
h = 0.01e-3;
V = @(s) 2./cosh((s-tc)/tau).^2;
v = V(t);
u = (t-tc)/tau;
d = -2*v.*tanh(u)/tau;
q = (V(t+h)-V(t-h))/(2*h);
fprintf('ms    V      V/s    err_V/s\n')
fprintf('%2d %5.3f %8.3f %9.5f\n', ...
    [ms;v;d;abs(q-d)])

%% 【07】 T2 分压测阻误差
U = [1650 3200 3290];
R = @(v) 1000*v./(3300-v);
mid = R(U);
est = 3300000./(3300-U).^2*10;
lo = R(U-10)-mid;
ok = U+10<3300;
hi = nan(size(U));
hi(ok) = R(U(ok)+10)-mid(ok);
fprintf('单位 Ω\n')
fprintf('   mid     est       lo      hi\n')
fprintf('%6g %7g %8.6g %7.2f\n', ...
    [mid;est;lo;hi])
