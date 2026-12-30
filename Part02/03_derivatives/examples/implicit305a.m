%% 【01】 用实奇次根核对隐导数
x = 1; y = -1;
F = @(u,v) [4*u^2-v^3-5; 2*u^4+v^5-u];
A = [8*x; 8*x^3-1];
B = [-3*y^2; 5*y^4];
g = @(u) [nthroot(4*u^2-5,3); ...
          nthroot(u-2*u^4,5)];
r = F(x,y); p = -A./B; h = 1e-5;
q = (g(x+h)-g(x-h))/(2*h);
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [1 2;r.';p.';q.'])

%% 【02】 开方与分式的显函数核对
x = 4; y = 1;
F = @(u,v) [sqrt(u)+2*sqrt(v)-4; ...
            4/u-2/v+1];
A = [1/(2*sqrt(x)); -4/x^2];
B = [1/sqrt(y); 2/y^2];
g = @(u) [(4-sqrt(u))^2/4; 2*u/(u+4)];
r = F(x,y); p = -A./B; h = 1e-5;
q = (g(x+h)-g(x-h))/(2*h);
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [3 4;r.';p.';q.'])

%% 【03】 两个二次式中的交叉项
x = 1; y = 2;
F = @(u,v) [u^2-3*u*v+2*v^2-3; ...
            2*u^2+3*u*v-v^2-4];
A = [2*x-3*y; 4*x+3*y];
B = [-3*x+4*y; 3*x-2*y];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [5 6;r.';p.';q.'])

%% 【04】 四次交叉项与三次交叉项
x = 1; y = 2;
F = @(u,v) [u^4+2*u^2*v^2+v^3-17; ...
            u^3-2*u*v^2+v^3-1];
A = [4*x^3+4*x*y^2; 3*x^2-2*y^2];
B = [4*x^2*y+3*y^2; -4*x*y+3*y^2];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [7 8;r.';p.';q.'])

%% 【05】 分母与指数中的因变量
x = 2; y = 1;
F = @(u,v) [u^2/(u+2*v)+v^2-2; ...
            u*exp(v-1)-2*u+2*v];
s = x+2*y;
A = [(2*x*s-x^2)/s^2; exp(y-1)-2];
B = [-2*x^2/s^2+2*y; x*exp(y-1)+2];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [9 10;r.';p.';q.'])

%% 【06】 分别对正弦和指数乘积求导
x = 0; y = 0;
F = @(u,v) [sin(u)+cos(v)-3*u+2*v-1; ...
            exp(u)*sin(v)-3*u+v];
A = [cos(x)-3; exp(x)*sin(y)-3];
B = [2-sin(y); exp(x)*cos(y)+1];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [11 12;r.';p.';q.'])

%% 【07】 角的和与差
x = pi/6; y = x;
F = @(u,v) [2*sin(u+v)-cos(u)-cos(v); ...
            tan(u-v)-u^2*v+v^3];
s = 2*cos(x+y); c = sec(x-y)^2;
A = [s+sin(x); c-2*x*y];
B = [s+sin(y); -c-x^2+3*y^2];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [13 14;r.';p.';q.'])

%% 【08】 乘积在三角函数内外
x = 0; y = 1;
F = @(u,v) [v*cos(u)-u^2-v^2; ...
            sin(u*v)-cos(u+pi*v/2)];
s = sin(x+pi*y/2); c = cos(x*y);
A = [-y*sin(x)-2*x; y*c+s];
B = [cos(x)-2*y; x*c+pi*s/2];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [15 16;r.';p.';q.'])

%% 【09】 指数乘积与三角乘积的导数
x = 1; y = 0;
F = @(u,v) [3*u*exp(v)+2*v*exp(u)-3; ...
            sin(pi*u)*cos(v)-u^2+5*v+1];
A = [3*exp(y)+2*y*exp(x); ...
     pi*cos(pi*x)*cos(y)-2*x];
B = [3*x*exp(y)+2*exp(x); ...
     5-sin(pi*x)*sin(y)];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [17 18;r.';p.';q.'])

%% 【10】 两种平方根的内层
x = 2; y = 2;
F = @(u,v) [16*sqrt(u+v)-u^4-v^4; ...
            u*v-sqrt(u^2+3*v^2)];
s = sqrt(x+y); w = sqrt(x^2+3*y^2);
A = [8/s-4*x^3; y-x/w];
B = [8/s-4*y^3; x-3*y/w];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [19 20;r.';p.';q.'])

%% 【11】 指数与平方和中的复合
x = 1; y = 0;
F = @(u,v) [exp(u^2*v)-u+v; ...
   2*cos(pi*(u^2+v^2)/3)-u*exp(v)];
e = exp(x^2*y);
s = 4*pi*sin(pi*(x^2+y^2)/3)/3;
A = [2*x*y*e-1; -x*s-exp(y)];
B = [x^2*e+1; -y*s-x*exp(y)];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [21 22;r.';p.';q.'])

%% 【12】 只求给定点的导数
x = [1;0]; y = [2;1];
F = @(u,v) [v(1)+2*u(1)^2*v(1)^3-18; ...
    v(2)+u(2)*sin(v(2))-u(2)^2-1];
A = [4*x(1)*y(1)^3; sin(y(2))-2*x(2)];
B = [1+6*x(1)^2*y(1)^2; 1+x(2)*cos(y(2))];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [23 24;r.';p.';q.'])

%% 【13】 改求 x 对 y 的导数
x = 1; y = 1; s = pi*x/3; t = pi*y/4;
F = @(u,v) [u^4*v^2-2*u^3*v+u*v^3; ...
            v*sec(pi*u/3)-2*u*tan(pi*v/4)];
A = [4*x^3*y^2-6*x^2*y+y^3; ...
     pi*y*sec(s)*tan(s)/3-2*tan(t)];
B = [2*x^4*y-2*x^3+3*x*y^2; ...
     sec(s)-pi*x*sec(t)^2/2];
r = F(x,y); p = -B./A; h = 1e-5;
q = -(F(x,y+h)-F(x,y-h))./ ...
     (F(x+h,y)-F(x-h,y));
fprintf('          F     dx/dy    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [25 26;r.';p.';q.'])

%% 【14】 原点处两条不同的切线
x = 0; y = 0;
F = @(u,v) [v*exp(sin(2*u))-2*u*cos(v); ...
            2*tan(u+v)+sec(u-v+pi/3)-2];
e = exp(sin(2*x)); w = x-y+pi/3;
s = 2*sec(x+y)^2; t = sec(w)*tan(w);
A = [2*y*e*cos(2*x)-2*cos(y); s+t];
B = [e+2*x*sin(y); s-t];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [27 28;r.';p.';q.'])

%% 【15】 星形线和蔓叶线型曲线
x = 1; y = 2*sqrt(2);
F = @(u,v) [nthroot(u,3)^2+nthroot(v,3)^2-3; ...
            v^2*(2-u)-8*u^3];
A = [2/(3*nthroot(x,3)); -y^2-24*x^2];
B = [2/(3*nthroot(y,3)); 2*y*(2-x)];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [29 30;r.';p.';q.'])

%% 【16】 双曲线与椭圆的切线
x = 3; y = 2;
F = @(u,v) [u^2-u*v-v^2+1; ...
            u^2+2*u*v+5*v^2-41];
A = [2*x-y; 2*x+2*y];
B = [-x-2*y; 2*x+10*y];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [31 32;r.';p.';q.'])

%% 【17】 心脏线型与蚌线型曲线
x = [0;2*sqrt(5)]; y = [1;2];
F = @(u,v) [u(1)^2+v(1)^2- ...
    (u(1)^2+v(1)^2-u(1))^2; ...
    u(2)^2*v(2)^2-(v(2)+2)^2*(9-v(2)^2)];
s = x(1)^2+y(1)^2-x(1); a = x(2); b = y(2);
A = [2*x(1)-2*s*(2*x(1)-1); 2*a*b^2];
B = [2*y(1)*(1-2*s);2*a^2*b+2*(b+2)*(2*b^2+2*b-9)];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [33 34;r.';p.';q.'])

%% 【18】 双纽线与闭环的水平切线
x = [sqrt(6);0]; y = [sqrt(2);-3];
F = @(u,v) [(u(1)^2+v(1)^2)^2- ...
    16*(u(1)^2-v(1)^2); ...
    v(2)^2*(v(2)^2-9)-u(2)^2*(u(2)^2-10)];
s = x(1)^2+y(1)^2; a = x(2); b = y(2);
A = [4*x(1)*(s-8); -4*a^3+20*a];
B = [4*y(1)*(s+8); 4*b^3-18*b];
r = F(x,y); p = -A./B; h = 1e-5;
q = -(F(x+h,y)-F(x-h,y))./ ...
     (F(x,y+h)-F(x,y-h));
fprintf('          F     dy/dx    check\n')
fprintf('I%02d %8.1e %8.4f %8.4f\n', ...
    [35 36;r.';p.';q.'])
