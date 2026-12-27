%% 【01】例 3.5　逐帧比较温度和电流
T = [79;80;79;80];
I = [2;2;3;3];
A = T >= 80; B = I >= 3;
flags = [A B ~A (A & B) (A | B) xor(A,B)]
dims = size(flags)

%% 【02】同一时刻与所有配对
p = [0;1]; q = [1;0];
paired = xor(p,q)
row = q.';
pairs = xor(p,row)
off = pairs(2,1)
fixed = xor(p,row.')

%% 【03】标量与空列
A = logical([0;1]);
both = A & true
e = false(0,1);
z = e | [1 0 1];
dims = size(z)
kind = class(z)

%% 【04】例 3.6　跳过右项
a = false && [0 1]
b = true || [0 1]

%% 【05】改问每一项或只问指定位置
v = [0 1];
eachAnd = true & v
eachOr = false | v
second = true && v(2)
first = false || v(1)

%% 【06】空向量、低于下限、恰好到限
v = [];
hit = ~isempty(v) && (v(1) >= 3);
retry = isempty(v) || (v(1) < 3);
emptyCase = [hit retry]
v = 2;
lowCase = [(~isempty(v) && (v(1) >= 3)), (isempty(v) || (v(1) < 3))]
v = 3;
edgeCase = [(~isempty(v) && (v(1) >= 3)), (isempty(v) || (v(1) < 3))]

%% 【07】有位置，未必有读数
v = NaN;
emptyFlags = [isempty([]) isempty(0) isempty(v)]
hit = ~isempty(v) && (v(1) >= 3)
retry = isempty(v) || (v(1) < 3)
absent = ~isempty(v) && isnan(v(1))

%% 【08】保护第二项
k = 2; v = 6;
hitWithOne = (numel(v) >= k) && (v(k) >= 3)
v = [6 3];
hitWithTwo = (numel(v) >= k) && (v(k) >= 3)
count = numel(v)
