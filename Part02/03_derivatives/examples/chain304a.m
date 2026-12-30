%% 【01】 先算多项式再取幂和根
x = 1;
h = 1e-5;
f = @(z) [(3-z^4)^4; ...
    sqrt(z^3+8)];
q = (f(x+h)-f(x-h))/(2*h);
u = 3-x^4; v = x^3+8;
d = [4*u^3*(-4*x^3); ...
     3*x^2/(2*sqrt(v))];
fprintf('inner %9.5f %9.5f\n',u,v)
fprintf('C%02d %9.5f %9.5f\n',[1 2;d.';q.'])

%% 【02】 三角函数接收哪个角
x = 0.5;
h = 1e-5;
f = @(z) [sin(2*cos(z)); ...
    tan(3*z^2)];
q = (f(x+h)-f(x-h))/(2*h);
u = 2*cos(x); v = 3*x^2;
d = [cos(u)*(-2*sin(x)); ...
     sec(v)^2*6*x];
fprintf('inner %9.5f %9.5f\n',u,v)
fprintf('C%02d %9.5f %9.5f\n',[3 4;d.';q.'])

%% 【03】 指数与根式互换层次
x = 2;
h = 1e-5;
f = @(z) [exp(sqrt(2*z)); ...
    nthroot(exp(z)+3,3)];
q = (f(x+h)-f(x-h))/(2*h);
u = sqrt(2*x); v = exp(x)+3;
d = [exp(u)/u; ...
     exp(x)/(3*nthroot(v,3)^2)];
fprintf('inner %9.5f %9.5f\n',u,v)
fprintf('C%02d %9.5f %9.5f\n',[5 6;d.';q.'])

%% 【04】 四次幂与十二次幂
x = -0.5;
h = 1e-5;
f = @(z) [(z^3-3*z^2+2)^4; ...
    (z^5-2*z^2+z)^12];
q = (f(x+h)-f(x-h))/(2*h);
u = x^3-3*x^2+2;
v = x^5-2*x^2+x;
d = [4*u^3*(3*x^2-6*x); ...
     12*v^11*(5*x^4-4*x+1)];
fprintf('C%02d %9.5f %9.5f\n',[7 8;d.';q.'])

%% 【05】 平方根与立方根的倒数
x = 1;
h = 1e-5;
f = @(z) [sqrt(3*z+4); ...
    1/nthroot(z^2-4,3)];
q = (f(x+h)-f(x-h))/(2*h);
u = 3*x+4; v = nthroot(x^2-4,3);
d = [3/(2*sqrt(u)); ...
     -2*x/(3*v^4)];
fprintf('C%02d %9.5f %9.5f\n',[9 10;d.';q.'])

%% 【06】 同一个内层的两个负幂
x = 1;
h = 1e-5;
f = @(z) [3/(1-2*z)^2; ...
    (1/(1-2*z))^5];
q = (f(x+h)-f(x-h))/(2*h);
u = 1-2*x;
d = [12/u^3; ...
     10/u^6];
fprintf('C%02d %9.5f %9.5f\n',[11 12;d.';q.'])

%% 【07】 平方放在余弦内外
x = 0.6;
h = 1e-5;
f = @(z) [cos(2*z^2); ...
    cos(2*z)^2];
q = (f(x+h)-f(x-h))/(2*h);
u = 2*x^2; v = 2*x;
d = [-sin(u)*4*x; ...
     2*cos(v)*(-sin(v))*2];
fprintf('C%02d %9.5f %9.5f\n',[13 14;d.';q.'])

%% 【08】 自然底数与底数三
x = 0.5;
h = 1e-5;
f = @(z) [exp(z^2-3*z); ...
    3^sqrt(2*z+1)];
q = (f(x+h)-f(x-h))/(2*h);
u = x^2-3*x; v = sqrt(2*x+1);
d = [exp(u)*(2*x-3); ...
     3^v*log(3)/v];
fprintf('C%02d %9.5f %9.5f\n',[15 16;d.';q.'])

%% 【09】 两种乘积中的内层系数
x = 1/3;
h = 1e-5;
f = @(z) [z^3*exp(-2*z); ...
    z*sin(2*pi*z)];
q = (f(x+h)-f(x-h))/(2*h);
u = -2*x; v = 2*pi*x;
d = [exp(u)*(3*x^2-2*x^3); ...
     sin(v)+2*pi*x*cos(v)];
fprintf('C%02d %9.5f %9.5f\n',[17 18;d.';q.'])

%% 【10】 参数乘积和根式因子
x = 1;
h = 1e-5;
a = -0.5; b = 3;
f = @(z) [exp(a*z)*sin(b*z); ...
    sqrt(z)*exp(1-z^2)];
q = (f(x+h)-f(x-h))/(2*h);
u = a*x; v = b*x;
s = sqrt(x);
d = [exp(u)*(a*sin(v)+b*cos(v)); ...
     exp(1-x^2)*(1/(2*s)-2*x*s)];
fprintf('C%02d %9.5f %9.5f\n',[19 20;d.';q.'])

%% 【11】 乘积两侧都要向内求导
x = 0.5;
h = 1e-5;
f = @(z) [(2*z+1)^3*(z^2-2*z+2)^2; ...
    (2-z)^3*sqrt(z^2+4)];
q = (f(x+h)-f(x-h))/(2*h);
u = 2*x+1; v = x^2-2*x+2;
p = 2-x; s = sqrt(x^2+4);
d = [6*u^2*v^2+2*u^3*v*(2*x-2); ...
     -3*p^2*s+p^3*x/s];
fprintf('C%02d %9.5f %9.5f\n',[21 22;d.';q.'])

%% 【12】 根号中的商与幂中的倒数
x = 2;
h = 1e-5;
f = @(z) [sqrt(z/(z+2)); ...
    (z-1/z)^4];
q = (f(x+h)-f(x-h))/(2*h);
u = x/(x+2); v = x-1/x;
d = [1/((x+2)^2*sqrt(u)); ...
     4*v^3*(1+1/x^2)];
fprintf('C%02d %9.5f %9.5f\n',[23 24;d.';q.'])

%% 【13】 正切和三次式作指数
x = pi/6;
h = 1e-5;
f = @(z) [exp(2*tan(z)); ...
    3^(1-z^3)];
q = (f(x+h)-f(x-h))/(2*h);
u = 2*tan(x); v = 1-x^3;
d = [exp(u)*2*sec(x)^2; ...
     3^v*log(3)*(-3*x^2)];
fprintf('C%02d %9.5f %9.5f\n',[25 26;d.';q.'])

%% 【14】 商的四次幂与平方根
x = 1;
h = 1e-5;
f = @(z) [((z^3-2)/(z^3+2))^4; ...
    sqrt((1-sin(z))/(1+cos(z)))];
q = (f(x+h)-f(x-h))/(2*h);
u = (x^3-2)/(x^3+2);
p = 1-sin(x); r = 1+cos(x);
v = p/r;
w = (-cos(x)*r+p*sin(x))/r^2;
d = [4*u^3*12*x^2/(x^3+2)^2; ...
     w/(2*sqrt(v))];
fprintf('C%02d %9.5f %9.5f\n',[27 28;d.';q.'])

%% 【15】 根式和商作指数
x = 0.25;
h = 1e-5;
f = @(z) [5^(3*sqrt(z)); ...
    exp(z/(z+1))];
q = (f(x+h)-f(x-h))/(2*h);
u = 3*sqrt(x); v = x/(x+1);
d = [5^u*log(5)*3/(2*sqrt(x)); ...
     exp(v)/(x+1)^2];
fprintf('C%02d %9.5f %9.5f\n',[29 30;d.';q.'])

%% 【16】 幂的商与正切平方
x = 1;
h = 1e-5;
n = 2;
f = @(z) [(z^2-4)^2/(2*z-1)^3; ...
    tan(n*z)^2];
q = (f(x+h)-f(x-h))/(2*h);
u = x^2-4; v = 2*x-1;
w = n*x;
d = [4*x*u/v^3-6*u^2/v^4; ...
     2*tan(w)*sec(w)^2*n];
fprintf('C%02d %9.5f %9.5f\n',[31 32;d.';q.'])

%% 【17】 先判定外层是指数还是商
x = 0.5;
h = 1e-5;
f = @(z) [exp(z*sin(3*z)); ...
    z^3/sqrt(z^3+8)];
q = (f(x+h)-f(x-h))/(2*h);
u = x*sin(3*x); v = sqrt(x^3+8);
p = sin(3*x)+3*x*cos(3*x);
d = [exp(u)*p; ...
     3*x^2/v-3*x^5/(2*v^3)];
fprintf('C%02d %9.5f %9.5f\n',[33 34;d.';q.'])

%% 【18】 倒数指数与分式的立方
x = 2;
h = 1e-5;
c = 2;
f = @(z) [9^(c/z); ...
    ((z^4-1)/(z^2+2))^3];
q = (f(x+h)-f(x-h))/(2*h);
u = c/x; p = x^4-1; r = x^2+2;
v = p/r;
w = (4*x^3*r-2*x*p)/r^2;
d = [9^u*log(9)*(-c/x^2); ...
     3*v^2*w];
fprintf('C%02d %9.5f %9.5f\n',[35 36;d.';q.'])

%% 【19】 相乘的因子各有输入
x = 0.5;
h = 1e-5;
f = @(z) [sin(2*z)*cos(1-z^2); ...
    exp(-2*z)*cos(z^2)];
q = (f(x+h)-f(x-h))/(2*h);
u = 2*x; v = 1-x^2; w = x^2;
d = [2*cos(u)*cos(v)+2*x*sin(u)*sin(v); ...
     exp(-2*x)*(-2*cos(w)-2*x*sin(w))];
fprintf('C%02d %9.5f %9.5f\n',[37 38;d.';q.'])

%% 【20】 正切接根式与四次幂接余弦
x = 1;
h = 1e-5;
f = @(z) [tan(sqrt(4+z^2)); ...
    (2-cos(z)^2)^4];
q = (f(x+h)-f(x-h))/(2*h);
u = sqrt(4+x^2); v = 2-cos(x)^2;
d = [sec(u)^2*x/u; ...
     4*v^3*2*cos(x)*sin(x)];
fprintf('C%02d %9.5f %9.5f\n',[39 40;d.';q.'])

%% 【21】 正弦平方和指数加常数
x = 0.5;
h = 1e-5;
f = @(z) [sin(z^2-1)^2; ...
    exp(sin(3*z))+sin(exp(3))];
q = (f(x+h)-f(x-h))/(2*h);
u = x^2-1; v = 3*x;
d = [2*sin(u)*cos(u)*2*x; ...
     exp(sin(v))*cos(v)*3];
fprintf('C%02d %9.5f %9.5f\n',[41 42;d.';q.'])

%% 【22】 正弦接指数商与指数乘根式
x = 3;
h = 1e-5;
f = @(z) [sin(exp(z)/(2+exp(z))); ...
    exp(2/z)*sqrt(z^2-4)];
q = (f(x+h)-f(x-h))/(2*h);
u = exp(x); v = u/(2+u);
s = sqrt(x^2-4);
d = [cos(v)*2*u/(2+u)^2; ...
     exp(2/x)*(x/s-2*s/x^2)];
fprintf('C%02d %9.5f %9.5f\n',[43 44;d.';q.'])

%% 【23】 三角函数和平方根逐层嵌套
x = 0.5;
h = 1e-5;
f = @(z) [tan(sec(sin(z))); ...
    sqrt(2*z+sqrt(2*z+sqrt(2*z)))];
q = (f(x+h)-f(x-h))/(2*h);
u = sin(x); v = sec(u);
r = sqrt(2*x); s = sqrt(2*x+r);
w = sqrt(2*x+s);
d = [sec(v)^2*v*tan(u)*cos(x); ...
     (2+(2+1/r)/(2*s))/(2*w)];
fprintf('C%02d %9.5f %9.5f\n',[45 46;d.';q.'])

%% 【24】 指数中再嵌平方和指数
x = 0.5;
h = 1e-5;
f = @(z) [exp(cos(z^2)^2); ...
    3^(2^(z^2))];
q = (f(x+h)-f(x-h))/(2*h);
u = x^2; v = cos(u);
w = 2^u;
d = [exp(v^2)*2*v*(-sin(u))*2*x; ...
     3^w*log(3)*w*log(2)*2*x];
fprintf('C%02d %9.5f %9.5f\n',[47 48;d.';q.'])

%% 【25】 外层取立方或正弦
x = 0.3;
h = 1e-5;
f = @(z) [(2^sin(z^2)+1)^3; ...
    sin(z-tan(z+cos(z)))];
q = (f(x+h)-f(x-h))/(2*h);
u = x^2; w = 2^sin(u);
v = x+cos(x); p = x-tan(v);
d = [3*(w+1)^2*w*log(2)*cos(u)*2*x; ...
     cos(p)*(1-sec(v)^2*(1-sin(x)))];
fprintf('C%02d %9.5f %9.5f\n',[49 50;d.';q.'])

%% 【26】 平方根夹在三角函数之间
x = 0.1;
h = 1e-5;
assert(h>0 && x-h>0 && x+h<1/8)
f = @(z) [cos(sqrt(sin(tan(2*pi*z)))); ...
    sin(cos(z^2))^4];
q = (f(x+h)-f(x-h))/(2*h);
u = 2*pi*x; v = tan(u);
r = sqrt(sin(v));
p = x^2; w = cos(p);
d = [-sin(r)*cos(v)*sec(u)^2*pi/r; ...
     4*sin(w)^3*cos(w)*(-sin(p))*2*x];
fprintf('C%02d %9.5f %9.5f\n',[51 52;d.';q.'])
