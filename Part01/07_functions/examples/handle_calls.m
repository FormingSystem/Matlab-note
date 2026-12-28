%% 【01】得到、查看和使用句柄
% 文件 rules74.m
rules74
disp(class(h))
disp(isa(h,'function_handle'))
disp(func2str(h))
disp(h(v))
%% 【02】同一组数的三种调用
% 文件 rules74.m
rules74
disp(abs(v))
disp(h(v))
disp(feval(h,v))
%% 【03】改绑与清除名字
% 文件 rules74.m
rules74
g = h; h = @sum;
disp(h(v))
clear h
disp(g(v))
%% 【04】带出局部函数的句柄
% 文件 getRule74.m
h = getRule74();
disp(class(h))
disp(h(5))
%% 【05】从文件外直接写局部函数名
% 文件 getRule74.m
%! disp(liftCode74(5))
%% 【06】零输入的调用
% 文件 noArg74.m
noArg74
disp(class(h))
disp(h())
%% 【07】空数组也算一个输入
% 文件 oneArg74.m
oneArg74
disp(h([]))
disp(h([2 4 6]))
%% 【08】两个位置的顺序
% 文件 twoArgs74.m
twoArgs74
disp(h(8,3))
disp(h(3,8))
%% 【09】少传一个要读取的量
% 文件 twoArgs74.m
twoArgs74
%! disp(h(8))
%% 【10】给零输入函数传空数组
% 文件 noArg74.m
noArg74
%! disp(h([]))
%% 【11】什么时候读取第二项
% 文件 takeSecond74.m
takeSecond74
disp(pick([8 3]))
%! disp(pick(8))
%% 【12】同名形参与外部系数
% 文件 freeze74.m
freeze74
disp([x k f(4)])
disp(f([3 5]))
%% 【13】改值与清变量
% 文件 freeze74.m
freeze74
k = 5; disp(f(4))
clear k
disp(f(4))
%% 【14】同一表达式重新创建
% 文件 freeze74.m
freeze74
g = f; k = 5; f = @(x) k.*x;
disp(func2str(g))
disp(func2str(f))
disp([g(4) f(4)])
%% 【15】把系数列为第二个形参
% 文件 openGain74.m
openGain74
k = 2; a = f(4,k);
k = 5; b = f(4,k);
disp([a b])
%% 【16】写入与只读
% 文件 makeSum74.m
[add,read] = makeSum74(10);
disp(read())
disp(add(3))
disp(read())
%% 【17】复制句柄再清除原名
% 文件 makeSum74.m
[add,read] = makeSum74(10);
copy = add; clear add
disp(copy(3))
disp(read())
%% 【18】两次创建的状态
% 文件 makeSum74.m
[a,ra] = makeSum74(10);
[b,rb] = makeSum74(10);
a(3); b(-2);
disp([ra() rb()])
%% 【19】改绑后再读原来的状态
% 文件 makeSum74.m
[a,ra] = makeSum74(10);
a(3);
[a,rb] = makeSum74(0);
a(2); clear a
disp([ra() rb()])
%% 【20】方阵上的两种平方
% 文件 squareRules74.m
squareRules74
A = [1 2;3 4];
disp(whole(A))
disp(each(A))
%% 【21】非方阵上的平方
% 文件 squareRules74.m
squareRules74
A = [2 3 4];
disp(each(A))
%! disp(whole(A))
%% 【22】行与列一起参与运算
% 文件 offsets74.m
offsets74
x = [8 9 10]; d = [1;3];
y = shift(x,d);
disp(size(y))
disp(y)
%% 【23】把两个端点放在一个数组中
% 文件 ends74.m
ends74
r = endsOf([4 1 8]);
disp(r)
disp(size(r))
%% 【24】一个数组不能拆成两项输出
% 文件 ends74.m
ends74
%! [a,b] = endsOf([4 1 8]);
%% 【25】将输出请求交给 max
% 文件 peakRule74.m
peakRule74
v = [4 8 8];
p = peak(v);
[q,j] = peak(v);
disp([p q j])
%% 【26】用 deal 分给两个位置
% 文件 pairRule74.m
pairRule74
[a,b] = pair(4);
[~,d] = pair(4);
disp([a b d])
%% 【27】只请求一个位置
% 文件 pairRule74.m
pairRule74
%! a = pair(4);
%% 【28】从元胞中取出计算规则
% 文件 choose74.m
choose74
disp(class(rules(2)))
g = rules{2};
disp(class(g))
disp(g([-3 2]))
%% 【29】只换电容
% 文件 chargeOld74.m
chargeOld74
disp(u(t0))
C = 20e-6;
disp(1000*tau)
disp(u(t0))
%% 【30】重新计算时间常数
% 文件 chargeOld74.m
chargeOld74
C = 20e-6; tau = R*C;
disp(1000*tau)
disp(u(t0))
%% 【31】重建并对照旧句柄
% 文件 chargeOld74.m
chargeOld74
C = 20e-6; tau = R*C;
w = @(t) V.*(1-exp(-t./tau));
disp([u(0) w(0); u(t0) w(t0)])
%% 【32】逐次传入时间常数
% 文件 chargeByT74.m
chargeByT74
disp([1000*t; u(t,T1); u(t,T2)])
%% 【33】R1　旧句柄与新输入
% 文件 oldInput74.m
oldInput74
d = 8;
disp([g(d) f(d)])
%% 【34】R2　两个读数口
% 文件 makeSum74.m
[a,r] = makeSum74(5);
q = r; a(-2);
[a,r] = makeSum74(1);
a(4);
disp([q() r()])
%% 【35】D1　一列数据的平方
% 文件 columnBad74.m
columnBad74
disp(sq(3))
%! disp(sq([3;4]))
%% 【36】D1　改用逐项平方
% 文件 columnOk74.m
columnOk74
disp(sq(3))
disp(sq([3;4]))
%% 【37】P1　两端偏差
% 文件 deviations74.m
deviations74
[a,b] = diffs([5 1 8],4);
[c,d] = diffs([5 1 8],6);
disp([a b;c d])
%% 【38】P2　独立的峰值记录
% 文件 makePeak74.m
[a,ra] = makePeak74();
[b,rb] = makePeak74();
disp(isempty(ra()))
a([-5 -2]); b(4); a(-6);
disp([ra() rb()])
