%% 【01】 正弦余弦和正切
x = pi/4;
h = 1e-5;
f = @(t) [2*sin(t)+3*cos(t); ...
    3*tan(t)-sin(t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [2*cos(x)-3*sin(x); ...
  3*sec(x)^2-cos(x)];
fprintf('S%02d %.5f %.5f\n',[1 2;d.';q.'])

%% 【02】 余切正割和余割
x = pi/3;
h = 1e-5;
f = @(t) [t^2-2*cot(t); ...
    3*sec(t)+2*csc(t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [2*x+2*csc(x)^2; ...
  3*sec(x)*tan(x)-2*csc(x)*cot(x)];
fprintf('S%02d %.5f %.5f\n',[3 4;d.';q.'])

%% 【03】 幂与三角函数相乘
x = pi/3;
h = 1e-5;
f = @(t) [t^3*sin(t); ...
    2*t-t^2*cos(t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [3*x^2*sin(x)+x^3*cos(x); ...
  2-2*x*cos(x)+x^2*sin(x)];
fprintf('S%02d %.5f %.5f\n',[5 6;d.';q.'])

%% 【04】 两个三角因子
x = pi/3;
h = 1e-5;
f = @(t) [2*sec(t)*tan(t); ...
    -3*sin(t)*cos(t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [2*sec(x)*(tan(x)^2+sec(x)^2); ...
  -3*(cos(x)^2-sin(x)^2)];
fprintf('S%02d %.5f %.5f\n',[7 8;d.';q.'])

%% 【05】 先求括号的导数
x = 0.5;
h = 1e-5;
f = @(t) [(t+2*cos(t))*sin(t); ...
    exp(t)*(tan(t)+2*t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [(1-2*sin(x))*sin(x)+(x+2*cos(x))*cos(x); ...
  exp(x)*(tan(x)+2*x+sec(x)^2+2)];
fprintf('S%02d %.5f %.5f\n',[9 10;d.';q.'])

%% 【06】 平方和指数乘积
x = 1;
h = 1e-5;
f = @(t) [2*cos(t)^2; ...
    exp(t)*sin(t)-cos(t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [-4*cos(x)*sin(x); ...
  exp(x)*(sin(x)+cos(x))+sin(x)];
fprintf('S%02d %.5f %.5f\n',[11 12;d.';q.'])
fprintf('values %.5f %.5f\n', ...
    2*cos(x)^2,2*cos(x^2))

%% 【07】 分母始终为正
x = pi/3;
h = 1e-5;
f = @(t) [sin(t)/(2+cos(t)); ...
    cos(t)/(2-sin(t))];
q = (f(x+h)-f(x-h))/(2*h);
d = [(1+2*cos(x))/(2+cos(x))^2; ...
  (1-2*sin(x))/(2-sin(x))^2];
fprintf('S%02d %.5f %.5f\n',[13 14;d.';q.'])

%% 【08】 正切与余切所在的位置
x = pi/6;
h = 1e-5;
f = @(t) [(t+1)/(1-tan(t)); ...
    2*cot(t)/exp(t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [(1-tan(x)+(x+1)*sec(x)^2)/(1-tan(x))^2; ...
  -2*(csc(x)^2+cot(x))/exp(x)];
fprintf('S%02d %.5f %.5f\n',[15 16;d.';q.'])

%% 【09】 双重限制下的商
x = pi/4;
h = 1e-5;
f = @(t) [(2+sec(t))/(2-sec(t)); ...
    sin(t)/(2+tan(t))];
q = (f(x+h)-f(x-h))/(2*h);
d = [4*sec(x)*tan(x)/(2-sec(x))^2; ...
  (2*cos(x)+sin(x)-sin(x)*sec(x)^2)/(2+tan(x))^2];
fprintf('S%02d %.5f %.5f\n',[17 18;d.';q.'])

%% 【10】 分子乘积与共轭分母
x = 1;
h = 1e-5;
f = @(t) [t*sin(t)/(2+t); ...
    (t+1)/(sec(t)-tan(t))];
q = (f(x+h)-f(x-h))/(2*h);
d = [(2*sin(x)+x*(2+x)*cos(x))/(2+x)^2; ...
  (sec(x)+tan(x))*(1+(x+1)*sec(x))];
fprintf('S%02d %.5f %.5f\n',[19 20;d.';q.'])

%% 【11】 三个变化因子
x = 1;
h = 1e-5;
f = @(t) [t^2*cos(t)*sin(t); ...
    t^2*exp(t)*cot(t)];
q = (f(x+h)-f(x-h))/(2*h);
d = [2*x*cos(x)*sin(x)+x^2*(cos(x)^2-sin(x)^2); ...
  exp(x)*((2*x+x^2)*cot(x)-x^2*csc(x)^2)];
fprintf('S%02d %.5f %.5f\n',[21 22;d.';q.'])

%% 【12】 三个倒数与商的导数
x = pi/4;
h = 1e-5;
f = @(t) [-2*csc(t);3*sec(t);2*cot(t)+1];
q = (f(x+h)-f(x-h))/(2*h);
d = [2*csc(x)*cot(x);3*sec(x)*tan(x); ...
    -2*csc(x)^2];
fprintf('S%02d %.5f %.5f\n',[23:25;d.';q.'])

%% 【13】 余弦差商从两侧逼近
x = pi/6;
h = [-0.1 -0.001 0.001 0.1];
f = @(t) 3*cos(t)-1;
q = (f(x+h)-f(x))./h;
fprintf('%+.3f %10.6f\n',[h;q])

%% 【14】 两条切线的点和斜率
a = pi/2;
b = pi;
h = 1e-5;
f = @(t) 2*sin(t)+cos(t);
g = @(t) 2*t+3*sin(t);
y = [f(a) g(b)];
d = [2*cos(a)-sin(a) 2+3*cos(b)];
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('S%d %.5f %.4f %.4f\n',[27:28;y;d;q])

%% 【15】 切点处的积与商
a = 0;
b = pi;
h = 1e-5;
f = @(t) exp(t)*cos(t)-2*sin(t);
g = @(t) (2+sin(t))/cos(t);
y = [f(a) g(b)];
d = [exp(a)*(cos(a)-sin(a))-2*cos(a) ...
    (1+2*sin(b))/cos(b)^2];
q = [f(a+h)-f(a-h) g(b+h)-g(b-h)]/(2*h);
fprintf('S%d %.5f %.4f %.4f\n',[29:30;y;d;q])

%% 【16】 从原式验算一阶和二阶
x = pi/2;
h = 1e-4;
f = @(t) 2*sin(t)/t;
d = 2*(x*cos(x)-sin(x))/x^2;
dd = (4-2*x^2)*sin(x)/x^3-4*cos(x)/x^2;
q = (f(x+h)-f(x-h))/(2*h);
r = (f(x+h)-2*f(x)+f(x-h))/h^2;
fprintf('%10.6f %10.6f\n',[d q;dd r])

%% 【17】 2sec x 的二阶导数
x = pi/3;
s = sec(x);
t = tan(x);
dd = s*(t^2+s^2)*[1 2];
h = 1e-4;
f = @(u) [sec(u) 2*sec(u)];
r = (f(x+h)-2*f(x)+f(x-h))/h^2;
fprintf('           d2    check\n')
fprintf('sec  %8.5f %8.5f\n',dd(1),r(1))
fprintf('2sec %8.5f %8.5f\n',dd(2),r(2))

%% 【18】 约分前保留禁点
k = [0 1 2];
x = k*pi/2;
ok = mod(k,2)==0;
u = x(ok);
v = sec(u);
w = tan(u);
d = nan(size(x));
d(ok) = (v.^3-(w-2).*v.*w)./v.^2;
r = cos(x)+2*sin(x);
fprintf('%d %10.5f %10.5f\n',[k;d;r])

%% 【19】 同点数据检验积和商
a = pi/6;
p = 3;
m = 4;
d = m*sin(a)+p*cos(a);
r = (-p*sin(a)-m*cos(a))/p^2;
f = @(t) p+m*(t-a);
g = @(t) [f(t)*sin(t);cos(t)/f(t)];
h = 1e-5;
q = (g(a+h)-g(a-h))/(2*h);
fprintf('%10.6f %10.6f\n',[d r;q.'])

%% 【20】 水平切点的两个分支
k = (-1:1).';
x = 2*pi*k+[-pi/3 pi/3];
m = 1-2*cos(x);
fprintf('%9.4f %9.4f\n',x.')
fprintf('all flat = %d\n',all(abs(m)<1e-12,'all'))

%% 【21】 指数乘积的水平切点
k = -1:1;
x = -pi/4+k*pi;
y = exp(x).*sin(x);
ok = abs(sin(x)+cos(x))<1e-12;
fprintf('%9.5f %10.5f %d\n',[x;y;ok])
