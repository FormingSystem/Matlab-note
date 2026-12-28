%% 【01】从帧号选出读数
F = [21;24;28;33];
A = [1 7;2 8;3 9;4 6];
M = F == 24
kind = class(M)
v = A(:,2);
value = v(M)

%% 【02】同样是 1，位置还是开关
A = [4 0 9]; p = [1 1];
byNumber = A(p)
byFlag = A(logical(p))
flags = logical([0 -3 2])
% 试错：A([1 0 1])
% 试错：logical(NaN)

%% 【03】逐格筛选与列序
A = [0 8;7 2;3 9;6 1];
M = A >= 6;
values = A(M)
v = [7 2 8];
along = v([true;false;true])
emptySize = size(A(A > 9))

%% 【04】短标记和越界的真值
A = [4 0 9];
S = [true false];
L = [false true true false];
short = A(S)
longer = A(L)
dims = [size(A);size(L)]
% 试错：A([false false false true])

%% 【05】一格、一行和一列
F = [21;24;28;33];
A = [1 7;2 8;3 9;4 6];
R = F == 24;
C = [false true];
one = A(R)
row = A(R,:)
col = A(:,C)
both = A(R,C)

%% 【06】每帧是否有一路达到门槛
A = [0 8;7 2;3 9;6 1];
M = A >= 8;
R = any(M,2);
C = any(M,1);
rows = A(R,:)
cols = A(:,C)
block = A(R,C)
none = size(A(all(M,2),:))

%% 【07】方向对了，维度选对了吗
A = [0 8;7 2;3 9;6 1];
C = [false true];
wrong = A(C,:)
right = A(:,C)
R = (A(:,1)>0) & (A(:,2)>=8);
chosen = A(R,:)
% 试错：A(:,1)>0 && A(:,2)>=8

%% 【08】查非零还是查合格项
A = [0 -1 NaN 5];
nz = find(A)
ok = isfinite(A) & (A >= 0);
k = find(ok)
values = A(k)
emptySize = size(find(A > 5))

%% 【09】把行号和列号成对读回
A = [0 8;7 2;3 9;6 1];
M = A >= 6;
k = find(M);
[r,c,flag] = find(M);
v = A(sub2ind(size(A),r,c));
pairs = [k r c v]
kind = class(flag)
dims = size(A(r,c))

%% 【10】列序的首项与最早一帧
A = [0 8;7 2;3 9;6 1];
M = A >= 6;
head = find(M,1)
tail = find(M,2,'last')
firstRow = find(any(M,2),1)
p = find(A > 9,1);
hit = [];
if ~isempty(p)
    hit = A(p);
end
missing = isempty(hit)
% 试错：p(1)

%% 【11】筛选后查回帧号和时刻
A = [0 8;7 2;3 9;6 1];
F = [21;24;28;33]; t = [0;1;3;4];
R = F ~= 24;
origin = find(R)
B = A(R,:);
[i,c] = find(B >= 6);
r = origin(i);
v = A(sub2ind(size(A),r,c));
report = [i r F(r) t(r) c v]

%% 【12】改了副本，原表会变吗
A = [0 8;7 2;3 9;6 1];
M = A >= 8;
part = A(M);
part(:) = 5;
still = A(M)
B = A;
B(M) = part
A(M) = 0;
after = A(M)

%% 【13】四格写入的两种次序
A = [0 8;7 2;3 9;6 1];
M = A >= 6;
B = A; B(M) = 10:10:40
R = [true;false;true;false];
C = A; C(R,:) = [10 20;30 40]
% 试错：A(M) = [10 20 30]
% 试错：A(R,:) = 10:10:40

%% 【14】按原值分成两组
A = [1 4 7]; low = A < 5;
B = A;
B(low) = B(low) + 3;
B(~low) = B(~low) - 1
C = A;
C(low) = C(low) + 3;
high = C >= 5;
C(high) = C(high) - 1
current = find(B >= 5)

%% 【15】参考表能逐行对照吗
F = [21;24;28;33]; G = F;
A = [4 3;0 0;0 0;5 7];
W = [true;false;true;true];
E = [4;0;1.25;8];
shape = all(size(E)==size(F))
same = all(G == F)
G = G([1 3 2 4]);
moved = find(G ~= F)
wrongSize = size(E(1:3))

%% 【16】只标定已写行的乙通道
F = [21;24;28;33];
A = [4 3;0 0;0 0;5 7];
W = [true;false;true;true];
B = A;
B(W,2) = A(W,2) + 1;
r = find(W);
report = [r F(r) A(W,2) B(W,2)]
unchanged = all(B(:,1)==A(:,1))
idle = B(~W,2) == A(~W,2)

%% 【17】容差边界与整批判定
A = [4 3;0 0;0 0;5 7];
W = [true;false;true;true];
B = A; B(W,2) = A(W,2) + 1;
E = [4;0;1.25;8]; tol = 0.25;
x = B(:,2); d = abs(x-E);
ok = isfinite(x) & isfinite(E);
bad = find(W & (~ok | (d > tol)));
kept = all(B(:,1)==A(:,1));
kept = kept && all(x(~W)==A(~W,2));
err = d(W)
pass = any(W) && isempty(bad) && kept

%% 【18】超差、缺参考与空批次
W = [true;false;true;true];
x = [4;0;1;8]; tol = 0.25;
E = [4;0;1.5;8];
bad1 = find(W & (abs(x-E)>tol))
E = [4;0;1.25;NaN];
naive = find(W & (abs(x-E)>tol));
ok = isfinite(x) & isfinite(E);
bad2 = find(W & (~ok | abs(x-E)>tol))
miss = isempty(naive)
W(:) = false;
hasData = any(W)

%% 【19】R1 位置还是开关
A = [12 4 0 6]; p = [1 1 1];
x = A(p)
y = A(logical(p))
z = A([false;true;false;true])
% 试错：A([0 1 0 1])

%% 【20】R2 最后两格
A = [1 5;8 0;5 7];
M = A >= 5;
k = find(M,2,'last')
[r,c,v] = find(M,2,'last');
points = [r c v A(k)]
first = find(any(M,2),1)

%% 【21】P1 同一秒的两帧
F = [41;43;48;51]; t = [0;2;2;5];
A = [1 0;-1 8;2 8;6 3];
R = A(:,1) >= 0;
origin = find(R);
B = A(R,:);
[i,c] = find(B >= 6);
r = origin(i);
v = A(sub2ind(size(A),r,c));
report = [r F(r) t(r) c v]
early = find(R & any(A>=6,2),1)

%% 【22】P2 只改已写的行
A = [0 0;0 0;4 3;6 7];
W = [false;true;true;true];
x = A(:,2); B = A;
lo = W & (x < 4); hi = W & ~lo;
B(lo,2) = x(lo) + 2;
B(hi,2) = x(hi) - 1;
E = [0;2;5.5;6]; y = B(:,2);
ok = isfinite(y) & isfinite(E);
bad = find(W & (~ok | abs(y-E)>0.25))
values = y(W)
kept = all(B(:,1)==A(:,1));
kept = kept && all(y(~W)==x(~W));
pass = any(W) && isempty(bad) && kept
