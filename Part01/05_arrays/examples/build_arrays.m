%% 【01】同一组读数，两种列序
A = [10 24; 11 28; 12 31]
B = [24,10; 28,11; 31,12]
pair = [A(2,1) B(2,1)]

%% 【02】负数还是减法
A = [4 -2; 7 -3]
B = [4 - 2; 7 - 3]
count = [numel(A) numel(B)]
% 单独在命令行试错，整份运行时保留注释
% bad = [4 -2; 7 - 3]

%% 【03】同一张表的四个计数
A = [10 24; 11 28; 12 31];
[m,n] = size(A);
many = [m n numel(A) length(A)]
B = [10 24];
one = [size(B,1) size(B,2) numel(B) length(B)]

%% 【04】空表保留了几列
A = []; B = zeros(0,2); C = zeros(3,0);
a = [size(A) numel(A) length(A) isempty(A)]
b = [size(B) numel(B) length(B) isempty(B)]
c = [size(C) numel(C) length(C) isempty(C)]

%% 【05】给定步长和给定点数
step = 0:2:5
fixed = linspace(0,5,3)
back = 5:-2:0
points = numel(linspace(0,5))

%% 【06】空序列与单点
up = 5:0; zeroStep = 0:0:5;
none = linspace(0,5,0);
shapes = [size(up); size(zeroStep); size(none)]
first = 0:6:5
last = linspace(0,5,1)

%% 【07】一个尺寸和两个尺寸
square = zeros(3)
column = zeros(3,1)
row = ones([1 3])
id = eye(2,3)

%% 【08】占位值和逻辑标记
raw = NaN(1,3)
seen = false(1,3)
ready = true(1,3)
kind = class(seen)

%% 【09】尺寸和类型分别取自哪里
p = uint16([8 6 4]);
x = zeros(size(p));
y = zeros(2,1,'like',p);
z = zeros([2 1],'single');
dims = [size(x); size(y); size(z)]
types = [class(x) ' ' class(y) ' ' class(z)]

%% 【10】连续写入的全零帧
A = zeros(3,2); used = 0;
A(used+1,:) = [8 6]; used = used + 1;
before = A
A(used+1,:) = [0 0]; used = used + 1;
after = A
counts = [size(A,1) used]

%% 【11】跳过第二行再改写第三行
A = zeros(3,2); seen = false(3,1);
A(1,:) = [8 6]; seen(1) = true;
A(3,:) = [0 0]; seen(3) = true;
A(3,:) = [0 0]; seen(3) = true;
A
seen
used = sum(seen)

%% 【12】R1 先分行再数元素
x = 6; y = 2;
A = [x -y; y -x]
B = [x-y; y-x]
check = [size(A) length(A); size(B) length(B)]

%% 【13】R2 还能认出通道数吗
A = zeros(0,4);
B = zeros(4,0);
a = [size(A) numel(A) length(A)]
b = [size(B) numel(B) length(B)]
ok = [size(A,2)==4 size(B,2)==4]

%% 【14】P1 先定时刻，后建表
t = 9:-2:2
s = linspace(9,2,numel(t))
data = NaN(numel(s),2);
dims = size(data)
singlePoint = linspace(9,2,1)

%% 【15】P2 零值写在什么位置
p = uint16([6 2 9]); n = 3;
A = zeros(n,size(p,2),'like',p);
seen = false(n,1);
A(2,:) = p; seen(2) = true;
A(1,:) = zeros(size(p),'like',p);
seen(1) = true;
A
seen
used = sum(seen)
