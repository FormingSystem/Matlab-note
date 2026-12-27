%% 【01】算术、比较、赋值
a = 2; b = 3; c = 5;
p = a + b >= c
q = a + b > c
pair = [p q]
kind = class(pair)
dims = size(pair)

%% 【02】逻辑转换与比较
x = [-1 0 2];
nonzero = logical(x)
positive = x > 0
same = [true false]
numType = class(1)
flagType = class(true)

%% 【03】赋值前后的比较
x = 254;
before = x == 255
saved = x
x = 255;
after = x == 255
x

%% 【04】例 3.1　六行对应六种关系
x = [254 255 256];
u = 255;
r = [x < u; x <= u; x == u;
     x ~= u; x >= u; x > u]

%% 【05】例 3.2　同列配对，行列展开
v = [2;4];
one = v <= 3
two = v <= [3;5]
gridOK = v <= [3 5]
cell21 = gridOK(2,1)

%% 【06】舍入与测量容差
x = 0.1 + 0.2;
exact = x == 0.3
gap = abs(x - 0.3)
u = [1.75 2 2.25 2.5];
err = abs(u - 2)
inside = err <= 0.25

%% 【07】例 3.3　保留原文
raw = ["2" "ERR" "NaN"];
v = str2double(raw)
same = v == v
other = v ~= 2
bad = isnan(v)

%% 【08】例 3.3　逐个核对非数
z = str2double("ERR");
order = [z < 2, z <= 2, z == 2, ...
         z ~= 2, z >= 2, z > 2]
self = [z == z, z ~= z]
test = isnan([z Inf -1])
