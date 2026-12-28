%% 【01】例 3.12　分别留下两项记录
score = 85;
passed = 0; top = 0;
if score >= 60
    passed = 1;
end
if score >= 80
    top = 1;
end
flags = [passed top]

%% 【02】两次写入同一个等级
score = 85;
level = 0; hits = 0;
if score >= 60
    level = 1;
    hits = hits + 1;
end
mid = level;
if score >= 80
    level = 2;
    hits = hits + 1;
end
trace = [mid level hits]

%% 【03】交换两个完整的判断
score = 85;
level = 0; hits = 0;
if score >= 80
    level = 2;
    hits = hits + 1;
end
mid = level;
if score >= 60
    level = 1;
    hits = hits + 1;
end
trace = [mid level hits]

%% 【04】后一个条件读取更新后的值
x = 58;
before = x;
flag = 0;
if x < 60
    x = x + 2;
end
if x >= 60
    flag = 1;
end
result = [before x flag]

%% 【05】宽条件排在前面
score = 85;
if score >= 60
    level = 1;
elseif score >= 80
    level = 2;
else
    level = 0;
end
level

%% 【06】先检查较高的门槛
score = 85;
if score >= 80
    level = 2;
elseif score >= 60
    level = 1;
else
    level = 0;
end
level

%% 【07】漏掉恰好达到门槛的分数
score = 80;
if score > 80
    level = 2;
elseif score >= 60
    level = 1;
else
    level = 0;
end
level

%% 【08】进入外层后再决定等级
score = 85;
if score >= 60
    if score >= 80
        level = 2;
    else
        level = 1;
    end
else
    level = 0;
end
level

%% 【09】先写入通过再更新等级
score = 85;
if score >= 60
    level = 1;
    if score >= 80
        level = 2;
    end
else
    level = 0;
end
level

%% 【10】内层的 else
v = [0 4];
code = 9;
if ~isempty(v)
    if v(1) > 0
        code = 1;
    else
        code = 2;
    end
end
code

%% 【11】把第一个 end 移到 else 前
v = [0 4];
code = 9;
if ~isempty(v)
    if v(1) > 0
        code = 1;
    end
else
    code = 2;
end
code

%% 【12】两层分别处理自己的假路径
v = [];
if ~isempty(v)
    if v(1) > 0
        code = 1;
    else
        code = 2;
    end
else
    code = 0;
end
code
