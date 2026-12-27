%% 【01】例 3.9　条件为真
n = 1;
y = 0; z = 9;
if n > 0
    y = n + 1;
    z = 2*y;
end
q = z + 1;
result = [y z q]

%% 【02】条件为假
n = 0;
y = 0; z = 9;
positive = n > 0
if positive
    y = n + 1;
    z = 2*y;
end
q = z + 1;
result = [y z q]

%% 【03】把最后一次计算移入块内
n = 0;
y = 0; z = 9;
q = 5;
if n > 0
    y = n + 1;
    z = 2*y;
    q = z + 1;
end
result = [y z q]

%% 【04】例 3.9 变式　两路都赋值
n = 0;
if n > 0
    saveFlag = 1;
else
    saveFlag = 0;
end
saveFlag

%% 【05】两次运行只在真路径写入
n = 1;
if n > 0
    saveFlag = 1;
end
first = saveFlag
n = 0;
if n > 0
    saveFlag = 1;
end
second = saveFlag

%% 【06】根据整批检查结果选择
ok = [1 0 1] > 0;
every = ~isempty(ok) && all(ok)
if every
    action = "保存";
else
    action = "报告失败";
end
action

%% 【07】例 3.10　剩下的一定是零吗
n = NaN;
if n < 0
    kind = "负数";
elseif n > 0
    kind = "正数";
else
    kind = "零";
end
kind

%% 【08】把零单独列出
n = NaN;
if n < 0
    kind = "负数";
elseif n > 0
    kind = "正数";
elseif n == 0
    kind = "零";
else
    kind = "缺测";
end
kind

%% 【09】没有分支命中
n = 0;
k = 9;
if n < 0
    k = -1;
elseif n > 0
    k = 1;
end
k

%% 【10】后面的条件会求值吗
v = [];
if isempty(v)
    code = 0;
elseif v(1) > 0
    code = 1;
else
    code = 2;
end
code

%% 【11】例 3.11　一次只选一路
v = [1 0];
if v
    route = 1;
else
    route = 0;
end
route

%% 【12】空输入的三种判断
v = [];
a = 0; b = 0; c = 0;
if v
    a = 1;
end
if all(v)
    b = 1;
end
if ~isempty(v) && all(v)
    c = 1;
end
paths = [a b c]

%% 【13】看一列还是看全表
M = [1 0;0 0];
cols = any(M)
whole = any(M(:))
a = 0; b = 0;
if cols
    a = 1;
end
if whole
    b = 1;
end
paths = [a b]

%% 【14】在条件中保护首项
v = [];
a = 0; b = 0;
if ~isempty(v) & v(1) > 0
    a = 1;
end
if isempty(v) | v(1) <= 0
    b = 1;
end
paths = [a b]

%% 【15】明确要求标量短路
v = [];
ready = ~isempty(v) && v(1) > 0
skip = isempty(v) || v(1) <= 0
if ready
    code = 1;
else
    code = 0;
end
code
