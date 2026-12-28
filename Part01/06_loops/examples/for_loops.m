%% 【01】一轮加一个数
s = 0;
for v = [2 4 6]
    s = s + v;
    disp([v s])
end
total = s
%% 【02】同一段循环写在一行
s = 0;
for v = [2 4 6], s = s + v; end
total = s
%% 【03】循环内外的两次赋值
s = 0;
for v = [2 4 6]
    s = s + v;
    doubled = 2*s;
    disp([s doubled])
end
result = doubled + 1
%% 【04】起点、步长与界限
up = 1:4
skip = 1:2:6
down = 6:-2:1
s = 0;
for k = down
    s = s + k;
    disp([k s])
end
%% 【05】一次也不执行吗
n = 0;
for k = 5:2
    n = n + 1;
end
first = n
for k = 5:-2:5
    n = n + 1;
end
second = n
zeroStep = 1:0:3
%% 【06】点数与采样间隔
t = 0:0.3:1;
a = linspace(0,1,4);
disp(t)
disp(a)
n = 0;
for v = t
    n = n + 1;
end
count = n
lastTime = v
%% 【07】按指定的次序取值
n = 0;
for v = [4 0 -2 4]
    n = n + 1;
    disp([n v])
end
%% 【08】例 6.1　横排的三个数
A = [2 4 6];
n = 0;
for v = A
    n = n + 1;
    disp(v)
end
rounds = n
shape = size(v)
%% 【09】例 6.1　竖排的三个数
A = [2;4;6];
n = 0;
for v = A
    n = n + 1;
    disp(v)
end
rounds = n
shape = size(v)
%% 【10】两行三列取几轮
A = [2 4 6;3 5 7];
n = 0;
for v = A
    n = n + 1;
    disp([n v.' sum(v)])
end
last = v
%% 【11】零列与零行
a = 0; b = 0;
for v = zeros(3,0)
    a = a + 1;
end
for v = zeros(0,3)
    b = b + 1;
    disp([b size(v)])
end
rounds = [a b]
%% 【12】换成两页或两格
A = reshape(1:12,2,3,2);
n = 0;
for v = A
    n = n + 1;
    disp([n v.'])
end
C = {[2 4],6};
for box = C
    disp(class(box))
    disp(box{1})
end
%% 【13】逐个读取，逆序写回
x = [2;4;6];
y = zeros(size(x));
for k = numel(x):-1:1
    y(k) = 2*x(k);
    disp([k x(k) y(k)])
end
disp(y)
ok = isequal(y,2*x)
%% 【14】从每帧到每路
A = [2 4 6;3 5 7];
byFrame = zeros(size(A,1),1);
byChannel = zeros(1,size(A,2));
for k = 1:size(A,1)
    byFrame(k) = sum(A(k,:));
end
for k = 1:size(A,2)
    byChannel(k) = sum(A(:,k));
end
disp(byFrame)
disp(byChannel)
%% 【15】还能运行的漏写
A = [2 4 6;3 5 7];
Y = zeros(size(A));
W = false(size(A));
for k = 1:length(A)
    Y(k) = 2*A(k);
    W(k) = true;
end
disp(Y)
disp(W)
for k = 1:numel(A)
    Y(k) = 2*A(k);
end
disp(Y)
%% 【16】入口之后改写右端
a = [2 4 6];
for v = a
    a(3) = 9;
    disp([v a(3)])
end
disp(a)
last = v
%% 【17】改写循环变量
stop = 5;
for k = 1:2:stop
    before = k;
    k = k + 10;
    stop = 1;
    disp([before k stop])
end
after = k
%% 【18】零轮前后谁被赋值
k = 99;
sample = 88;
n = 0;
for k = 1:0
    n = n + 1;
    sample = k;
end
rounds = n
shape = size(k)
kept = sample
%% 【19】R1　循环体中的两次读取
s = 0;
for v = [3 1 3]
    s = s + v;
    v = 2*v;
    disp([v s])
end
after = [v s]
%% 【20】R2　两个读数算几笔
A = [1 0;2 3];
n = 0;
for v = A
    if v > 0
        n = n + 1;
    end
end
whole = n
each = sum(A(:)>0)
%% 【21】P1　按帧计算电压差
A = [6 4;5 5;3 7];
d = zeros(size(A,1),1);
for k = 1:size(A,1)
    d(k) = A(k,1) - A(k,2);
end
disp(d)
ok = isequal(d,A(:,1)-A(:,2))
%% 【22】P2　从末笔读到首笔
x = [4 0 -2 4];
y = zeros(size(x));
s = 0;
for k = numel(x):-1:1
    v = x(k);
    s = s + v;
    y(k) = s;
    disp([k v s])
end
disp(y)
