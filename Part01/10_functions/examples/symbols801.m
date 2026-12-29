%% 【01】 建立符号式
syms z
E = z^2/sym(3);
disp(class(z))
disp(class(E))
disp(size(E))
disp(char(E))

%% 【02】 保留工作区原值
t = 8;
z = sym('t');
E = z^2/sym(3);
disp(t)
disp(char(z))
disp(char(E))
t = 2;
disp(char(E))
disp(char(subs(E,z,t)))

%% 【03】 替换与数值转换
syms z
E = z^2/sym(3);
q = subs(E,z,2);
y = double(q);
disp(char(E))
disp(char(q))
disp(class(q))
disp(class(y))
disp(y)

%% 【04】 参数还在式子里
syms z a
E = a*z^2;
q = subs(E,z,2);
disp(char(q))
try
    disp(double(q))
catch problem
    tag = split(problem.identifier,':');
    disp(tag{end})
end
v = subs(q,a,sym(1)/sym(3));
disp(char(v))
disp(double(v))

%% 【05】 先除还是先转成符号数
r = sym(1)/sym(3);
d = 1/3;
b = sym(d);
c = sym(d,'f');
disp(class(d))
disp(char(r))
disp(char(b))
disp(isequal(c,r))
disp(isequal(double(r),d))

%% 【06】 S1 保留参数的换算式
u = 9;
z = sym('u');
syms b
E = b + z^2/sym(5);
q = subs(E,z,2);
r = subs(q,b,1);
disp(u)
disp(char(q))
disp(char(r))
disp(double(r))
