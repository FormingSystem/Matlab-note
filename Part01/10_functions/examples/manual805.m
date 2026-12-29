%% 【01】 从一个输入到三个输入
V = @(R) 5*R./(1000+R);
f = @(r,a,u) u.*r./(a+r);
disp(V(1500))
disp(f(1500,1000,5))
disp(f(1500,1000,3.3))
disp(nargin(f))

%% 【02】 交换两只电阻的位置
f = @(r,a,u) u.*r./(a+r);
for r = [1000 1500]
    correct = f(r,1000,5);
    swapped = f(1000,r,5);
    fprintf('%4g  %3.1f  %3.1f\n', ...
        r,correct,swapped)
end

%% 【03】 一列答案与九种组合
f = @(r,a,u) u.*r./(a+r);
r = [500;1500;1000];
a = [2000;1000;250];
u = 5;
paired = f(r,a,u);
gridV = f(r,a.',u);
disp(paired)
disp(gridV)

%% 【04】 尺寸正确而组号错位
f = @(r,a,u) u.*r./(a+r);
id = [1;2;3];
r = [500;1500;1000];
a = [2000;1000;250];
order = [2;1;3];
bad = f(r,a(order),5);
disp([size(bad) isequal(id,id(order))])
for k = 1:3
    fprintf('%d  %d  %.4f\n', ...
        id(k),id(order(k)),bad(k))
end

%% 【05】 先看输入范围再验算
f = @(r,a,u) u.*r./(a+r);
r = [0;1500;4000];
a = 1000;
u = 5;
v = f(r,a,u);
allowed = r>=0 & r<=2000;
ref = [0;3;4];
closeV = abs(v-ref)<=1e-12;
disp([v closeV allowed])
ok = isequal(size(v),[3 1]) ...
    && all(closeV & allowed);
disp(ok)

%% 【06】 R1 相等的两只电阻
f = @(r,a,u) u.*r./(a+r);
disp([f(900,900,6) f(900,900,6)])
disp([f(300,900,6) f(900,300,6)])

%% 【07】 D1 三帧为何得到九个数
f = @(r,a,u) u.*r./(a+r);
r = [100;200;300];
a = [100;200;300];
u = [2 4 6];
wrong = f(r,a,u);
v = f(r,a,u.');
disp(wrong)
disp(v)

%% 【08】 P1 按批次换算功率
powerW = @(u,r) u.^2./r;
u = [2;3;6];
r = [8;3;9];
p = powerW(u,r);
ref = [0.5;3;4];
ok = isa(p,'double') && isreal(p) ...
    && isequal(size(p),[3 1]) ...
    && all(abs(p-ref)<=1e-12);
disp(p)
disp(ok)
