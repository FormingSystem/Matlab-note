%% 【01】先算实参，再改局部量
% 文件 moveZero.m
x = [8 11];
y = moveZero(x,1+2);
disp(x)
disp(y)
%% 【02】交换输入与写回
% 文件 moveZero.m
x = 8; d = 3;
disp(moveZero(d,x))
x = moveZero(x,d);
disp(x)
%% 【03】不取名字的输入
% 文件 keepSecond.m
y = keepSecond(7,30);
disp(y)
disp(~[0 1])
%% 【04】忽略的实参也要算
% 文件 keepSecond.m
a = 7;
%! y = keepSecond(a(2),30);
%% 【05】传入少于声明
% 文件 chooseGain.m
disp(nargin('chooseGain'))
disp(chooseGain(0))
%% 【06】只换第一个值
% 文件 chooseGain.m
%! y = chooseGain(3);
%% 【07】超过固定输入数
% 文件 chooseGain.m
%! y = chooseGain(0,2,4);
%% 【08】从右边少传
% 文件 scaleCode.m
y = scaleCode(4);
disp(y)
y = scaleCode(4,3);
disp(y)
%% 【09】指定偏置，保留默认增益
% 文件 scaleCode.m
a = scaleCode(4,[],5);
b = scaleCode(4,0,5);
disp([a b])
%% 【10】只接第一项
% 文件 readSlots.m
a = readSlots(4);
disp(a)
disp(nargout('readSlots'))
%% 【11】末位不保存
% 文件 readSlots.m
[a,~] = readSlots(4);
disp(a)
%% 【12】只保留中间一项
% 文件 readSlots.m
[~,b] = readSlots(4);
disp(b)
%% 【13】保留首尾两项
% 文件 readSlots.m
[a,~,c] = readSlots(4);
disp([a c])
%% 【14】零请求和第一项
% 文件 readSlots.m
readSlots(4)
readSlots(7);
disp(ans)
%% 【15】零请求时不写首项
% 文件 replyOnly.m
ans = 50;
replyOnly(4)
disp(ans)
disp(replyOnly(4))
%% 【16】遇到负数就返回
% 文件 leaveNow.m
k = leaveNow([4 -2 7]);
disp(k)
disp("已回到调用处")
%% 【17】改用 break
% 文件 leaveLoop.m
k = leaveLoop([4 -2 7]);
disp(k)
disp("已回到调用处")
%% 【18】只要第一项
% 文件 ratioTrial.m
r = ratioTrial(6,0);
disp(r)
%% 【19】再要一项
% 文件 ratioTrial.m
%! [r,ok] = ratioTrial(6,0);
%% 【20】丢弃也占位
% 文件 ratioTrial.m
%! [r,~] = ratioTrial(6,0);
%% 【21】让每条路径都有结果
% 文件 ratioFlag.m
[r,ok] = ratioFlag(6,0);
disp([r ok])
[r,ok] = ratioFlag(0,3);
disp([r ok])
%% 【22】固定输入和尾部输入
% 文件 countGroup.m
disp(countGroup(7))
disp(countGroup(7,[2 4],9))
disp(nargin('countGroup'))
%% 【23】元胞整体和展开
% 文件 countGroup.m
C = {[2 5],4};
disp(countGroup(7,C))
disp(countGroup(7,C{:}))
disp(countGroup(7,[C{:}]))
%% 【24】可变输出从哪一项起
% 文件 stepList.m
a = stepList(5);
[b,~,d] = stepList(5);
disp([a b d])
disp(nargout('stepList'))
%% 【25】已填的输出不够
% 文件 shortList.m
%! [a,b,c] = shortList(5);
%% 【26】略过相等，首次超过
% 文件 firstOver.m
v = [4 5 7 9];
[k,d] = firstOver(v);
disp([k d])
disp(v(k))
%% 【27】切换上限
% 文件 firstOver.m
v = [4 5 7 9];
[a,b] = firstOver(v,3);
[c,d] = firstOver(v,7);
disp([a b;c d])
%% 【28】空上限和空记录
% 文件 firstOver.m
[a,b] = firstOver([5 6],[]);
[c,d] = firstOver([4 5]);
[e,f] = firstOver([]);
disp([a b;c d;e f])
%% 【29】R1　输出列表与局部计数
% 文件 pairInfo.m
x = 9;
[x,~,p] = pairInfo(x-1,3);
[~,q] = pairInfo(6,x);
disp([x p q])
%% 【30】R2　分组和拼接
% 文件 countGroup.m
C = {8,[1 4 7]};
disp(countGroup(5,C{:}))
disp(countGroup(5,[C{:}]))
%% 【31】D1　下限为零
% 文件 floorTrial.m
[y,hit] = floorTrial(1,0);
disp([y hit])
%% 【32】D1　没有传下限
% 文件 floorTrial.m
%! [y,hit] = floorTrial(1);
%% 【33】D1　没有写第二项
% 文件 floorTrial.m
%! [y,hit] = floorTrial(3,2);
%% 【34】D1　按路径复验
% 文件 floorFlag.m
[a,b] = floorFlag(1,0);
[c,d] = floorFlag(1);
[e,f] = floorFlag(3,2);
disp([a b;c d;e f])
%% 【35】P1　相邻两笔的下降量
% 文件 firstDrop.m
x = [9 7 4 0];
[k,d] = firstDrop(x);
[m,h] = firstDrop(x,4);
disp([k d;m h])
%% 【36】P2　总数与各组小计
% 文件 rowTotals.m
C = {[2 5],4,[1 4]};
s = rowTotals(10,C{:});
[t,~,u,v] = rowTotals(10,C{:});
disp([s t u v])
