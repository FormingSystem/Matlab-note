%% 【01】用 for 加奇数
s = 0;
n = 0;
for k = 1:2:5
    s = s + k;
    n = n + 1;
    disp([n k s])
end
after = [k s]
%% 【02】用 while 加奇数
s = 0;
n = 0;
k = 1;
while k <= 5
    s = s + k;
    n = n + 1;
    disp([n k s])
    k = k + 2;
end
after = [k s]
%% 【03】保留末次加数
s = 0;
last = [];
k = 1;
while k <= 5
    last = k;
    s = s + k;
    k = k + 2;
end
disp([last k s])
nextSum = s + last
%% 【04】先推进再加
s = 0;
k = 1;
while k <= 5
    k = k + 2;
    s = s + k;
    disp([k s])
end
total = s
%% 【05】递减取到下界
a = 7;
h = -3;
b = 1;
k = a;
n = 0;
last = [];
while k >= b
    n = n + 1;
    last = k;
    k = k + h;
end
disp(a:h:b)
disp([n last k])
%% 【06】跨过下界
a = 7;
h = -3;
b = 2;
k = a;
n = 0;
last = [];
while k >= b
    n = n + 1;
    last = k;
    k = k + h;
end
disp(a:h:b)
disp([n last k])
%% 【07】零轮与旧值
u = 99;
n = 0;
for u = 2:2:1
    n = n + 1;
end
k = 2;
last = [];
while k <= 1
    last = k;
    k = k + 2;
end
disp([n k])
disp([size(u) size(last)])
%% 【08】只有一轮
k = 2;
n = 0;
last = [];
while k <= 2
    n = n + 1;
    last = k;
    k = k + 2;
end
hasData = n > 0
disp([n last k])
%% 【09】按列保留次序
A = [6 2 6; 1 8 1];
seq = A;
j = 1;
v = [];
while j <= size(seq,2)
    v = seq(:,j);
    disp([j v.'])
    A(:) = 0;
    j = j + 1;
end
disp(A)
disp(j)
%% 【10】空列与没有列
n = 0;
for v = zeros(0,1)
    n = n + 1;
end
disp([n size(v)])
seq = zeros(2,0);
j = 1;
v = [];
while j <= size(seq,2)
    v = seq(:,j);
    j = j + 1;
end
disp([j-1 size(v)])
%% 【11】重复加小数
seq = 0:0.1:0.3;
x = 0;
n = 0;
while x <= 0.3
    n = n + 1;
    x = x + 0.1;
end
disp([numel(seq) n])
fprintf('%.17g\n',seq(end),x)
%% 【12】按位置读取小数
seq = 0:0.1:0.3;
j = 1;
x = [];
while j <= numel(seq)
    x = seq(j);
    fprintf('%d  %.17g\n',j,x)
    j = j + 1;
end
disp([j-1 j])
%% 【13】按位置算累计和
x = [4 -1 3];
y = zeros(size(x));
s = 0;
j = 1;
while j <= numel(x)
    s = s + x(j);
    y(j) = s;
    j = j + 1;
end
disp(y)
disp([s j])
%% 【14】把位置交给 for
x = [4 -1 3];
y = zeros(size(x));
s = 0;
j = 1;
for i = 1:numel(x)
    s = s + x(i);
    y(i) = s;
    j = i + 1;
end
disp(y)
disp([s j])
%% 【15】每轮重读上界
x = [5 0 0];
b = 3;
j = 1;
s = 0;
while j <= b
    s = s + x(j);
    b = 1;
    j = j + 1;
end
disp([s j-1 j])
%% 【16】入口确定上界
x = [5 0 0];
b = 3;
j = 1;
s = 0;
for i = 1:b
    s = s + x(i);
    b = 1;
    j = i + 1;
end
disp([s j-1 j])
%% 【17】够用就停止
cap = 1;
need = 10;
limit = 24;
n = 0;
while cap < need && 2*cap <= limit
    cap = 2*cap;
    n = n + 1;
    disp([n cap])
end
ok = cap >= need
%% 【18】容量上限挡住下一轮
cap = 1;
need = 10;
limit = 12;
n = 0;
while cap < need && 2*cap <= limit
    cap = 2*cap;
    n = n + 1;
end
disp([n cap 2*cap])
ok = cap >= need
%% 【19】每轮又到两笔
cap = 2;
need = 6;
n = 0;
while cap < need && n < 4
    cap = 2*cap;
    need = need + 2;
    n = n + 1;
    disp([n cap need])
end
ok = cap >= need
%% 【20】固定做满四轮
cap = 2;
need = 6;
n = 0;
for k = 1:4
    cap = 2*cap;
    need = need + 2;
    n = n + 1;
    disp([n cap need])
end
ok = cap >= need
%% 【21】R1 逆序读数
s = 0;
for u = 9:-4:2
    s = s + u;
end
k = 9;
t = 0;
while k >= 2
    t = t + k;
    k = k - 4;
end
disp([s t u k])
%% 【22】R2 实际读了几笔
x = [7 0];
b = 2;
s = 0;
for i = 1:b
    s = s + x(i);
    b = 1;
end
disp([s i b])
%% 【23】P1 倒序写列和
A = [3 1 4; 2 6 8];
seq = A;
y = zeros(1,size(seq,2));
j = 1;
while j <= size(seq,2)
    v = seq(:,j);
    y(end-j+1) = v(1) + v(2);
    A(:) = 0;
    j = j + 1;
end
disp(y)
disp(sum(seq(:,end:-1:1),1))
disp([size(y) j])
%% 【24】P2 限次追赶
cap = 3;
need = 7;
n = 0;
while cap < need && n < 2
    cap = 2*cap;
    need = need + 3;
    n = n + 1;
    disp([n cap need])
end
ok = cap >= need
used = n == 2
