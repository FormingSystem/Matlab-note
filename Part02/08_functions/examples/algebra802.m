%% 【01】 先查分母再算斜率
syms x
N = x^2 - 1;
D = x - 1;
disp(char(N))
disp(char(D))
for t = [0 1 2]
    n = subs(N,x,t);
    d = subs(D,x,t);
    disp(char([sym(t) n d]))
end

%% 【02】 用整数比构造系数
syms x
k = sym(1)/sym(10);
P = k*x^2;
v = subs(P,x,3);
disp(char(k))
disp(char(P))
disp(char(v))
disp(class(v))
disp(double(v))

%% 【03】 加一发生在哪一步
b = sym(2)^53;
early = b + 1;
late = sym(2^53 + 1);
disp(char(b))
disp(char(early))
disp(char(late))
disp(char([early-b late-b]))

%% 【04】 把乘积展开
syms x
P = 3*(x-1)^2*(x+2);
E = expand(P);
disp(char(P))
disp(char(E))
disp(char(subs(P,x,2)))
disp(char(subs(E,x,2)))
disp(char(expand(P-E)))

%% 【05】 按哪个字母收集
syms x y
P = (x+y)^2 + x;
E = expand(P);
X = collect(E,x);
Y = collect(E,y);
disp(char(E))
disp(char(X))
disp(char(Y))
disp(char(expand(X-Y)))

%% 【06】 只展开算术部分
syms x y
E = (x+1)^2 + cos(x+y);
A = expand(E,ArithmeticOnly=true);
disp(char(A))
disp(char(expand(cos(x+y))))

%% 【07】 分解后再乘回
syms x
P = 3*x^3 - 9*x + 6;
F = factor(P);
R = prod(F);
disp(class(F))
disp(size(F))
disp(char(F))
disp(char(R))
disp(char(expand(R-P)))

%% 【08】 有理系数与根式
syms x
P = x^2 - 2;
A = factor(P);
B = factor(P,FactorMode='full');
disp(char(A))
disp(char(B))
disp(char(expand(prod(B)-P)))

%% 【09】 化简前后分别代入
syms x
N = x^2 - 1;
D = x - 1;
R = N/D;
S = simplify(R);
T = simplify(R,Steps=10);
disp(char(R))
disp(char(S))
disp(char(T))
disp(char(subs(D,x,1)))
disp(char(subs(S,x,1)))

%% 【10】 提取出的分母是谁的
syms x
N = x^2 - 1;
D = x - 1;
R = N/D;
[p,q] = numden(R);
disp(char(D))
disp(char(p))
disp(char(q))
disp(char(expand(p*D-q*N)))

%% 【11】 在原范围内用简式
syms x
N = x^2 - 1;
D = x - 1;
S = simplify(N/D);
for t = [0 1 2]
    d = subs(D,x,t);
    if isAlways(d == 0)
        fprintf('%d  skip\n',t)
    else
        v = subs(S,x,t);
        disp(char([sym(t) d v]))
    end
end

%% 【12】 同一平方根的三种结果
syms x
disp(char(simplify(sqrt(x^2))))
assume(x,'real')
disp(char(assumptions(x)))
disp(char(simplify(sqrt(x^2))))
assumeAlso(x > 0)
disp(char(assumptions(x)))
disp(char(simplify(sqrt(x^2))))
assume(x,'clear')
disp(isempty(assumptions(x)))

%% 【13】 替换条件还是追加条件
syms x
assume(x > 0)
assume(x < 3)
disp(char(assumptions(x)))
assume(x > 0)
assumeAlso(x < 3)
disp(char(assumptions(x)))
assume(x,'clear')
disp(isempty(assumptions(x)))

%% 【14】 清除条件后重算
syms x
assume(x > 0)
old = simplify(sqrt(x^2));
assume(x,'clear')
assume(x,'real')
fresh = simplify(sqrt(x^2));
disp(char(old))
disp(char(fresh))
disp(char(subs(old,x,-2)))
disp(char(subs(fresh,x,-2)))
assume(x,'clear')
disp(isempty(assumptions(x)))

%% 【15】 R1 两个标称系数之差
a = sym(7)/sym(10);
b = sym(6)/sym(10);
r = a-b;
d = 0.7-0.6;
disp(char(r))
disp(isequal(r,sym(1)/10))
disp(isequal(d,0.1))
disp(isequal(sym(d,'f'),r))

%% 【16】 D1 零点通过的错式
syms x b
P = (x+b)^2 - x^2;
wrong = b^2;
E = expand(P-wrong);
disp(char(E))
disp(char(subs(E,x,0)))
disp(char(subs(E,x,1)))
disp(char(subs(subs(E,x,1),b,2)))

%% 【17】 P1 还原三次多项式
syms u
P = 2*u^3 - 2*u^2 - 10*u - 6;
F = factor(P);
disp(char(F))
disp(char(prod(F)))
disp(char(expand(prod(F)-P)))

%% 【18】 P2 找全不能代入的点
syms z
N = z^2 - 4;
D = z^2 - z - 2;
S = simplify(N/D);
disp(char(factor(D)))
disp(char(S))
for t = [-1 0 2 3]
    if isAlways(subs(D,z,t) == 0)
        fprintf('%d  skip\n',t)
    else
        disp(char([sym(t) subs(S,z,t)]))
    end
end

%% 【19】 P3 偏差有没有方向
syms u
assume(u > 2)
old = simplify(sqrt((u-2)^2));
assume(u,'clear')
assume(u,'real')
fresh = simplify(sqrt((u-2)^2));
disp(char(old))
disp(char(fresh))
for t = [1 2 3]
    v = subs(fresh,u,t);
    disp(char([sym(t) v]))
end
assume(u,'clear')
disp(isempty(assumptions(u)))
