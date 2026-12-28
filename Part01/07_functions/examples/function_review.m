%% 【01】R1 接收名换了位置
% 文件 split78.m
a = 2; b = 8;
[mid,a] = split78(a,b);
disp([mid a b])
%% 【02】R2 可变列表里的位置
% 文件 slot78.m
disp(slot78(4))
[y,n] = slot78(4);
disp([y n])
[y,~,g] = slot78(4,3);
disp([y g])
%% 【03】R3 谁和谁共用总量
% 文件 sum78.m
step = sum78(10); again = step;
p = step(2);
q78 = again(-3);
disp([p q78])
%% 【04】R3 从同一份初值分开算
% 文件 add78.m
a = 10; b = a;
a = add78(a,2);
b = add78(b,-3);
disp([a b add78(a,-3)])
%% 【05】R4 一次传完与分别传入
% 文件 apply78.m
rule = @(u) u-sum(u);
[a,b] = apply78(rule,[2 5]);
disp(a)
disp(b)
%% 【06】R4 换成合法下标
% 文件 apply78.m
[a,b] = apply78([20 50],[2 1]);
disp(a)
disp(b)
%% 【07】R5 内层结果交给谁
% 文件 route76.m
s = @(t) t.^2;
d = 90; mm = 80;
[d,mm] = route76(s,[1 2]);
disp([d mm])
%% 【08】D1 同名的变量和函数
% 文件 shadow78.m
disp([shadow78(1) scale78(1)])
disp([shadow78(2) scale78(2)])
%% 【09】D1 保留表并调用函数
% 文件 scale78.m
ref = [2 8];
disp([ref(2) scale78(2)])
%% 【10】D2 单输出通过后再要两项
% 文件 miss78.m
disp(miss78([]))
v = 7; k = 8;
%! [v,k] = miss78([]);
%% 【11】D2 所有返回路径都交齐
% 文件 peak78.m
[v,k] = peak78([]);
disp([v k])
[v,k] = peak78([0 0]);
disp([v k])
%% 【12】D3 换了系数再测一次
% 文件 cal78.m
g = 2; old = @(x) g*x;
g = 3; fresh = @(x) g*x;
disp([old(0) fresh(0) cal78(0,g)])
disp([old(4) fresh(4) cal78(4,g)])
%% 【13】P1 一列读数的首个越限时刻
% 文件 hit78.m
t = [0;2;5];
[k,s] = hit78(t,[5;7;9],5);
disp([k s])
[k,s] = hit78(t,[8;7;6],5);
disp([k s])
%% 【14】P1 没有可用下标
% 文件 hit78.m
[k,s] = hit78([0;2],[5;4],5);
disp([k s])
z = zeros(0,1);
[k,s] = hit78(z,z,5);
disp([k s])
%% 【15】P2 逐笔换算毫安
% 文件 col78.m
x = [2;5;1];
disp(col78(@(c) 2*c,x))
%! col78(@(c) [c c],x);
%% 【16】P2 从哪一笔起不再可信
% 文件 col78.m
f = @(c) 1/(c-2);
disp(col78(f,[1;3]))
%! col78(f,[1;2;3]);
%% 【17】P3 拆出时间列与标定列
% 文件 table78.m
A = [10 2 3;12 3 1;15 4 4];
[t,Y] = table78(A,[2 1],0.001);
disp(t.')
disp(Y)
%% 【18】P3 单帧与列数不符
% 文件 table78.m
[t,Y] = table78([4 3],2,1);
disp([t Y])
%! table78([4 3 1],2,1);
%% 【19】P3 先检查时刻
% 文件 seconds78.m
A = [10 1;12 2;12 3;9 4];
t = seconds78(A(1:2,:),0.001);
disp(t.')
%! seconds78(A,0.001);
%% 【20】P4 各路首帧与时刻
% 文件 alarm78.m
A = [10 2 6;12 3 1;15 4 4];
[k,s] = alarm78(A,[2 1],0.001,5);
disp(k)
disp(s)
%% 【21】P4 同步更换时基和列序
% 文件 alarm78.m
B = [0 6 2;2 1 3;5 4 4];
B(:,1) = B(:,1)/1000;
[k,s] = alarm78(B,[1 2],1,5);
disp(k)
disp(s)
%% 【22】P4 缩减同一次失败
% 文件 order78.m
order78([10;12])
disp(1)
%! order78([12;12]);
