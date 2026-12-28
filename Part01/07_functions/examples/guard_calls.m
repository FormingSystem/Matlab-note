%% 【01】默认值与给定值
% 文件 gain77.m
disp(gain77(4))
disp(gain77(4,3))
%% 【02】空数组占了一个位置
% 文件 gain77.m
%! disp(gain77(4,[]))
%% 【03】零能通过尺寸检查吗
% 文件 gain77.m
%! disp(gain77(4,0))
%% 【04】实参先出错
% 文件 gain77.m
x = [4 5];
%! disp(gain77(x(0)))
%% 【05】一个数变成两个数
% 文件 pair77.m
disp(pair77(7))
disp(pair77([1;2]))
%% 【06】谁的类型发生了变化
% 文件 pair77.m
x = single([2;5]);
p = pair77(x);
disp(class(x))
disp(class(p))
disp(p)
%% 【07】字符变成数字
% 文件 pair77.m
disp(pair77('AB'))
%% 【08】长度无法调整
% 文件 pair77.m
%! disp(pair77([1 2 3]))
%% 【09】有限与实数
% 文件 pair77.m
disp(isreal(pair77([1i 2])))
%! disp(pair77([NaN 2]))
%% 【10】只要求行还不够
% 文件 row77.m
disp(row77(7))
disp(size(row77(zeros(1,0))))
disp(row77([1 2 3]))
%% 【11】保留方向检查
% 文件 row77.m
%! disp(row77([2;5]))
%% 【12】第一项就没有通过
% 文件 row77.m
%! disp(row77(single([2;5])))
%% 【13】原样要求两项
% 文件 strict77.m
disp(strict77([2 5]))
%! disp(strict77(7))
%% 【14】断言和旧结果
% 文件 rise77.m
r = rise77([1 4]);
disp(r)
%! r = rise77([4 4]);
%% 【15】找到第一个越界码
% 文件 codes77.m
disp(codes77([0 7]))
%! disp(codes77([0 8 9]))
%% 【16】只处理预期错误
% 文件 report77.m
report77([0 7])
report77([0 8 9])
disp(42)
%% 【17】其他错误仍向外传
% 文件 report77.m
%! report77([1 NaN])
%% 【18】在原包中确认首错
% 文件 ticks77.m
M = [0 4;1 8;2 5;2 3;1 2];
disp(diff(M(:,1)).')
%! disp(ticks77(M))
%% 【19】只留下原来的两帧
% 文件 ticks77.m
disp(diff([2;2]))
%! disp(ticks77([2 5;2 3]))
%% 【20】同名错误换了一对帧
% 文件 ticks77.m
disp(diff([1;1]))
%! disp(ticks77([1 8;1 2]))
%% 【21】删去一帧或移动终点
% 文件 ticks77.m
disp(ticks77(zeros(0,2)))
disp(ticks77([2 5]))
disp(ticks77([2 5;3 3]))
%! disp(ticks77([2 5;1 3]))
%% 【22】修第一处后再跑原包
% 文件 ticks77.m
M = [0 4;1 8;2 5;3 3;1 2];
disp(diff(M(:,1)).')
%! disp(ticks77(M))
%% 【23】只改第一个实参
% 文件 checked77.m
disp(checked77(@(t) t.^2,1,2))
%! disp(checked77([0 1 4],1,2))
%% 【24】端点相等或颠倒
% 文件 checked77.m
disp(checked77(@(t) t.^2,2,2))
%! disp(checked77(@(t) t.^2,2,1))
%% 【25】逐端检查位置
% 文件 at77.m
disp(at77(@(t) t.^2,2))
%! disp(at77(@(t) [t t],2))
%% 【26】整数相减也可能有限
% 文件 checked77.m
disp(uint8(1)-uint8(4))
%! disp(checked77(@(t) uint8(t),1,2))
%% 【27】两个有限位置之差
% 文件 checked77.m
disp(isfinite(realmax))
%! disp(checked77(@(t) t*realmax,-1,1))
%% 【28】毫秒数被当成秒数
% 文件 checked77.m
disp(checked77(@(t) 2*t,0,500))
disp(checked77(@(t) 2*t,0,500/1000))
%% 【29】换一种增益
% 文件 gain77.m
disp(gain77(0))
disp(gain77(3,1))
%! disp(gain77(3,[]))
%% 【30】不能从返回值还原输入
% 文件 pair77.m
disp(pair77(single(6)))
disp(pair77([6 6]))
%% 【31】原样验两次读数
% 文件 readings77.m
disp(readings77([3 1]))
disp(readings77([0 3.3]))
%! disp(readings77([0 3.4]))
%% 【32】迁移到新的重复时刻
% 文件 ticks77.m
disp(ticks77([6 2;7 9]))
%! disp(ticks77([6 2;6 9]))
