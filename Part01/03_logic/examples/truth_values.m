%% 【01】非放在哪里
x = 2;
high = x > 3
notHigh = ~(x > 3)
first = ~x > 3
flags = ~[-1 0 2]

%% 【02】不等、取反、忽略输出
v = [4 8 8];
different = v ~= 8
negated = ~(v == 8)
[~,k] = max(v)
z = NaN;
missingTest = [~(z > 3), z <= 3]

%% 【03】例 3.4　两个条件都成立时
u = 2; A = u >= 1; B = u <= 3;
both = A && B
either = A || B
one = xor(A,B)
plain = [A & B, A | B]

%% 【04】例 3.4　并排核对四种组合
A = logical([0;0;1;1]);
B = logical([0;1;0;1]);
truth = [A B ~A (A & B) (A | B) xor(A,B)]

%% 【05】逻辑与和按位与
a = uint8(2); b = uint8(1);
both = a & b
bits = bitand(a,b)
kind = class(bits)
checks = [xor(a,b), a ~= b]

%% 【06】并非都成立
A = logical([0;0;1;1]);
B = logical([0;1;0;1]);
left = ~(A & B); right = (~A) | (~B);
neither = (~A) & (~B);
check = [A B left right neither]

%% 【07】都不成立
A = logical([0;0;1;1]);
B = logical([0;1;0;1]);
left = ~(A | B); right = (~A) & (~B);
check = [A B left right]

%% 【08】未通过与已越界
u = [0 2 4 NaN];
A = u >= 1; B = u <= 3;
inside = A & B
notInside = ~inside
outside = (u < 1) | (u > 3)
bad = isnan(u)
