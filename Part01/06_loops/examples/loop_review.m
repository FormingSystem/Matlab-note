%% 【01】R1　空列和零列
A = zeros(0,3);
outer = 0; inner = 0;
for v = A
    outer = outer + 1;
    for k = 1:numel(v)
        inner = inner + 1;
    end
end
disp([outer inner])

%% 【02】R2　下标与入口检查
x = [4 2 3];
k = 1; s = 0;
while k <= numel(x) && x(k) >= 2
    s = s + x(k);
    k = k + 1;
end
disp([k s])

%% 【03】R3　从入口序列取值
x = [2 6 3];
readings = zeros(size(x));
k = 0;
for v = x
    k = k + 1;
    readings(k) = v;
    if k == 1
        x(2) = 9;
    end
end
disp([readings; x])

%% 【04】R3　从当前数组取值
x = [2 6 3];
readings = zeros(size(x));
k = 0;
while k < numel(x)
    k = k + 1;
    readings(k) = x(k);
    if k == 1
        x(2) = 9;
    end
end
disp([readings; x])

%% 【05】R4　内层结束以后
A = [0 3 5; 2 -1 4];
for r = 1:size(A,1)
    s = 0;
    for c = 1:size(A,2)
        v = A(r,c);
        if v == 0, continue, end
        if v < 0, break, end
        s = s + v;
    end
    disp([r c s])
end

%% 【06】R5　两次比较
x = [2 3 1];
s = 0; a = 0; b = 0;
for k = 1:numel(x)
    if s >= 5 && a == 0
        a = k;
    end
    s = s + x(k);
    if s >= 5 && b == 0
        b = k;
    end
    disp([k s a b])
end

%% 【07】D1　缺了哪些格
A = [0 8; 3 0];
B = zeros(size(A)); w = B;
for r = 1:size(A,1)
    for c = 1:r-1
        B(r,c) = A(r,c);
        w(r,c) = 1;
    end
end
disp(B)
disp(w)

%% 【08】D1　保留对角线
A = [0 8; 3 0];
B = zeros(size(A)); w = B;
for r = 1:size(A,1)
    for c = 1:r
        B(r,c) = A(r,c);
        w(r,c) = 1;
    end
end
disp(B)
disp(w)

%% 【09】D2　用完四轮
x = [2 -1 3 4];
k = 1; n = 0; s = 0;
while k <= numel(x) && n < 4
    n = n + 1;
    v = x(k);
    disp([n k v])
    if v == -1, continue, end
    s = s + v;
    k = k + 1;
end
disp([k s k>numel(x)])

%% 【10】D2　先取数再推进
x = [2 -1 3 4];
k = 1; n = 0; s = 0;
while k <= numel(x) && n < 4
    n = n + 1;
    v = x(k);
    disp([n k v])
    k = k + 1;
    if v == -1, continue, end
    s = s + v;
end
disp([k s k>numel(x)])

%% 【11】D3　沿用上一路的判断
A = [3 2; 4 5];
m = size(A,2);
out = zeros(size(A,1),1);
ok = m > 0;
for r = 1:size(A,1)
    for c = 1:m
        if A(r,c) < 3, ok = false; end
    end
    out(r) = ok;
end
disp(out)

%% 【12】D3　每路重新判断
A = [3 2; 4 5];
m = size(A,2);
out = zeros(size(A,1),1);
for r = 1:size(A,1)
    ok = m > 0;
    for c = 1:m
        if A(r,c) < 3, ok = false; end
    end
    out(r) = ok;
end
disp(out)

%% 【13】P1　保存每一步的和
N = 4;
term = 1; s = 0;
h = zeros(1,N);
for k = 1:N
    s = s + term;
    h(k) = s;
    term = term / 2;
end
disp(h)
disp(s)

%% 【14】P2　第一次达到目标
N = 4; goal = 1.75;
term = 1; s = 0; n = 0;
h = zeros(1,N);
while n < N && s < goal
    n = n + 1;
    s = s + term;
    h(n) = s;
    term = term / 2;
end
h = h(1:n);
disp(h)
disp([n s s>=goal])

%% 【15】P3　全表最早的报警
A = [3 2 4 3 4;4 3 3 -1 5;3 3 -1 -1 4];
hit = [0 0]; w = zeros(size(A));
for k = 1:size(A,2)
    for r = 1:size(A,1)
        v = A(r,k); w(r,k) = 1;
        if k>1 && v>=3 && A(r,k-1)>=3
            hit = [k r]; break
        end
    end
    if hit(1)>0, break, end
end
disp(hit)
disp(w)

%% 【16】P4　逐路统计并查覆盖
A = [3 2 4 3 4;4 3 3 -1 5;3 3 -1 -1 4];
w = zeros(size(A));
f = zeros(size(A,1),1); n = f;
for r = 1:size(A,1)
    len = 0;
    for k = 1:size(A,2)
        v = A(r,k); w(r,k) = 1;
        n(r) = n(r) + (v ~= -1);
        len = (len + 1) * (v >= 3);
        if f(r)==0 && len==2,f(r)=k;end
    end
end
disp([f n]); disp(w)

%% 【17】P4　从各路首报查全表
f = [4; 2; 2];
hit = [0 0];
for r = 1:numel(f)
    k = f(r);
    if k == 0, continue, end
    if hit(1) == 0 || k < hit(1)
        hit = [k r];
    end
end
disp(hit)

%% 【18】P4　第二批从哪一帧接着算
A = [3 2 4 3 4;4 3 3 -1 5;3 3 -1 -1 4];
len = zeros(size(A,1),1);
cut = [0 1 size(A,2)];
for batch = 1:2
    for k = cut(batch)+1:cut(batch+1)
        for r = 1:size(A,1)
            v = A(r,k);
            len(r) = (len(r)+1)*(v>=3);
        end
        disp([k len.'])
    end
end
