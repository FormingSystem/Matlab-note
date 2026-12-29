%% 【01】 一次代入与生成句柄
syms r a u
E = u*r/(a+r);
s = subs(E,[r a u],[1500 1000 5]);
g = matlabFunction(E);
disp(class(s))
disp(char(s))
disp(class(g))
disp(func2str(g))
disp([g(1500,1000,5) g(1000,1500,5)])

%% 【02】 明确列出三个输入
syms r a u
E = u*r/(a+r);
f = matlabFunction(E,Vars=[r a u]);
hand = @(r,a,u) u.*r./(a+r);
R = [500;1500;1000];
A = [2000;1000;250];
v = f(R,A,5);
w = hand(R,A,5);
disp(func2str(f))
disp([v w [1;3;4]])
disp(isequal(size(v),[3 1]))

%% 【03】 减少输入前先固定数值
syms r a u
E = u*r/(a+r);
try
    matlabFunction(E,Vars=[r a]);
catch err
    disp(endsWith(err.identifier,'FreeVariable'))
end
E = subs(E,u,5);
f = matlabFunction(E,Vars=[r a]);
E = 2*E;
h = matlabFunction(E,Vars=[r a]);
disp([f(1500,1000) h(1500,1000)])

%% 【04】 把两只电阻放在一个实参中
syms r a u
E = u*r/(a+r);
rows = matlabFunction(E,Vars={[r a],u});
cols = matlabFunction(E,Vars={[r;a],u});
P = [500 2000;1500 1000;1000 250];
x = rows(P,5);
y = cols(P.',5);
fprintf('%d  %d\n',nargin(rows),nargin(cols))
disp([size(x);size(y)])
disp([x y.'])

%% 【05】 方阵中每组究竟在哪里
syms r a u
E = u*r/(a+r);
rows = matlabFunction(E,Vars={[r a],u});
cols = matlabFunction(E,Vars={[r;a],u});
P = [500 2000;1500 1000];
x = rows(P,5);
y = cols(P,5);
disp([x y.'])
extra = [P [20;30]];
disp(isequal(rows(extra,5),x))
disp(size(extra,2)==2)

%% 【06】 另一项输入也要对齐
syms r a u
E = u*r/(a+r);
f = matlabFunction(E,Vars={[r a],u});
P = [500 2000;1500 1000;1000 250];
U = [5;10;15];
v = f(P,U);
gridV = f(P,U.');
disp(v)
disp(gridV)

%% 【07】 两个输出要接几个位置
syms r a u
E = u*r/(a+r);
J = u/(a+r);
f = matlabFunction(E,J,Vars=[r a u]);
[v,amps] = f(1500,1000,5);
disp([v amps])
try
    one = f(1500,1000,5);
catch err
    disp(erase(err.identifier,'MATLAB:'))
end
[onlyV,~] = f(1500,1000,5);
disp(onlyV)

%% 【08】 一个输出里的两个分量
syms r a u
E = u*r/(a+r);
J = u/(a+r);
f = matlabFunction([E;J],Vars=[r a u]);
R = [500 1500 1000];
x = f(R,1000,5);
y = f(R.',1000,5);
disp([size(x);size(y)])
disp(x)
disp(isequal(y,[x(1,:).';x(2,:).']))

%% 【09】 在新目录生成并调用文件
syms r a u
E = u*r/(a+r);
J = u/(a+r);
pwd0 = pwd;
folder = tempname;
[ok,msg] = mkdir(folder); assert(ok && isempty(msg))
fp9 = fullfile(folder,'divider805.m');
matlabFunction(E,J,File=fp9,Vars=[r a u], ...
    Outputs={'v','amps'});
back = onCleanup(@() cd(pwd0));
cd(folder)
hit = strcmp(which('divider805'),fp9); assert(hit)
[v,amps] = divider805(1500,1000,5);
disp(hit), disp([v amps divider805(1500,1000,5)])
clear back

%% 【10】 R2 改了式子以后
syms r a
E = 6*r/(a+r);
f = matlabFunction(E,Vars=[r a]);
E = subs(E,a,900);
h = matlabFunction(E,Vars=r);
disp([nargin(f) nargin(h)])
disp([f(300,900) h(300)])
disp([f(300,300) h(300)])

%% 【11】 D2 方阵中的两种方向
syms r a
E = 6*r/(a+r);
f = matlabFunction(E,Vars={[r;a]});
P = [300 900;600 300];
wrong = f(P);
v = f(P.').';
disp([wrong.' v])
disp(size(v))

%% 【12】 P2 位移与速度的两个输出
syms a t
s = a*t^2/2;
w = a*t;
f = matlabFunction(s,w,Vars=[t a]);
T = [1;2;3];
[X,W] = f(T,2);
disp([X W])
ok = isequal(size(X),size(W),[3 1]) ...
    && all(abs(X-[1;4;9])<=1e-12) ...
    && all(abs(W-[2;4;6])<=1e-12);
disp(ok)
