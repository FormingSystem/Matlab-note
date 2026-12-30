%% 【01】 H01～H03　从零点到负输入
x = [-log(3) 0 log(3)];
fprintf('   x       sh      ch      th\n')
fprintf('%6.3f %7.4f %7.4f %7.4f\n', ...
    [x;sinh(x);cosh(x);tanh(x)])

%% 【02】 H04～H06　倒数与反函数
x = [-3 0 3];
r = NaN(size(x));
k = x~=0;
r(k) = csch(x(k));
fprintf(' x      sh    csch   asinh\n')
fprintf('%2d %7.3f %7.3f %7.3f\n', ...
    [x;sinh(x);r;asinh(x)])
fprintf('sech(1)  = %.3f\n',sech(1))
fprintf('acosh(1) = %.3f\n',acosh(1))

%% 【03】 H07～H08　反查两个系数
x = [-log(2) 0 log(2)];
f = 6*sinh(x)+2*cosh(x);
g = 4*exp(x)-2*exp(-x);
p = exp(2*x)+3*exp(-2*x);
q = 4*cosh(2*x)-2*sinh(2*x);
fprintf('   f      g      p      q\n')
fprintf('%5.2f  %5.2f  %5.2f  %5.2f\n', ...
    [f;g;p;q])

%% 【04】 H09～H10　保留对数的输入限制
x = [-2 0.5 2];
k = x>0;
y = NaN(size(x));
z = y;
y(k) = sinh(log(x(k)));
z(k) = cosh(2*log(x(k)));
q = (x.^2+x.^(-2))/2;
fprintf('   x     sh     ch   ratio\n')
fprintf('%4.1f %6.3f %6.3f %6.3f\n',[x;y;z;q])

%% 【05】 H11～H14　和差两路复原指数
x = [-1 0 1 20];
c = cosh(x);
s = sinh(x);
fprintf('  x   sum       diff    ref\n')
fprintf('%3d %8.2g %8.2g %8.2g\n', ...
    [x;c+s;c-s;exp(-x)])

%% 【06】 H15～H16　差的公式中间的符号
x = [0 1 -1];
y = [0 1 1];
s = sinh(x).*cosh(y);
t = cosh(x).*sinh(y);
p = cosh(x).*cosh(y);
q = sinh(x).*sinh(y);
fprintf(' x  y    s-t     p-q     p+q\n')
fprintf('%2d %2d %7.3f %7.3f %7.3f\n', ...
    [x;y;s-t;p-q;p+q])

%% 【07】 H17～H18　原式有定义吗
x = [0 1 20];
y = [0 2 21];
a = NaN(size(x));
k = x~=0;
a(k) = coth(x(k)).^2-csch(x(k)).^2;
t = tanh(x);
u = tanh(y);
b = (t-u)./(1-t.*u);
fprintf(' x    diff   ratio  direct\n')
fprintf('%2d %7.3f %7.3f %7.3f\n', ...
    [x;a;b;tanh(x-y)])

%% 【08】 H19～H20　倍角与小量
x = [1 1e-9];
y = 2*sinh(x).*cosh(x);
p = cosh(2*x)-1;
q = 2*sinh(x).^2;
fprintf('    x      sh2     diff   square\n')
fprintf('%5g %8.2g %8.2g %8.2g\n',[x;y;p;q])

%% 【09】 H21～H23　对数和实数次幂
u = [0.25 1 4];
x = log(u);
t = tanh(x);
r = (1-t)./(1+t);
z = (cosh(x)-sinh(x)).^0.5;
fprintf('  u     th       r    power\n')
fprintf('%4g %7.4f %7.4f %7.4f\n',[u;t;r;z])

%% 【10】 H24～H25　用输入符号选择分支
x = [atanh(-4/5) acosh(13/5) -acosh(13/5)];
fprintf('   sh    ch  csch  sech  coth\n')
fprintf('%5.2f %5.2f %5.2f %5.2f %5.2f\n', ...
    [sinh(x);cosh(x);csch(x);sech(x);coth(x)])

%% 【11】 H27　两侧极限和大输入
x = [-0.01 0.01];
fprintf('    x      coth     csch\n')
fprintf('%6.2f %9.3f %9.3f\n', ...
    [x;coth(x);csch(x)])
u = [3 800];
r = sinh(u)./exp(u);
q = (1-exp(-2*u))/2;
fprintf('  u      ratio  scaled\n')
fprintf('%3d %9.6f %9.6f\n',[u;r;q])

%% 【12】 H28　对照五个斜率
x = -1;
h = 1e-5;
f = @(t) [cosh(t);tanh(t); ...
    csch(t);sech(t);coth(t)];
v = f(x);
d = [sinh(x);v(4)^2;-v(3)*v(5); ...
    -v(4)*v(2);-v(3)^2];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' formula    central\n')
fprintf('%9.6f %10.6f\n',[d q].')

%% 【13】 H29～H31　反查得到哪个输入
x = [-2 0 2 20];
a = asinh(sinh(x));
b = acosh(cosh(x));
c = atanh(tanh(x));
fprintf(' x  backS  backC  backT\n')
fprintf('%2d %6.2f %6.2f %6.2f\n',[x;a;b;c])

%% 【14】 H34　负输入与分母符号
x = [-2 -0.5 0.5 2];
h = 1e-5;
f = @(u) acsch(u);
q = (f(x+h)-f(x-h))/(2*h);
p = -1./(x.*sqrt(x.^2+1));
d = -1./(abs(x).*sqrt(x.^2+1));
fprintf('    x     diff   no_abs   abs\n')
fprintf('%5.1f %7.3f %7.3f %7.3f\n',[x;q;p;d])
