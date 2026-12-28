%% 【01】合并行、合并列和整表求和
A = [1 2;3 0;4 1];
byChannel = sum(A,1)
byFrame = sum(A,2)
total = sum(A,"all")
defaultSum = sum(A)
% 试错：sum(A,0)
%% 【02】只剩一行或一列
A = [4 1];
B = A.';
row = sum(A)
column = sum(B)
keepRow = sum(A,1)
keepCol = sum(B,2)
%% 【03】两页合算与分开统计
A = [1 2;3 0;4 1];
X = cat(3,A,A+2);
pages = sum(X,3)
s = sum(X,[1 3])
dims = size(s)
same = isequal(sum(A,3),A)
% 试错：sum(X,[1 1])
%% 【04】平均值要除以几
A = [1 2;3 0;4 1];
u = mean(A,1)
v = mean(A,2)
m = mean(A,"all")
check = sum(A(:,1))/size(A,1)
%% 【05】两批平均值能直接平均吗
A = [1 3];
B = [5 7 9];
equalBatch = mean([mean(A) mean(B)])
equalPoint = mean([A B])
n = [numel(A) numel(B)];
again = (2*n(1)+7*n(2))/sum(n)
%% 【06】由逻辑值计数
A = [1 2;3 0;4 1];
hit = A >= 2;
count = sum(hit,1)
share = mean(hit,1)
rowCount = sum(hit,2)
%% 【07】每列的最大值和最小值
A = [1 2;3 0;4 1];
[hi,r] = max(A,[],1)
[lo,j] = min(A,[],1)
point = [A(r(1),1) A(r(2),2)]
%% 【08】比较一个数与指定第二维
A = [1 2;3 0;4 1];
floor2 = max(A,2)
[hi,c] = max(A,[],2)
% 试错：[p,q] = max(A,2)
%% 【09】维内位置和线性位置
A = [1 2;3 0;4 1];
[hi,r] = max(A,[],1);
[~,k] = max(A,[],1,"linear");
index = [hi;r;k]
picked = A(k)
wrong = A(r)
%% 【10】并列最大值的成对坐标
A = [0 9;9 0];
[m,k] = max(A,[],"all");
first = [m k]
[r,c] = find(A == m);
pairs = [r c]
mixed = A(min(r),min(c))
%% 【11】四个函数怎样处理缺测
A = [0 NaN 6];
base = [sum(A) mean(A) min(A) max(A)]
s = sum(A,"omitmissing");
u = mean(A,"omitmissing");
omit = [s u]
b = max(A,[],"includemissing")
top = max([A Inf],[],"omitmissing")
%% 【12】零行与全缺测
A = zeros(0,2);
B = [NaN NaN;NaN NaN];
s = sum(A,1);
u = mean(A,1);
[m,k] = max(A,[],1);
empty = [s;u]
dims = [size(m);size(k)]
v = sum(B,1,"omitmissing");
w = mean(B,1,"omitmissing");
[h,i] = max(B,[],1);
missing = [v;w;h;i]
%% 【13】每路的有效样本数
A = [0 NaN;9 7;4 Inf];
W = [true;false;true];
good = W & isfinite(A);
n = sum(good,1)
B = A;
B(~good) = NaN;
u = mean(B,1,"omitmissing")
ok = any(W) && all(good(W,:),"all")
%% 【14】从首峰回查全部并列帧
v = [0;99;8;NaN;8];
F = [41;44;52;59;63];
t = [0;1;4;5;2];
W = logical([1;0;1;1;1]);
origin = find(W & isfinite(v));
y = v(origin);
[m,k] = max(y);
r = origin(k);
first = [m k r F(r) t(r)]
rows = origin(y == m);
ties = [rows F(rows) t(rows)]
[~,j] = min(t(rows));
early = F(rows(j))
%% 【15】交换通道所在的两行
A = [3 90 1 6 2;0 99 8 NaN 8];
C = [11;22];
F = [41 44 52 59 63];
W = logical([1 0 1 1 1]);
p = [2 1];
B = A(p,:);
D = C(p);
[hi,k] = max(B(:,W),[],2);
frames = F(W);
id = frames(k);
report = [D hi id(:)]
wrong = [C hi id(:)]
%% 【16】转置后交换两列
A = [0 3;99 90;8 1;NaN 6;8 2];
C = [22 11];
F = [41;44;52;59;63];
W = logical([1;0;1;1;1]);
p = [2 1];
B = A(:,p);
D = C(p);
[hi,k] = max(B(W,:),[],1);
frames = F(W);
report = [D;hi;frames(k).']
beta = B(3,D == 22)
%% 【17】R1 只剩一帧
A = [2 6 7];
auto = mean(A)
each = mean(A,1)
total = sum(A,2)
%% 【18】R2 少写方括号
A = [3 1;0 4;5 5];
cap = min(A,2)
[lo,c] = min(A,[],2)
%% 【19】P1 两批数据怎样合算
A = [0 4 99;8 NaN Inf];
W = logical([1 1 0;1 1 1]);
good = W & isfinite(A);
n = sum(good,2)
B = A;
B(~good) = NaN;
batch = mean(B,2,"omitmissing")
pool = mean(A(good))
ok = all(any(W,2)) && all(good(W))
%% 【20】P2 调换两路之后
A = [1 0;9 NaN;3 4;5 4];
C = [11 22]; p = [2 1];
F = [21;25;31;38];
W = logical([1;0;1;1]);
B = A(:,p); D = C(p);
v = B(:,D == 22);
r = find(W & isfinite(v));
hit = r;
if ~isempty(r)
    hit = r(v(r) == max(v(r)));
end
out = [F(hit) v(hit)]
