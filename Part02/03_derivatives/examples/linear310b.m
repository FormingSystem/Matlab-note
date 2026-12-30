%% 【01】 U19　指数的内层斜率
x = 0;
dx = 0.15;
m = -exp(-x/5)/5;
dy = m*dx;
fprintf('slope = %+.8f\n',m)
fprintf('dy    = %+.8f\n',dy)

%% 【02】 U20　余弦的负步长
x = 1/12;
dx = -0.01;
m = -2*pi*sin(2*pi*x);
dy = m*dx;
fprintf('slope = %+.8f\n',m)
fprintf('dy    = %+.8f\n',dy)

%% 【03】 U21　根式的分母
x = 3;
dx = -0.2;
m = x/sqrt(16+x^2);
dy = m*dx;
fprintf('slope = %+.8f\n',m)
fprintf('dy    = %+.8f\n',dy)

%% 【04】 U22　商式的限制
x = 4;
dx = 0.04;
m = -5/(x-2)^2;
dy = m*dx;
fprintf('slope = %+.8f\n',m)
fprintf('dy    = %+.8f\n',dy)

%% 【05】 U23　下降中的抛物线
f = @(u) u.^2-3*u+4;
x = 1;
dx = 0.5;
m = 2*x-3;
change = f(x+dx)-f(x);
dy = m*dx;
fprintf('dx     = %+.6f\n',dx)
fprintf('change = %+.6f\n',change)
fprintf('dy     = %+.6f\n',dy)

%% 【06】 U24　向左读三次曲线
f = @(u) 2+u-u.^3;
x = 1;
dx = -0.5;
m = 1-3*x^2;
change = f(x+dx)-f(x);
dy = m*dx;
fprintf('dx     = %+.6f\n',dx)
fprintf('change = %+.6f\n',change)
fprintf('dy     = %+.6f\n',dy)

%% 【07】 U25　根式向左的改变量
f = @(u) 1+sqrt(2*u-1);
x = 1;
dx = -0.375;
m = 1/sqrt(2*x-1);
change = f(x+dx)-f(x);
dy = m*dx;
fprintf('dx     = %+.6f\n',dx)
fprintf('change = %+.6f\n',change)
fprintf('dy     = %+.6f\n',dy)

%% 【08】 U26　指数曲线向上弯
f = @(u) 1+exp(u-1);
x = 1;
dx = 0.5;
m = exp(x-1);
change = f(x+dx)-f(x);
dy = m*dx;
fprintf('dx     = %+.6f\n',dx)
fprintf('change = %+.6f\n',change)
fprintf('dy     = %+.6f\n',dy)

%% 【09】 U27　四次式的余项
f = @(u) u.^4-2*u+3;
x = 1;
dx = [0.10 0.02];
m = 4*x^3-2;
change = f(x+dx)-f(x);
dy = m*dx;
gap = abs(change-dy);
fprintf('  dx   change       dy  abs_err\n')
tab = [dx;change;dy;gap];
fprintf('%.2f %8.5f %8.5f %.2e\n',tab)

%% 【10】 U28　指数增量的估计
f = @(u) exp(3*(u-1));
x = 1;
dx = [0.10 0.02];
m = 3*exp(3*(x-1));
change = f(x+dx)-f(x);
dy = m*dx;
gap = abs(change-dy);
fprintf('  dx   change       dy  abs_err\n')
tab = [dx;change;dy;gap];
fprintf('%.2f %8.5f %8.5f %.2e\n',tab)

%% 【11】 U29　根式的两个负增量
f = @(u) sqrt(10-u);
x = 1;
dx = [0.10 0.02];
m = -1/(2*sqrt(10-x));
change = f(x+dx)-f(x);
dy = m*dx;
gap = abs(change-dy);
fprintf('  dx   change       dy  abs_err\n')
tab = [dx;change;dy;gap];
fprintf('%.2f %8.5f %8.5f %.2e\n',tab)

%% 【12】 U30　分式的二次项抵消
f = @(u) 1./(u.^2+3);
x = 1;
dx = [0.10 0.02];
m = -2*x/(x^2+3)^2;
change = f(x+dx)-f(x);
dy = m*dx;
gap = abs(change-dy);
fprintf('  dx   change       dy  abs_err\n')
tab = [dx;change;dy;gap];
fprintf('%.2f %8.5f %8.5f %.2e\n',tab)

%% 【13】 U31　靠近整数的四次幂
f = @(u) u.^4;
a = 3;
x = 3.002;
m = 4*a^3;
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【14】 U32　略大于五的分母
f = @(u) 1./u;
a = 5;
x = 5.01;
m = -1/a^2;
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【15】 U33　相邻完全立方数
f = @(u) nthroot(u,3);
a = 216;
x = 215;
m = 1/(3*f(a)^2);
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【16】 U34　平方根的基点
f = @(u) sqrt(u);
a = 81;
x = 80.8;
m = 1/(2*f(a));
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【17】 U35　负指数的估计
f = @(u) exp(u);
a = 0;
x = -0.04;
m = exp(a);
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【18】 U36　余弦的一度之差
f = @(u) cos(u);
a = pi/3;
x = deg2rad(61);
m = -sin(a);
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【19】 U37　对数的近似式
f = @(u) log(u);
a = 1;
x = 0.97;
m = 1/a;
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【20】 U38　开方后的末位
f = @(u) sqrt(u);
a = 25;
x = 25.05;
m = 1/(2*sqrt(a));
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【21】 U39　倒数的近似式
f = @(u) 1./u;
a = 20;
x = 20.1;
m = -1/a^2;
approx = f(a)+m*(x-a);
value = f(x);
err = approx-value;
fprintf('approx = %.9f\n',approx)
fprintf('value  = %.9f\n',value)
fprintf('error  = %+.4e\n',err)

%% 【22】 U40　三条曲线共用一条切线
x = [-1/6 1/3];
L = 1+3*x;
f = (1+x).^3;
g = exp(3*x);
h = 1+log(1+3*x);
err = abs([f;g;h]-L);
fprintf('       x       f       g       h\n')
fprintf('%8.4f %7.4f %7.4f %7.4f\n',[x;err])
