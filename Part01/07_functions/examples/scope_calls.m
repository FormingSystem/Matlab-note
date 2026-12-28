%% 【01】在调用处运行脚本
% 文件 raiseLevel73.m
level73 = 8;
disp(level73)
raiseLevel73
disp([level73 twice73])
%% 【02】在函数中运行同一脚本
% 文件 inRoom73.m
level73 = 8; twice73 = 40;
row = inRoom73(3);
disp(row)
disp([level73 twice73])
%% 【03】哪一处缺了输入
% 文件 noInput73.m
level73 = 8;
%! disp(noInput73())
%% 【04】条件成立时建立变量
% 文件 branchRoom73.m
disp(branchRoom73(true))
%% 【05】下一次跳过分支
% 文件 branchRoom73.m
disp(branchRoom73(false))
%% 【06】局部函数无参读取
% 文件 readLocal73.m
%! disp(readLocal73())
%% 【07】局部函数无参写入
% 文件 writeLocal73.m
disp(writeLocal73())
%% 【08】助手有形参却没有收到值
% 文件 passLocal73.m
%! disp(passLocal73())
%% 【09】把实参交给助手
% 文件 passLocal73.m
disp(passLocal73(3))
%% 【10】脚本调用本文件的局部函数
% 文件 runTrim73.m
runTrim73
disp([raw73 net73])
%% 【11】从文件外直呼助手
% 文件 runTrim73.m
%! disp(trimCode73(8,3))
%% 【12】把无参读取放进父函数
% 文件 readNested73.m
disp(readNested73())
%% 【13】把无参写入放进父函数
% 文件 writeNested73.m
disp(writeNested73())
%% 【14】形参与共享量
% 文件 shareSum73.m
a = shareSum73(9);
b = shareSum73(1);
disp([a;b])
%% 【15】脚本试图增加新名字
% 文件 staticBad73.m
%! disp(staticBad73())
%% 【16】先在父函数建立名字
% 文件 staticOk73.m
disp(staticOk73())
%% 【17】普通局部量每次从头开始
% 文件 fresh73.m
a = fresh73(); b = fresh73();
disp([a b])
%% 【18】清除接收变量
% 文件 tick73.m
clear tick73
a = tick73(); disp(a)
clear a
b = tick73(); disp(b)
clear tick73
%% 【19】清除已返回的函数
% 文件 tick73.m
clear tick73
a = tick73();
clear tick73
b = tick73(); disp([a b])
clear tick73
%% 【20】空数组也是历史值
% 文件 previous73.m
clear previous73
a = previous73([]);
b = previous73(7); c = previous73(2);
disp([a isempty(b) c])
clear previous73
%% 【21】只清当前名字
% 文件 globalTrial73.m
r = globalTrial73(false);
disp(r)
disp(ismember( ...
    'bookZero73',who('global')))
%% 【22】清除指定全局量
% 文件 globalTrial73.m
r = globalTrial73(true);
disp(r)
disp(ismember( ...
    'bookZero73',who('global')))
%% 【23】把零点写进输入表
% 文件 passZero73.m
x = 9;
a = passZero73(x,5);
b = passZero73(x,2);
disp([a b])
%% 【24】单路连续两批
% 文件 oneCount73.m
clear oneCount73
a = oneCount73([7 8]);
b = oneCount73(3);
disp([a b])
clear oneCount73
%% 【25】换路后总数仍然正确
% 文件 oneCount73.m
clear oneCount73
A = oneCount73([7 8]);
B = oneCount73(3);
disp([A B])
clear oneCount73
%% 【26】逐路保存并交错更新
% 文件 addCount73.m
a = 0; b = 0;
a = addCount73(a,[7 8]);
b = addCount73(b,3); disp([a b a+b])
a = addCount73(a,6); disp([a b a+b])
%% 【27】空批与单路复位
% 文件 addCount73.m
a = 3; b = 1;
a = addCount73(a,[]); disp([a b])
a = 0; disp([a b])
a = addCount73(a,9); disp([a b])
%% 【28】R1　同名的输入
% 文件 localStep73.m
x = 9;
y = localStep73(5);
disp([x y])
%% 【29】R2　重新起算
% 文件 carry73.m
clear carry73
a = carry73(4); b = carry73(-1);
clear carry73
c = carry73(2); disp([a b c])
clear carry73
%% 【30】D1　首批正确的程序
% 文件 badTotal73.m
clear badTotal73
a = badTotal73([2 3]);
b = badTotal73(4);
disp([a b])
clear badTotal73
%% 【31】D1　保留上批合计
% 文件 goodTotal73.m
clear goodTotal73
a = goodTotal73([2 3]);
b = goodTotal73(4);
c = goodTotal73([]); disp([a b c])
clear goodTotal73
%% 【32】P1　共用本次的零点
% 文件 netPair73.m
a = netPair73(8,5,3);
b = netPair73(8,5,6);
disp([a;b])
%% 【33】P2　分批计算均值
% 文件 updateMean73.m
[s,n,m] = updateMean73(0,0,[]);
disp(isempty(m))
[s,n,m] = updateMean73(s,n,[2 4]);
[s,n,m] = updateMean73(s,n,9);
disp([s n m])
