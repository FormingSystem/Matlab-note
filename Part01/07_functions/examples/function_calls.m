%% 【01】第一次调用
% 文件 squareReading.m
a = 3;
b = squareReading(a)
disp(a)
%% 【02】同名不等于同一个量
% 文件 squareReading.m
x = 8; y = 12;
b = squareReading(3);
disp([x y b])
%% 【03】把结果再用一次
% 文件 squareReading.m
a = -2;
a = squareReading(a);
disp([a squareReading(a)])
%% 【04】不提供输入
% 文件 testRow.m
a = testRow();
disp(a)
disp(size(a))
%% 【05】只显示，不交回数值
% 文件 showSquare.m
showSquare(3);
disp(5)
%% 【06】向无输出的函数要结果
% 文件 showSquare.m
%! y = showSquare(3);
%% 【07】两入两出
% 文件 spanMid.m
[w,c] = spanMid(2,8);
disp([w c])
u = spanMid(2,8);
disp(u)
%% 【08】交换实参和接收名
% 文件 spanMid.m
[c,w] = spanMid(8,2);
disp([c w])
%% 【09】先算实参，再用返回值
% 文件 squareReading.m
a = 2;
b = 1 + squareReading(a+1);
disp([a b])
disp(squareReading(b))
%% 【10】分号与默认结果
% 文件 squareReading.m
squareReading(3)
squareReading(4);
disp(ans)
b = squareReading(5);
disp([ans b])
%% 【11】一行和一列
% 文件 squareReading.m
a = [-2 0 3];
disp(squareReading(a))
disp(squareReading(a.'))
%% 【12】同一个数和一张方表
% 文件 matrixTrial.m
disp(matrixTrial(3))
A = [1 2;3 4];
disp(matrixTrial(A))
disp(squareReading(A))
%% 【13】帮助与文件位置
% 文件 squareReading.m
help squareReading
p = which('squareReading');
disp(endsWith(p,'squareReading.m'))
%% 【14】同名变量改变圆括号的含义
% 文件 squareReading.m
squareReading = [7 8 9];
disp(squareReading(2))
clear squareReading
disp(squareReading(2))
%% 【15】少给一个输入
% 文件 spanMid.m
%! w = spanMid(2);
%% 【16】没有给输出赋值
% 文件 positiveTrial.m
%! y = positiveTrial(0);
%% 【17】在分支前给默认值
% 文件 positiveValue.m
disp([positiveValue(-1) ...
      positiveValue(0) ...
      positiveValue(3)])
%% 【18】一次交回两个位置数
% 文件 firstTrip.m
A = [3 2 4 3 4;4 3 3 -1 5; ...
     3 3 -1 -1 4];
h = firstTrip(A);
disp(h)
disp(size(h))
%% 【19】换值、断帧与空表
% 文件 firstTrip.m
A = [3 2 4 3 4;4 2 3 -1 5; ...
     3 3 -1 -1 4];
disp(firstTrip(A))
disp(firstTrip([3 -1 3]))
disp(firstTrip(zeros(3,0)))
%% 【20】一个输出不能拆成两个
% 文件 firstTrip.m
%! [k,r] = firstTrip([3 3]);
%% 【21】R1　改了哪个量
% 文件 shiftReading.m
x = 9; d = 2;
y = shiftReading(x,d);
disp([x d y])
%% 【22】R2　按哪个次序接收
% 文件 spanMid.m
a = 2; b = 6;
[b,a] = spanMid(a,b+2);
disp([a b])
%% 【23】D1　输入换了，答案没变
% 文件 offsetTrial.m
disp([offsetTrial(2) offsetTrial(5)])
%% 【24】D1　保留传入的值
% 文件 addOne.m
disp([addOne(2) addOne(5)])
%% 【25】P1　电阻功率
% 文件 resistorPower.m
i = [0 0.5 1];
p = resistorPower(i,8);
disp(p)
disp(resistorPower(i.',8))
%% 【26】P2　每路各交一行
% 文件 tripReport.m
A = [3 2 4 3 4;4 3 3 -1 5; ...
     3 3 -1 -1 4];
out = tripReport(A);
disp(out)
%% 【27】补例　无输入也无输出
% 文件 bellOnce.m
bellOnce();
