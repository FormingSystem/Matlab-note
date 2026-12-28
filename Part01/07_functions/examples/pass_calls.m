%% 【01】先传入函数名对应的句柄
% 文件 apply75.m
v = [-3 2];
disp(apply75(@abs,v))
disp(apply75(@(u) u.^2,v))
%% 【02】把已有的句柄传进去
% 文件 apply75.m
op = @abs;
disp(class(op))
a = apply75(op,-4);
b = apply75(@abs,-4);
disp([a b])
%% 【03】先算出了数再传入
% 文件 apply75.m
x = abs(-4);
disp(class(x))
disp(apply75(x,1))
disp(apply75(@abs,1))
%% 【04】把下标换成负数
% 文件 apply75.m
r = 90;
%! r = apply75(abs(-4),-1);
%% 【05】调用次数由谁决定
% 文件 steps75.m
[inc,count] = makeTick75();
a = steps75(inc,3,0);
disp([a count()])
b = steps75(inc,3,2);
disp([b count()])
%% 【06】整行一次和逐点三次
% 文件 each75.m
f = @(x) x.^2;
v = [3 -1 2];
disp(apply75(f,v))
disp(each75(f,v))
%% 【07】整行只收一个值
% 文件 each75.m
v = [3 -1 2];
disp(apply75(@max,v))
disp(each75(@max,v))
%% 【08】同形却不等价
% 文件 each75.m
f = @(x) x-x(1);
v = [3 -1 2];
disp(apply75(f,v))
disp(each75(f,v))
%% 【09】转置后相减
% 文件 apply75.m
col = @(x) x.';
disp(apply75(col,2)-2)
v = [2 5]; y = apply75(col,v);
disp(size(y))
disp(y-v)
%% 【10】外层取一项或两项
% 文件 pair75.m
v = [2 7 7];
f = @(x) max(x);
disp(pair75(f,v))
[a,b] = pair75(f,v);
disp([a b])
%% 【11】数组里的两项不是两个输出
% 文件 pair75.m
span = @(x) [min(x) max(x)];
disp(apply75(span,[2 7]))
%! disp(pair75(span,[2 7]))
%% 【12】外层只接一项也能调用
% 文件 pair75.m
both = @(x) deal(x+1,x-1);
disp(pair75(both,5))
[a,b] = pair75(both,5);
disp([a b])
%% 【13】内层少取一项
% 文件 apply75.m
both = @(x) deal(x+1,x-1);
%! disp(apply75(both,5))
%% 【14】显式转交增益与偏置
% 文件 tune75.m
cal = @(u,g,c) g.*u+c;
v = [2 5];
disp(tune75(cal,v,3,1))
disp(tune75(cal,v,3,4))
%% 【15】缺少内层的两个输入
% 文件 apply75.m
cal = @(u,g,c) g.*u+c;
%! disp(apply75(cal,[2 5]))
%% 【16】外层不能多收参数
% 文件 apply75.m
cal = @(u,g,c) g.*u+c;
%! disp(apply75(cal,[2 5],3,1))
%% 【17】固定两个参数再传
% 文件 apply75.m
cal = @(u,g,c) g.*u+c;
k = 3; b = 1;
h = @(x) cal(x,k,b); b = 4;
disp(apply75(h,[2 5]))
disp(apply75(@(x) cal(x,k,b),[2 5]))
%% 【18】两次都能算完
% 文件 apply75.m
alt = @(g,c,u) g.*u+c;
ok = @(x) alt(3,1,x);
bad = @(x) alt(1,3,x);
disp(apply75(ok,[2 5]))
disp(apply75(bad,[2 5]))
%% 【19】把一元函数交给 fzero
% 文件 target75.m
target75
disp([g(1) g(5)])
r = fzero(g,[1 5]);
disp([r model(r,gain) g(r)])
%% 【20】换目标后重新求零
% 文件 target75.m
target75
target = 8;
g = @(u) model(u,gain)-target;
disp([g(1) g(5)])
r=fzero(g,[1 5]); disp([r 2*r^2 g(r)])
%% 【21】端点同号也可能有零点
% 文件 touch75.m
touch75
disp([g(1) g(2) g(3)])
%! r = fzero(g,[1 3]);
%% 【22】传入位置函数
% 文件 travel75.m
s = @(t) t.^2;
disp([s(1) s(2)])
disp(travel75(s,1,2))
%% 【23】误传采样表
% 文件 travel75.m
s = @(t) t.^2;
p = s([0 1 2]);
disp(p)
disp([p(1) p(2)])
disp(travel75(p,1,2))
%% 【24】匀速掩盖错误
% 文件 travel75.m
u = @(t) 2*t; s = @(t) t.^2;
t = [0 1 2];
pair = @(f) [travel75(f,1,2) ...
    travel75(f(t),1,2)];
disp(pair(u)), disp(pair(s))
%% 【25】从零秒开始
% 文件 travel75.m
s = @(t) t.^2;
p = s([0 1 2]);
disp(travel75(s,0,1))
%! disp(travel75(p,0,1))
%% 【26】按时间查表
% 文件 sample75.m
t = [0 1 3]; p = [0 1 9];
disp(sample75(t,p,1,3))
disp(isempty(sample75(t,p,1,2)))
t = [1 1 3];
disp(isempty(sample75(t,p,1,3)))
%% 【27】练习 R1 旧系数和两次调用
% 文件 steps75.m
k = 2; h = @(x) k*x+1;
k = 3;
disp(steps75(h,1,2))
disp(steps75(@(x) k*x+1,1,2))
%% 【28】练习 R2 忽略哪一项
% 文件 pair75.m
v = [5 -2 1 -2];
[~,j] = pair75(@min,v);
disp(j)
%% 【29】练习 D1 一项通过两项失败
% 文件 apply75.m
f = @(x) abs(sum(x));
disp([apply75(f,-3) each75(f,-3)])
disp(apply75(f,[-3 3]))
disp(each75(f,[-3 3]))
%% 【30】练习 P1 先校正再求差
% 文件 offset75.m
g = @(x) 2*x+5;
v = [1 3 6];
disp(offset75(g,v,3))
disp(g(v-3))
%% 【31】练习 P2 首次触界
% 文件 first75.m
limit = 4; hit = @(u) abs(u)>=limit;
disp(first75(hit,[1 -4 6]))
disp(isempty(first75(hit,[1 2])))
disp(isempty(first75(hit,[])))
