%% 【01】 改变输入后再算一次
t = 2;
i = t.^2/3;
disp(class(i))
disp(size(i))
t = 1;
disp([t i])
i = t.^2/3;
disp([t i])

%% 【02】 一次代入三个时刻
t = [0 1 2];
row = t.^2/3;
col = (t.').^2/3;
disp([size(row);size(col)])
disp([t.' col])

%% 【03】 只凭端点能否补值
t = [0 1 2];
a = t.^2/3;
b = 2*t/3;
disp([t.' a.' b.'])
disp(isequal(a([1 3]),b([1 3])))

%% 【04】 句柄与调用结果
f = @(t) t.^2/3;
y = f(2);
disp(class(f))
disp(class(y))
disp([size(f);size(y)])
disp([y f(1)])

%% 【05】 圆括号里的数
t = [0 1 2];
f = @(s) s.^2/3;
y = f(t);
disp(y)
disp([y(2) f(2)])
disp([t(2) f(t(2))])
t = [1 2];
y = f(t);
disp([y(2) f(2)])

%% 【06】 单点试不出少写的点
A = [0 1;2 0];
wrong = @(s) s^2;
right = @(s) s.^2;
disp([wrong(2) right(2)])
disp(wrong(A))
disp(right(A))

%% 【07】 系数何时确定
k = 3;
fixed = @(s) s.^2/k;
vary = @(s,d) s.^2/d;
k = 6;
disp([fixed(2) vary(2,k)])
fixed = @(s) s.^2/k;
disp([fixed(2) vary(2,k)])

%% 【08】 R1 位置和值
u = [1 3 5];
g = @(x) 2*x+1;
a = g(u);
disp(a)
disp([a(3) g(3) g(u(3))])
u(3) = 3;
disp([a(3) g(3) g(u(3))])
a = g(u);
disp([a(3) g(3) g(u(3))])

%% 【09】 D1 一对记录
t = [0 1 2];
u = 1 + 2*t;
v = 1 + t.^2;
disp([t.' u.' v.'])

%% 【10】 P1 两个电阻的功率
u = [0;2;4];
R = 4;
fixed = @(v) v.^2/R;
powerAt = @(v,r) v.^2/r;
R = 8;
a = fixed(u);
b = powerAt(u,R);
disp([u a b])
disp(size(a))
disp(size(b))
