%% 【01】顺序走到本轮末尾
x = [2 0 5];
n = 0;
s = 0;
for k = 1:numel(x)
    v = x(k);
    disp([k v])
    n = n + 1;
    s = s + v;
end
disp([k n s])

%% 【02】遇到零就退出
x = [2 0 5];
n = 0;
s = 0;
for k = 1:numel(x)
    v = x(k);
    disp([k v])
    if v == 0
        break
    end
    n = n + 1;
    s = s + v;
end
disp([k n s])

%% 【03】遇到零就跳过余下语句
x = [2 0 5];
n = 0;
s = 0;
for k = 1:numel(x)
    v = x(k);
    disp([k v])
    if v == 0
        continue
    end
    n = n + 1;
    s = s + v;
end
disp([k n s])

%% 【04】只让加法有条件地执行
x = [2 0 5];
n = 0;
s = 0;
for k = 1:numel(x)
    v = x(k);
    disp([k v])
    if v ~= 0
        s = s + v;
    end
    n = n + 1;
end
disp([k n s])

%% 【05】记录第一个超过界限的位置
x = [5 8 9];
pos = 0;
for k = 1:numel(x)
    if x(k) > 5
        pos = k;
        break
    end
end
disp([k pos])

%% 【06】条件还成立就离开
k = 1;
s = 0;
while k <= 4
    if k == 3
        break
    end
    s = s + k;
    k = k + 1;
end
disp([k s k <= 4])

%% 【07】在分支里退出循环
s = 0;
for v = [4 0 7]
    switch v
        case 0
            break
        otherwise
            s = s + v;
    end
    disp(v)
end
disp([v s])

%% 【08】先算一步再检查
v = 20;
n = 0;
while true
    v = v / 2;
    n = n + 1;
    disp([n v])
    if v <= 3 || n >= 4
        break
    end
end
disp(v <= 3)

%% 【09】按列略过不合格的一帧
A = [3 -1 5; 2 9 1];
s = 0;
for v = A
    disp(v.')
    if v(1) < 0
        continue
    end
    s = s + sum(v);
end
disp(s)

%% 【10】最后一轮也可能跳过
x = [3 7 -1];
used = 0;
for k = 1:numel(x)
    disp(k)
    if x(k) < 0
        continue
    end
    used = k;
end
disp([k used])

%% 【11】把余下的工作包进条件
x = [3 7 -1];
used = 0;
for k = 1:numel(x)
    disp(k)
    if x(k) >= 0
        used = k;
    end
end
disp([k used])

%% 【12】遇负数略过，遇零停止
x = [4 -1 6 0 9];
s = 0;
for v = x
    if v == 0
        break
    end
    if v < 0
        continue
    end
    s = s + v;
    disp([v s])
end
disp([v s])

%% 【13】跳过了末尾的更新
x = [4 0 6];
k = 1; n = 0; s = 0;
while k <= numel(x) && n < 4
    n = n + 1;
    v = x(k);
    disp([n k v])
    if v == 0
        continue
    end
    s = s + v;
    k = k + 1;
end
disp([k s k > numel(x)])

%% 【14】取好当前值再推进
x = [4 0 6];
k = 1; n = 0; s = 0;
while k <= numel(x) && n < 4
    n = n + 1;
    v = x(k);
    disp([n k v])
    k = k + 1;
    if v == 0
        continue
    end
    s = s + v;
end
disp([k s k > numel(x)])

%% 【15】在两条路径会合后推进
x = [4 0 6];
k = 1; n = 0; s = 0;
while k <= numel(x) && n < 4
    n = n + 1;
    v = x(k);
    disp([n k v])
    if v ~= 0
        s = s + v;
    end
    k = k + 1;
end
disp([k s k > numel(x)])

%% 【16】正好用完四轮
x = [4 0 6 0];
k = 1; n = 0; s = 0;
while k <= numel(x) && n < 4
    n = n + 1;
    v = x(k);
    disp([n k v])
    k = k + 1;
    if v == 0
        continue
    end
    s = s + v;
end
disp([k s k > numel(x)])

%% 【17】逐路找到第一帧
A = [2 6 8; 9 4 7];
[m,n] = size(A);
pos = zeros(m,1);
for r = 1:m
    for c = 1:n
        if A(r,c) > 5
            pos(r) = c;
            break
        end
    end
    disp([r pos(r)])
end
disp(pos)

%% 【18】只略过内层的余下语句
A = [2 6 8; 9 4 7];
[m,n] = size(A);
pos = zeros(m,1);
for r = 1:m
    for c = 1:n
        if A(r,c) > 5
            pos(r) = c;
            continue
        end
        disp([r c])
    end
end
disp(pos)

%% 【19】只退出内层会改写答案
A = [2 6 8; 9 4 7];
[m,n] = size(A);
hit = [0 0];
for r = 1:m
    for c = 1:n
        if A(r,c) > 5
            hit = [r c];
            break
        end
    end
    disp([r hit])
end
disp(hit)

%% 【20】让外层也停止
A = [2 6 8; 9 4 7];
[m,n] = size(A);
hit = [0 0];
for r = 1:m
    for c = 1:n
        if A(r,c) > 5
            hit = [r c];
            break
        end
    end
    if hit(1) > 0, break, end
end
disp(hit)

%% 【21】R1 哪些位置留下了记录
x = [0 5 0 8 4];
s = 0;
for k = 1:numel(x)
    if x(k) == 0
        continue
    end
    s = s + x(k);
    if s >= 10
        break
    end
    disp([k s])
end
disp([k s])

%% 【22】R2 从右向左找第一处
x = [1 4 2];
pos = 0;
for k = numel(x):-1:1
    if x(k) < 3
        pos = k;
        break
    end
end
disp(pos)

%% 【23】P1 收到结束码前的有效项
x = [0 -1 4 -9 7];
n = 0; s = 0;
for v = x
    if v == -9
        break
    end
    if v < 0
        continue
    end
    n = n + 1;
    s = s + v;
end
disp([n s])

%% 【24】P2 每列第一笔合格读数
A = [-1 0 -2; 3 7 -4; 8 5 -6];
[m,n] = size(A);
pos = zeros(1,n);
for c = 1:n
    for r = 1:m
        if A(r,c) >= 0
            pos(c) = r;
            break
        end
    end
end
disp(pos)

%% 【25】补充实验　逻辑列取反
p = [true; false];
a = 0; b = 0;
for k = 1:1
    if p
        continue
    end
    a = 1;
end
if ~p
    b = 1;
end
disp([a b])
