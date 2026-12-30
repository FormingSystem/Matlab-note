%% 【01】 自然底与复合真数
f = @(x) log10(x);
g = @(x) log(4+x^2);
a = 1; b = 2;
p = [1/(a*log(10)) 2*b/(4+b^2)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [1 2;a b;p;q])

%% 【02】 配方与乘积法则
f = @(x) log(x^2+4*x+6);
g = @(x) 2*x*log(x)-2*x;
a = -1; b = 2;
p = [(2*a+4)/(a^2+4*a+6) 2*log(b)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [3 4;a b;p;q])

%% 【03】 先取对数还是先取三角值
f = @(x) sin(2*log(x));
g = @(x) log(cos(2*x)^2);
a = 2; b = pi/3;
p = [2*cos(2*log(a))/a -4*tan(2*b)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [5 6;a b;p;q])

%% 【04】 对数内外的两个分母
f = @(x) log(4/x^2);
g = @(x) 2/log(x);
a = -2; b = 0.5;
p = [-2/a -2/(b*log(b)^2)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [7 8;a b;p;q])

%% 【05】 幂函数乘指数函数与对数外的根号
f = @(x) log(x^2*exp(-3*x));
g = @(x) sqrt(3+log(x));
a = -1; b = 0.25;
p = [2/a-3 1/(2*b*g(b))];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [9 10;a b;p;q])

%% 【06】 对数的幂与根式的对数
f = @(x) log(x)^3*cos(x);
g = @(x) log(sqrt(1+3*x^2));
a = 2; b = -1;
u = log(a);
p = [3*u^2*cos(a)/a-u^3*sin(a) ...
     3*b/(1+3*b^2)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [11 12;a b;p;q])

%% 【07】 换底与正割的符号
f = @(x) log(x^2+2*x)/log(4);
g = @(x) log10(sec(2*x));
a = -3; b = pi/8;
p = [(2*a+2)/((a^2+2*a)*log(4)) ...
     2*tan(2*b)/log(10)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [13 14;a b;p;q])

%% 【08】 嵌套的对数与商
f = @(x) log(log(2*x));
g = @(x) log(x)/(2-x);
a = 1; b = 1.5;
p = [1/(a*log(2*a)) ...
     ((2-b)/b+log(b))/(2-b)^2];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [15 16;a b;p;q])

%% 【09】 异底乘积与实立方根
f = @(x) 3^x*log2(x);
g = @(x) log(x*(1+x^2)^3/ ...
             nthroot(3*x-2,3));
a = 2; b = -1;
p = [3^a*(log(3)*log2(a)+1/(a*log(2))) ...
     1/b+6*b/(1+b^2)-1/(3*b-2)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [17 18;a b;p;q])

%% 【10】 绝对值与三角恒等变形
f = @(x) log(abs(2-x^3));
g = @(x) log(csc(2*x)-cot(2*x));
a = 2; b = pi/8;
p = [-3*a^2/(2-a^3) 2*csc(2*b)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [19 20;a b;p;q])

%% 【11】 先提公因子再求导
f = @(x) log(exp(-x)+x^2*exp(-x));
g = @(x) exp(x^2*log(2*x));
a = 2; b = 0.5;
p = [2*a/(1+a^2)-1 ...
     g(b)*(2*b*log(2*b)+b)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [21 22;a b;p;q])

%% 【12】 对数在指数内与根式外
f = @(x) exp(2*x^2+log(x));
g = @(x) log(sqrt((1+3*x)/(1-3*x)));
a = 0.5; b = 0.2;
p = [(1+4*a^2)*exp(2*a^2) ...
     3/(1-9*b^2)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [23 24;a b;p;q])

%% 【13】 含参幂与两种底数
r = 3; d = 2;
f = @(x) log(x^r/d^(2*x));
g = @(x) log(x*log2(x))/log(3);
a = 2; b = 2;
p = [r/a-2*log(d) ...
     (1+1/log(b))/(b*log(3))];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [25 26;a b;p;q])

%% 【14】 两个恒等式的负输入检验
f = @(x) log(x+sqrt(x^2+4));
g = @(x) log(sqrt((1-cos(2*x))/ ...
                    (1+cos(2*x))));
a = -1; b = -pi/4;
p = [1/sqrt(a^2+4) 2*csc(2*b)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [27 28;a b;p;q])

%% 【15】 乘积与商的二阶导数
f = @(x) sqrt(x)*log(2*x);
g = @(x) log(x)/(2+log(x));
a = 2; b = 1;
u = log(2*a); v = 2+log(b);
p = [(u+2)/(2*sqrt(a)) 2/(b*v^2)];
r = [-u/(4*a^(3/2)) -2*(v+2)/(b^2*v^3)];
h = 1e-4;
q = [f(a+h)-2*f(a)+f(a-h) ...
     g(b+h)-2*g(b)+g(b-h)]/h^2;
fprintf('          d1       d2   check2\n')
fprintf('L%02d %8.4f %8.4f %8.4f\n', ...
    [29 30;p;r;q])

%% 【16】 正割与嵌套对数的二阶导数
f = @(x) log(abs(sec(2*x)));
g = @(x) log(3+log(x));
a = pi/3; b = 1;
v = 3+log(b);
p = [2*tan(2*a) 1/(b*v)];
r = [4*sec(2*a)^2 -(v+1)/(b*v)^2];
h = 1e-4;
q = [f(a+h)-2*f(a)+f(a-h) ...
     g(b+h)-2*g(b)+g(b-h)]/h^2;
fprintf('          d1       d2   check2\n')
fprintf('L%02d %8.4f %8.4f %8.4f\n', ...
    [31 32;p;r;q])

%% 【17】 分母禁点与根式端点
f = @(x) x/(1-log(x-2));
g = @(x) sqrt(3+log(x));
a = 3; b = 1;
u = 1-log(a-2);
p = [(u+a/(a-2))/u^2 1/(2*b*g(b))];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [33 34;a b;p;q])

%% 【18】 两段输入与三层真数
f = @(x) log(x^2-4*x);
g = @(x) log(log(log(2*x)));
a = -1; b = 2;
u = log(2*b);
p = [(2*a-4)/(a^2-4*a) 1/(b*u*log(u))];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [35 36;a b;p;q])

%% 【19】 在指定点按层代入
f = @(x) log(2*x+log(x));
g = @(x) sin(log(4*x^2));
a = 1; b = -0.5;
p = [(2+1/a)/(2*a+log(a)) ...
     2*cos(log(4*b^2))/b];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [37 38;a b;p;q])

%% 【20】 经过横轴的两条切线
f = @(x) log(x^2-4*x+1);
g = @(x) x^3*log(x);
a = 4; b = 1;
p = [(2*a-4)/(a^2-4*a+1) ...
     b^2*(3*log(b)+1)];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [39 40;a b;p;q])

%% 【21】 从导函数的符号回看走势
f = @(x) cos(x)+log(x);
g = @(x) log(x)/x^2;
a = 2; b = sqrt(exp(1));
p = [-sin(a)+1/a (1-2*log(b))/b^3];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('         x     slope     check\n')
fprintf('L%02d %6.3f %9.5f %9.5f\n', ...
    [41 42;a b;p;q])

%% 【22】 由目标斜率反查参数
a = pi/8; b = 1;
c = 5+2*tan(2*a);
d = exp(4/(-2));
f = @(x) c*x+log(cos(2*x));
g = @(x) log(2*x^2-1)/log(d);
p = [c-2*tan(2*a) 4*b/((2*b^2-1)*log(d))];
h = 1e-5;
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('     param     slope     check\n')
fprintf('L%02d %6.4f %9.5f %9.5f\n', ...
    [43 44;c d;p;q])
