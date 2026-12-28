%% 【01】先走完内层
for a = 1:2
    for b = 1:3
        disp([a b])
    end
end
disp('done')
%% 【02】三处语句各做几次
n = 0;
for a = 1:2
    disp('start')
    for b = 1:3
        n = n + 1;
        disp([a b n])
    end
    disp('finish')
end
disp(n)
%% 【03】两个循环并排
n = 0;
for a = 1:2
    n = n + 1;
    disp(a)
end
for b = 1:3
    n = n + 1;
    disp(b)
end
disp(n)
%% 【04】两层误用同名变量
for k = 1:3
    entry = k;
    for k = 7:8
        disp([entry k])
    end
    disp(k)
end
%% 【05】每帧读两路
A = [4 7 3; 8 2 6];
for c = 1:size(A,2)
    for r = 1:size(A,1)
        disp([r c A(r,c)])
    end
end
%% 【06】每路读三帧
A = [4 7 3; 8 2 6];
for r = 1:size(A,1)
    for c = 1:size(A,2)
        disp([r c A(r,c)])
    end
end
%% 【07】逐帧求和
A = [4 7 3; 8 2 6];
[m,n] = size(A);
y = zeros(1,n);
for c = 1:n
    s = 0;
    for r = 1:m
        s = s + A(r,c);
    end
    y(c) = s;
end
disp(y)
disp(sum(A,1))
%% 【08】把清零移到外面
A = [4 7 3; 8 2 6];
[m,n] = size(A);
y = zeros(1,n);
s = 0;
for c = 1:n
    for r = 1:m
        s = s + A(r,c);
    end
    y(c) = s;
end
disp(y)
disp(sum(A,1))
%% 【09】每组少取一项
n = 0;
last = [];
for a = 1:3
    for b = 1:(3-a)
        n = n + 1;
        last = [a b];
        disp(last)
    end
    disp([a n numel(b)])
end
disp(last)
%% 【10】在内层改变上界
m = 3;
for a = 1:2
    for b = 1:m
        disp([a b m])
        m = 1;
    end
end
%% 【11】三帧都没有通道
A = zeros(0,3);
r = 90;
c = 80;
out = 0;
hits = 0;
for c = 1:size(A,2)
    out = out + 1;
    for r = 1:size(A,1)
        hits = hits + 1;
    end
end
disp([out hits c])
disp(size(r))
%% 【12】有两路但没有帧
A = zeros(2,0);
r = 90;
c = 80;
out = 0;
hits = 0;
for c = 1:size(A,2)
    out = out + 1;
    for r = 1:size(A,1)
        hits = hits + 1;
    end
end
disp([out hits r])
disp(size(c))
%% 【13】逐帧检查开头的正数
A = [4 0 3; 8 2 0];
[m,n] = size(A);
count = zeros(1,n);
for c = 1:n
    r = 1;
    while r <= m && A(r,c) > 0
        r = r + 1;
    end
    count(c) = r - 1;
    disp([c r count(c)])
end
%% 【14】忘记重设行号
A = [4 0 3; 8 2 0];
[m,n] = size(A);
count = zeros(1,n);
r = 1;
for c = 1:n
    while r <= m && A(r,c) > 0
        r = r + 1;
    end
    count(c) = r - 1;
    disp([c r count(c)])
end
%% 【15】外层改用 while
A = [4 0 3; 8 2 0];
[m,n] = size(A);
count = zeros(1,n);
c = 1;
while c <= n
    r = 1;
    while r <= m && A(r,c) > 0
        r = r + 1;
    end
    count(c) = r - 1;
    c = c + 1;
end
disp(count)
%% 【16】每帧访问全部通道
A = [4 0 3; 8 2 0];
[m,n] = size(A);
count = zeros(1,n);
c = 1;
while c <= n
    for r = 1:m
        if A(r,c) > 0
            count(c) = count(c) + 1;
        end
    end
    c = c + 1;
end
disp(count)
%% 【17】按原坐标写回
A = [4 7 3; 8 2 6];
[m,n] = size(A);
B = zeros(m,n);
for r = 1:m
    for c = 1:n
        B(r,c) = 2*A(r,c);
    end
end
disp(B)
ok = isequal(B,2*A)
%% 【18】按读取次序打包
A = [4 7 3; 8 2 6];
[m,n] = size(A);
v = zeros(1,numel(A));
t = 0;
for r = 1:m
    for c = 1:n
        t = t + 1;
        v(t) = A(r,c);
    end
end
disp(v)
disp(A(:).')
%% 【19】按帧先后累计
A = [4 7 3; 8 2 6];
[m,n] = size(A);
B = zeros(m,n);
s = 0;
for c = 1:n
    for r = 1:m
        s = s + A(r,c);
        B(r,c) = s;
    end
end
disp(B)
disp(s)
%% 【20】按通道先后累计
A = [4 7 3; 8 2 6];
[m,n] = size(A);
B = zeros(m,n);
s = 0;
for r = 1:m
    for c = 1:n
        s = s + A(r,c);
        B(r,c) = s;
    end
end
disp(B)
disp(s)
%% 【21】R1 从对角线开始
n = 0;
for a = 1:3
    for b = a:2
        n = n + 1;
        disp([a b])
    end
end
disp([n numel(b)])
%% 【22】R2 第二行从哪里开始
A = [6 1; 3 9];
s = zeros(2,1);
c = 1;
for r = 1:2
    while c <= 2
        s(r) = s(r) + A(r,c);
        c = c + 1;
    end
end
disp(s)
disp(sum(A,2))
%% 【23】P1 每路超限的帧数
A = [6 5 3; 7 2 9];
[m,n] = size(A);
y = zeros(m,1);
for r = 1:m
    for c = 1:n
        if A(r,c) > 5
            y(r) = y(r) + 1;
        end
    end
end
disp(y)
disp(sum(A > 5,2))
%% 【24】P2 较早帧与较晚帧配对
x = [2 5 4 9];
n = numel(x);
d = zeros(n,n);
t = 0;
for a = 1:n
    for b = a+1:n
        d(a,b) = x(b) - x(a);
        t = t + 1;
    end
end
disp(d)
disp(t)
