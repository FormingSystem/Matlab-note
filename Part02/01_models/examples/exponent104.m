%% 【01】 变量作底数或指数
x = [2 4 0 -1];
p = x.^2;
q = 2.^x;
fprintf('%3g %5g %5g\n',[x;p;q])
fprintf('%d\n',isequal(q,power(2,x)))

%% 【02】 一一配对与交叉计算
b = [2;3];
x = [1 2 3];
a = b.^x;
fprintf('%g %g %g\n',a.')
u = [1 2];
pairs = b.^u(:);
fprintf('%g %g\n',pairs)

%% 【03】 负号的位置与实根
x = [-2 -1 0 1 2];
p = -2.^x;
q = (-2).^x;
fprintf('%3g %6g %6g\n',[x;p;q])
z = (-8).^(1/3);
fprintf('%.4f %+.4fi\n',real(z),imag(z))
fprintf('%g\n',nthroot(-8,3))

%% 【04】 从整数到分数
x = [3 0 -2 1/2 -3/2];
y = 4.^x;
fprintf('%5g %7g\n',[x;y])

%% 【05】 用有理数夹住指数
lo = [1.4 1.41 1.414 1.4142];
hi = [1.5 1.42 1.415 1.4143];
fprintf('%.6f  %.6f\n',[2.^lo;2.^hi])
fprintf('%.6f\n',2^sqrt(2))
fprintf('%.6f  %.6f\n',0.5^hi(4),0.5^lo(4))

%% 【06】 四条指数运算法则
a = 2; b = 4; x = 1.5; y = -1;
lhs = [b^x*b^y b^x/b^y (b^x)^y (a*b)^x];
rhs = [b^(x+y) b^(x-y) b^(x*y) a^x*b^x];
fprintf('%9.5f %9.5f\n',[lhs;rhs])

%% 【07】 有限范围里的先后次序
u = 2.^[1023 1024 -1074 -1075];
fprintf('%.5g\n',u)
fprintf('%g %g\n',u(2)/u(1),2^(1024-1023))

%% 【08】 对输出和输入分别取负
x = [-1 0 1 2 3];
y = 4-2.^x;
z = 4+2.^(-x);
fprintf('%3g %6g %6g\n',[x;y;z])

%% 【09】 用差的符号定位相交处
x = [-1 -0.767 -0.766 0 2 3 4];
d = 2.^x-x.^2;
fprintf('%7.3f  %10.6f\n',[x;d])

%% 【10】 比较增长的倍数
n = [2 3 4 5 8 16 32];
r = 2.^n./n.^2;
step = 2*(n./(n+1)).^2;
fprintf('%2d %11.4f %7.4f\n',[n;r;step])

%% 【11】 整批增长与连续增长
t = [0 0.25 0.5 0.75 1];
n = floor(t/0.5);
batch = 5*2.^n;
cont = 5*2.^(t/0.5);
fprintf('%.2f %d %3g %7.3f\n',[t;n;batch;cont])
fprintf('%d %d\n',floor(0.3/0.1),floor(300/100))

%% 【12】 由两个时刻的读数定式
t = [1 3]; y = [6 24];
b = (y(2)/y(1))^(1/(t(2)-t(1)));
A = y(1)/b^t(1);
fprintf('%g %g\n',A,b)
q = 0:3;
fprintf('%d %g\n',[q;A*b.^q])

%% 【13】 增长数据的网格拟合
t = 0:3; y = [5 9 21 39];
b = (100:250)'/100;
W = b.^t;
A = sum(W.*y,2)./sum(W.^2,2);
S = sum((A.*W-y).^2,2);
[s,k] = min(S);
fitY = A(k)*b(k).^t;
fprintf('%d %.2f %.5f %.5f\n',k,b(k),A(k),s)
fprintf('%d %d %7.3f %+7.3f\n',[t;y;fitY;fitY-y])
testY = A(k)*b(k)^4;
fprintf('4 76 %7.3f %+7.3f\n',testY,testY-76)

%% 【14】 从非零时刻拟合衰减
t = [1 2 4 5]; y = [4 2 0.5 0.25];
b = (10:90)'/100;
W = b.^t;
A = sum(W.*y,2)./sum(W.^2,2);
S = sum((A.*W-y).^2,2);
[s,k] = min(S);
fprintf('%d %.2f %g %g\n',k,b(k),A(k),s)
q = 0:5;
v = A(k)*b(k).^q;
fprintf('%d %6g %6g\n',[q;v;y(1)*b(k).^q])

%% 【15】 秒与毫秒表示同一段时间
ms = [0 1 2 3 5];
sec = ms/1000;
v = 8*0.5.^(ms/1);
w = 8*0.5.^(sec/0.001);
err = 8*0.5.^sec;
fprintf('%d %5g %5g %8.5f\n',[ms;v;w;err])
fprintf('%.5g\n',0.5^1000)
L = 2;
t = 0:2;
volts = L+(10-L)*0.5.^t;
fprintf('%g %g %g\n',volts)

%% 【16】 用割线比较三种底数
h = [0.1 0.01 0.001 1e-6];
p = (2.^h-1)./h;
q = (3.^h-1)./h;
r = expm1(h)./h;
fprintf('%5g %.6f %.6f %.6f\n',[h;p;q;r])
fprintf('%.12f\n',exp(1))

%% 【17】 接近零的指数
h = [1e-4 1e-12 1e-18];
a = (exp(h)-1)./h;
b = expm1(h)./h;
fprintf('%5g %.8f %.8f\n',[h;a;b])

%% 【18】 指数里的整个分母
t = [0 1 2 4];
R = 4; C = 0.5;
tau = R*C;
v = 0.5+3*exp(-t/tau);
w = 0.5+3*exp(-t/R*C);
fprintf('%g %8.5f %8.5f\n',[t;v;w])

%% 【19】 缩小等式根所在的区间
lo = 6; hi = 7;
for j = 1:20
    mid = (lo+hi)/2;
    if exp(mid) > 1000
        hi = mid;
    else
        lo = mid;
    end
end
fprintf('%.10f %.8f\n',lo,exp(lo))
fprintf('%.10f %.8f\n',hi,exp(hi))

%% 【20】 首次严格超过门限
n = 0:75;
x = n/10;
y = exp(x);
k = find(y > 1000,1);
if isempty(k)
    fprintf('none\n')
else
    j = max(1,k-1):k;
    fprintf('%d %d %.1f %.4f\n',[j;n(j);x(j);y(j)])
end

%% 【21】 正好到界与没有命中
x = 0:4; y = 2.^x;
a = find(y >= 8,1);
b = find(y > 8,1);
c = find(y > 16,1);
fprintf('%d %d %d\n',[a;x(a);y(a)])
fprintf('%d %d %d\n',[b;x(b);y(b)])
fprintf('%d\n',isempty(c))
H = 1000; t = 1000;
per = 0.5^(1/H);
v = [per^t 0.5^(t/H)];
fprintf('%.17g %d\n',[v;v<0.5])

%% 【22】 相加能否合并指数
u = [1 1 0]; v = [1 2 0];
a = 2.^u+2.^v;
b = 2.^(u+v);
fprintf('%d %d %d %d\n',[u;v;a;b])

%% 【23】 关于水平直线反射
x = [-1 0 1 2];
y = 3.^x;
z = 4-y;
fprintf('%2d %7.3f %7.3f %g\n',[x;y;z;(y+z)/2])

%% 【24】 根式与分母各限一次
x = [-1 0 1 2];
u = 2.^x;
ok = u >= 1 & u ~= 2;
y = NaN(size(x));
y(ok) = sqrt(u(ok)-1)./(u(ok)-2);
fprintf('%2d %3g %d %7.4f\n',[x;u;ok;y])

%% 【25】 两点确定衰减曲线
t = [2 5]; y = [12 1.5];
b = (y(2)/y(1))^(1/(t(2)-t(1)));
A = y(1)/b^t(1);
q = [0 2 3 5];
fprintf('%g %g\n',A,b)
fprintf('%g %g\n',[q;A*b.^q])

%% 【26】 先消去公因子再求值
x = [0 1 1023];
a = (2.^(x+1)-2.^x)./2.^x;
b = (2-1)*ones(size(x));
fprintf('%d %g %g\n',[x;a;b])

%% 【27】 首次超过平方
n = 2:9;
a = 2.^n; b = n.^2;
k = find(a > b,1);
j = k-1:k;
fprintf('%d %d %d\n',[n(j);a(j);b(j)])

%% 【28】 从首样开始计时
n = 0:12; t = n*0.25;
v = 0.5+4*0.5.^(t/0.5);
k = find(v < 1.5,1);
j = k-1:k;
fprintf('%d %.2f %.6f\n',[j;t(j);v(j)])
w = 0.5+4*0.5.^floor(t/0.5);
m = find(w < 1.5,1);
j = m-1:m;
fprintf('%d %.2f %.6f\n',[j;t(j);w(j)])

%% 【29】 三个候选倍数与保留点
t = 0:2; y = [3 7 12];
b = [1.5;2;2.5];
W = b.^t;
A = sum(W.*y,2)./sum(W.^2,2);
S = sum((A.*W-y).^2,2);
[~,k] = min(S);
fprintf('%.1f %.5f %.5f\n',[b A S].')
p = A(k)*b(k)^3;
fprintf('%.5f %+.5f\n',p,p-24)

%% 【30】 换底数与交换正负输入
x = [-2 -1 0 1 2];
f = @(b,x) b.^x-b.^(-x);
fprintf('%2d %6g %6g %6g\n', ...
    [x;f(2,x);f(0.5,x);f(1,x)])
