%% 【01】 给定一个量后还剩什么
syms x y t
E = 10*x + y;
F = subs(E,x,t+1);
G = subs(E,x,2);
disp(char(E))
disp(char(F))
disp(char(G))
disp(char(symvar(G)))
disp(class(G))

%% 【02】 省略的参数来自哪里
syms x y
E = 10*x + y;
disp(char(symvar(E,1)))
disp(char(subs(E,3)))
disp(char(subs(E,y,3)))
x = 2;
y = 3;
disp(char(E))
disp(char(subs(E)))

%% 【03】 两列参数按位置对应
syms x y
E = 10*x + y;
A = subs(E,[x y],[2 3]);
B = subs(E,[x y],[3 2]);
C = subs(E,[y x],[3 2]);
disp(char([A B C]))
disp(char(symvar(A)))
disp(class(A))

%% 【04】 同时改名还是逐步计算
syms x y
E = 10*x + y;
A = subs(E,[x y],[y 3]);
F = subs(E,x,y);
B = subs(F,y,3);
G = subs(E,y,3);
C = subs(G,x,y);
disp(char(A))
disp(char(F))
disp(char(B))
disp(char(G))
disp(char(C))
disp(char(symvar(A)))
disp(char(symvar(B)))

%% 【05】 一行输入与一列输入
syms x
E = x^2 + 1;
v = [1 2 3];
A = subs(E,x,v);
B = subs(E,x,v.');
disp(char(A))
disp(char(B))
disp(size(A))
disp(size(B))

%% 【06】 同一帧的电压和电流
syms u c
E = u*c;
U = [2 3 4];
I = [4 2 5];
W = subs(E,{u,c},{U,I});
disp(char(W))
disp(size(W))
disp(class(W))
disp(double(W))

%% 【07】 行列不符与帧号错位
syms u c
E = u*c;
U = [2 3 4]; I = [4 2 5];
try
    subs(E,{u,c},{U,I.'});
catch err
    disp(err.identifier)
end
J = [2 4 5];
disp(char(subs(E,{u,c},{U,J})))
[ok,k] = ismember([1 2 3],[2 1 3]);
assert(all(ok))
disp(k)
disp(char(subs(E,{u,c},{U,J(k)})))

%% 【08】 有效位从哪一位开始数
a = sym(12345)/7;
b = sym(1)/70000;
p = vpa(a,5);
q = vpa(b,5);
disp(char(p))
disp(char(q))
disp(class(q))
disp(char(vpa(b,10)))

%% 【09】 只改这一次还是改默认值
r = sym(1)/7;
old = digits(12);
try
    disp(digits)
    disp(char(vpa(r)))
    disp(char(vpa(r,6)))
    disp(digits)
catch err
    digits(old)
    rethrow(err)
end
digits(old)
disp(digits == old)

%% 【10】 还剩字母能否转成数值
syms x b
E = x/3 + b;
F = subs(E,x,2);
disp(char(vpa(F,8)))
disp(char(symvar(F)))
G = subs(F,b,1);
disp(char(G))
disp(char(vpa(G,8)))
d = double(G);
disp(class(d))
fprintf('%.8f\n',d)

%% 【11】 查双精度中实际存了什么
r = sym(1)/3;
d = 1/3;
a = vpa(r,25);
b = vpa(d,25);
c = vpa(d,25,BoostPrecision=false);
disp(char(a))
disp(char(b))
disp(char(c))
disp(char(vpa(sym(d,'f'),25)))
e = abs(sym(d,'f')-r);
disp(char(vpa(e,6)))

%% 【12】 加进去的量还能减出来吗
for h = [1e-3 1e-18]
    a = (1+h)^2 - 1;
    b = 2*h + h^2;
    fprintf('%.4g  %.4g\n',a,b)
end
disp([h ~= 0, 1+h == 1, (1+h)^2 == 1])
disp(char(vpa(abs(sym(h,'f')-sym(10)^(-18)),5)))
disp(char(vpa(a,20)))

%% 【13】 先保留差再转换
syms x
E = (1+x)^2 - 1;
h = sym(1)/sym(10)^18;
r = subs(E,x,h);
s = 2*h + h^2;
disp(char(expand(E-(2*x+x^2))))
disp(isequal(r,s))
disp(char(vpa(r*sym(10)^18,20)))
disp(double(1+h)^2 - 1)
fprintf('%.6g\n',double(r))

%% 【14】 回到双精度的误差有多大
h = sym(1)/sym(10)^18;
r = 2*h + h^2;
d = double(r);
back = sym(d,'f');
e = abs(back-r);
disp(char(vpa(e,6)))
disp(char(vpa(e/abs(r),6)))
disp(char(vpa(back-r,6)))
disp(isAlways(e < sym(1)/sym(10)^32))

%% 【15】 R1 代入后谁还在
syms a b
E = a^2 + 2*b;
F = subs(E,a,b-1);
G = subs(F,b,3);
disp(char(F))
disp(char(symvar(F)))
disp(char(G))
disp(class(G))
disp(char(E))

%% 【16】 D1 相同的答案能作证吗
syms x y
F = 2*x - y;
A = subs(F,[x y],[y 4]);
B = subs(subs(F,x,y),y,4);
disp(char(A))
disp(char(B))
for t = [4 1]
    disp(char([subs(A,y,t) B]))
end

%% 【17】 P1 三帧的压降
syms u v
E = u-v;
a = [6 2 9];
b = [9 6 2];
U = [9 7 6];
V = [4 8 5];
[ok,k] = ismember(a,b);
assert(all(ok))
row = subs(E,{u,v},{U,V(k)});
D = row.';
disp(k)
disp(char(D))
disp(size(D))
disp(class(D))
disp(char(subs(E,{u,v},{U,V})))

%% 【18】 P2 临时改变默认精度
q = sym(2)/13;
old = digits(18);
try
    disp(char(vpa(q)))
    disp(char(vpa(q,7)))
    disp(digits)
catch err
    digits(old)
    rethrow(err)
end
digits(old)
disp(digits == old)

%% 【19】 P3 两个标称值的差
x = sym(10)^12;
s = sym(1)/sym(10)^6;
y = x+s;
early = double(y)-double(x);
ref = y-x;
late = double(ref);
disp(double(y) == double(x))
fprintf('%.5g  %.5g\n',early,late)
e1 = abs(sym(early,'f')-ref);
e2 = abs(sym(late,'f')-ref);
disp(char(vpa(e1,8)))
disp(char(vpa(e2,8)))
