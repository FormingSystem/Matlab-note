%% 【01】 从两侧靠近同一点
f = @(x) x.^3+2*x;
h = [-0.5 -0.125 0 0.125 0.5];
x = 1+h;
y = f(x);
q = NaN(size(h));
k = x~=1;
q(k) = (y(k)-f(1))./(x(k)-1);
s = 5+3*h+h.^2;
fprintf('%g %g %g %g\n',[h;y;q;s])

%% 【02】 由线段长度还原切线
m = 3;
t = m/5;
xT = 1-t;
k = m/t;
L = @(x) m+k*(x-1);
fprintf('%g %g %g\n',m,t,xT)
fprintf('%g %g %g\n',k,L(xT),L(1))

%% 【03】 同一横坐标上的两个点
f = @(x) x.^3+2*x;
L = @(x) 5*x-2;
e = 1/4;
x = 1-e;
a = f(1)-f(x);
b = L(1)-L(x);
fprintf('%g %.6f %g\n',x,f(x),L(x))
fprintf('%.6f %g\n',a,b)
fprintf('%g %g\n',a/e,b/e)

%% 【04】 两条过点直线的误差
h = [-0.25 -0.01 -0.001 0.001 0.01 0.25];
x = 1+h;
y = x.^3+2*x;
d = x-1;
g4 = y-(3+4*d);
g5 = y-(3+5*d);
r4 = g4./d;
r5 = g5./d;
fmt = '%g %.4g %.4f %.4f\n';
fprintf(fmt,[h;g4;r4;r5])

%% 【05】 双向位移的电压误差
u = [10 20 40 80];
d = u/1000;
E = @(h) 1000*h.^2.*(3+h);
left = E(-d);
right = E(d);
ok = (abs(left)<=4.8) & (abs(right)<=4.8);
fmt = '%g %.3f %.3f %d\n';
fprintf(fmt,[u;left;right;ok])

%% 【06】 换一条曲线求两种长度
f = @(x) x.^2+1;
h = [-1/4 1/4];
q = (f(2+h)-f(2))./h;
m = f(2);
t = m/4;
xT = 2-t;
L = @(x) m+(m/t)*(x-2);
fprintf('%g %g\n',q)
fprintf('%g %g %g\n',m,t,xT)
fprintf('%g %g\n',L(xT),L(2))

%% 【07】 用更近的点检查割线
f = @(x) x.^3+2*x;
e = [1/2 1/4 1/8];
a = f(1)-f(1-e);
s = a./e;
k = s(1);
L = @(x) f(1)+k*(x-1);
r = (f(1-e)-L(1-e))./(-e);
fprintf('%g %g %g\n',[e;s;r])

%% 【08】 改用水平基线再换回原坐标
f = @(x) x.^3+2*x;
base = -1;
m = f(0)-base;
t = m/2;
xT = 0-t;
Y = @(x) m+(m/t)*x;
L = @(x) Y(x)+base;
fprintf('%g %g %g\n',m,t,xT)
fprintf('%g %g %g\n',L(xT),L(0),L(1))
