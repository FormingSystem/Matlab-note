%% 2.7.1　首码与整包。每节都可单独运行，使用基础 MATLAB
disp('【2.7.1　首码与整包。每节都可单独运行，使用基础 MATLAB】')
% SPDX-License-Identifier: Apache-2.0
% v 是一行原码。达到本轮门限 3 才命中，未命中也可能是合法码。
v = [3 1];
firstHit = v(1) >= 3
hits = v >= 3
size(hits)

%% 2.7.1　同一时刻，至少一路达限还是恰好一路达限
disp('【2.7.1　同一时刻，至少一路达限还是恰好一路达限】')
% 每行是一个时刻。T 的单位是摄氏度，I 的单位是安培。
T = [79; 80; 79; 80];
I = [2; 2; 3; 3];
A = T >= 80;
B = I >= 3;
alarm = A | B;
exactlyOne = xor(A,B);
[A B alarm exactlyOne A&B]
size(alarm)

%% 2.7.1　行和列错配时，为什么得到了四个结果
disp('【2.7.1　行和列错配时，为什么得到了四个结果】')
T = [79; 80];
I = [3 2];
pairs = (T >= 80) | (I >= 3)
size(pairs)
xor(T>=80,I>=3)
% 只改电流的方向，使第一个温度配第一个电流。
I = [3; 2];
matched = (T >= 80) | (I >= 3)
size(matched)

%% 2.7.2　温度和电流在同一时刻都达限
disp('【2.7.2　温度和电流在同一时刻都达限】')
T = [79; 80; 79; 80];
I = [2; 2; 3; 3];
A = T >= 80;
B = I >= 3;
both = A & B;
[A B both]

%% 2.7.2　同一个原码要同时通过范围和整数检查
disp('【2.7.2　同一个原码要同时通过范围和整数检查】')
% 保留转换前的有限实数，只有 0 到 255 的整数才是合法原码。
code = [-1; 0; 2.5; 255; 256];
inRange = (code >= 0) & (code <= 255);
whole = code == fix(code);
valid = inRange & whole;
0 <= code <= 255
[inRange whole valid]
% 逐行对照下限和上限，看看有没有一行同时得到两个真。
pair = [-1; 256];
lo = pair >= 0;
hi = pair <= 255;
[lo, hi, lo & hi]

%% 2.7.3　否定合法性、否定数值和排除故障码
disp('【2.7.3　否定合法性、否定数值和排除故障码】')
code = [-1; 0; 2.5; 255; 256];
inRange = (code >= 0) & (code <= 255);
whole = code == fix(code);
valid = inRange & whole;
invalid = ~valid;
[valid, invalid, ~code, code ~= -1]
[code ~= -1, ~(code == -1)]
% 每行都可用两种写法检查“至少一项未通过”。
[~(inRange & whole), (~inRange) | (~whole)]
% 取反后每个位置仍对应原来的那一行。
allGood = [true; true];
allBad = [false; false];
[~allGood, ~allBad]
size(invalid)
class(invalid)

%% 2.7.4　判定整包之前，先说出每一项问的是什么
disp('【2.7.4　判定整包之前，先说出每一项问的是什么】')
v = [3 1];
hits = v >= 3;
legal = (v >= 0) & (v <= 255) & (v == fix(v));
[any(hits) all(hits) all(legal)]
% “至少一项无效”和“没有一项有效”可以得到不同答案。
v = [-1 0];
legal = (v >= 0) & (v <= 255) & (v == fix(v));
[any(~legal), ~any(legal)]

%% 2.7.4　上下限由不同帧通过，能判定存在合格帧吗
disp('【2.7.4　上下限由不同帧通过，能判定存在合格帧吗】')
code = [-1; 256];
lo = code >= 0;
hi = code <= 255;
[any(lo) && any(hi), any(lo & hi)]
% 只改第一个码，重新计算两列。
code = [0; 256];
lo = code >= 0;
hi = code <= 255;
[any(lo) && any(hi), any(lo & hi)]

%% 2.7.4　整数检查与范围检查也要落在同一帧
disp('【2.7.4　整数检查与范围检查也要落在同一帧】')
code = [2.5; 256];
inRange = (code >= 0) & (code <= 255);
whole = code == fix(code);
[inRange, whole, inRange & whole]
[any(inRange) && any(whole), any(inRange & whole)]

%% 2.7.4　空包与一笔有效零值
disp('【2.7.4　空包与一笔有效零值】')
v = [];
[any(v) all(v) isempty(v)]
ok = (v >= 0) & (v <= 255) & (v == fix(v));
size(ok)
taken = false;
if ok, taken = true; end
[any(ok) all(ok) isempty(v) taken]
packetOK = ~isempty(v) && all(ok)
v = 0;
[any(v) all(v) isempty(v)]
ok = (v >= 0) & (v <= 255) & (v == fix(v));
size(ok)
taken = false;
if ok, taken = true; end
[any(ok) all(ok) isempty(v) taken]
packetOK = ~isempty(v) && all(ok)

%% 2.7.4　有一帧命中就亮灯，应该把哪个条件交给 if
disp('【2.7.4　有一帧命中就亮灯，应该把哪个条件交给 if】')
v = [3 1];
hits = v >= 3;
lamp = false;
if hits
    lamp = true;
end
alarmLamp = false;
if any(hits)
    alarmLamp = true;
end
[lamp alarmLamp]

%% 2.7.5　只看本节用到的次序，从高到低为 ~、关系、&、|、&&、||
disp('【2.7.5　只看本节用到的次序，从高到低为 ~、关系、&、|、&&、||】')
% 左列用默认次序，右列刻意改动分组。
temp = 79;
[~temp >= 80, ~(temp >= 80)]
[false & 2 < 3, (false & 2) < 3]
[true | false & false, (true | false) & false]
[true | false && false, true | (false && false)]
[true || false && false, (true || false) && false]

%% 2.7.5　空包上比较 if 的单符号条件和显式短路写法
disp('【2.7.5　空包上比较 if 的单符号条件和显式短路写法】')
% 这里只观察 if 条件。普通赋值要保护首项时，明确用 && 和 ||。
v = [];
hit = false;
if ~isempty(v) & (v(1) >= 3)
    hit = true;
end
retry = false;
if isempty(v) | (v(1) < 3)
    retry = true;
end
[hit retry]
hit = ~isempty(v) && (v(1) >= 3);
retry = isempty(v) || (v(1) < 3);
[hit retry]
