%% 【01】一组温度的三种答案
t = [19 20 21 24 25 NaN];
high = (t >= 21) & (t <= 24)
some = any(high)
every = all(high)

%% 【02】直接检查数值与先比较
x = [-2 3];
direct = [any(x) all(x)]
positive = [any(x > 0) all(x > 0)]
x = NaN;
raw = [any(x) all(x) isempty(x)]
tested = [any(x > 0) all(x > 0)]

%% 【03】空输入与非空要求
x = [];
empty = isempty(x)
some = any(x)
every = all(x)
accepted = ~isempty(x) && all(x > 0)

%% 【04】沿第 1 维合并行
M = [1 0 0; 1 1 0] > 0
byDefault = any(M)
someFrame = any(M,1)
everyFrame = all(M,1)

%% 【05】沿第 2 维合并列
M = [1 0 0; 1 1 0] > 0;
someChannel = any(M,2)
everyChannel = all(M,2)
shape = size(someChannel)

%% 【06】所有元素合成一组
M = [1 0 0; 1 1 0] > 0;
v = M(:)
one = [any(v) any(M,'all') any(M,[1 2])]
each = [all(v) all(M,'all') all(M,[1 2])]

%% 【07】只剩一帧
M = [1 0 0] > 0;
byDefault = any(M)
byChannel = any(M,1)
byFrame = any(M,2)

%% 【08】空组和没有组
A = zeros(0,3);
B = zeros(3,0);
one = any(A,1)
each = all(A,1)
noGroups = size(any(B,1))
whole = [any(B,'all') all(B,'all')]

%% 【09】例 3.8　各有一项
v = [-1; 256];
lo = v >= 0;
hi = v <= 255;
pairs = [lo hi (lo & hi)]
same = any(lo & hi)
apart = any(lo) && any(hi)

%% 【10】例 3.8　改动第二项
v = [-1; 255];
lo = v >= 0;
hi = v <= 255;
pairs = [lo hi (lo & hi)]
same = any(lo & hi)
apart = any(lo) && any(hi)

%% 【11】把一列和一行配对
lo = [0; 1] > 0;
hi = [1 0] > 0;
pairMap = lo & hi
crossed = any(pairMap,'all')
aligned = any(lo(:) & hi(:))

%% 【12】每帧有一路与固定一路
M = [1 0 0; 0 1 1] > 0;
perFrame = any(M,2)
perChannel = all(M,1)
covered = all(perFrame)
fixed = any(perChannel)
