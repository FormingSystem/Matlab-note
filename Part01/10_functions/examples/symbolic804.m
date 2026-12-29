%% 【01】 写出等式并验精确解
syms x
eq = (x-2)^2 == sym(2);
s = solve(eq,x);
disp(char(s))
disp(class(s))
disp(size(s))
d = subs((x-2)^2,x,s)-2;
disp(char(simplify(d)))

%% 【02】 指定要解的字母
syms x a
eq = x^2 == a;
sx = solve(eq,x);
sa = solve(eq,a);
disp(char(sx))
disp(char(sa))
disp(char(solve(x^2-a,x)))

%% 【03】 限制为实数解
syms x
u = solve(x^2==-4,x);
v = solve(x^2==-4,x,Real=true);
w = solve(x^2==4,x,Real=true);
disp(char(u))
disp(char(v))
disp(isempty(v))
disp(char(w))

%% 【04】 正数假设与搜索区间
syms x positive
eq = x^2 == 2;
disp(char(assumptions(x)))
s = solve(eq,x);
u = vpasolve(eq,x);
v = vpasolve(eq,x,[-2 -1]);
disp(char(s))
disp(char(vpa(u,8)))
disp(char(vpa(v,8)))
assume(x,'clear')
disp(isempty(assumptions(x)))

%% 【05】 一段搜索会列出所有解吗
syms x
eq = sin(x) == sym(1)/2;
for span = {[0 pi],[0 1],[2 3],[4 5]}
    s = vpasolve(eq,x,span{1});
    disp(char(vpa(s,10)))
end

%% 【06】 交付后再验算一次
syms x
eq = sin(x) == sym(1)/2;
a = vpasolve(eq,x,[0 1]);
b = vpasolve(eq,x,[2 3]);
s = [a;b];
X = sort(double(s(:)));
disp(class(s))
disp(class(X))
disp(size(X))
disp(abs(sin(X)-0.5)<=1e-12)

%% 【07】 P3 先保留原分母
syms x
N = x^2-4;
D = x-2;
c = solve(N==0,x,Real=true);
d = subs(D,x,c);
disp(char([c d]))
s = c(isAlways(d~=0));
X = double(s(:));
disp(char(s))
disp(X)
disp(abs((X.^2-4)./(X-2))<=1e-12)

%% 【08】 P4 余弦曲线的两个交点
syms x
eq = cos(x) == sym(1)/2;
a = vpasolve(eq,x,[0 2]);
b = vpasolve(eq,x,[4 6]);
X = sort(double([a;b]));
disp(X)
ok = isequal(size(X),[2 1]) ...
    && all(abs(cos(X)-0.5)<=1e-12) ...
    && all(abs(X-[pi/3;5*pi/3])<=1e-12);
disp(ok)
