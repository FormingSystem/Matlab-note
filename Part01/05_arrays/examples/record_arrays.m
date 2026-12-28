%% 【01】两路峰帧能否排成两行
A = 38;
B = [31 38];
flat = [A B]
C = {A,B};
outer = size(C)
counts = [numel(A) numel(B)]
% 试错：[A;B]
%% 【02】列放属性，行放通道
C = {11,"mV",[0 5];22,"mA",[0 4 4]};
shape = size(C)
tag = C{2,1}
unit = C{2,2}
v = C{2,3}
kind = class(v)
%% 【03】三格都写过吗
C = cell(1,3);
W = false(1,3);
C{1} = 0;  W(1) = true;
C{2} = []; W(2) = true;
square = size(cell(3))
outer = size(C)
empty = [isempty(C{1}) ...
    isempty(C{2}) isempty(C{3})]
written = W
zeroSlots = size(cell(1,0))
%% 【04】取一格、取一组、取一个数
C = {38,[31 38]};
box = C(2);
v = C{2};
type1 = class(box)
type2 = class(v)
sizes = [size(box);size(v)]
first = C{2}(1)
last = C{end}(end)
short = C{end-1}(end)
%% 【05】换内容和换元胞
A = {38,[31 38]};
A{2}(1) = 25;
A(1) = {21};
v = A{2}
id = A{1}
B = A;
B{1} = {21};
types = [iscell(A{1}) iscell(B{1})]
inside = B{1}{1}
% 试错：A(1) = 5;
%% 【06】清空、删除和扩展
C = {10,20,30};
D = C;
C{2} = [];
D(2) = [];
lengths = [numel(C) numel(D)]
middle = isempty(C{2})
oldThird = [C{3} D{2}]
D{4} = 40;
gap = [numel(D) isempty(D{3})]
%% 【07】先选行，再按列展开
A = {11,12;21,22};
B = A([2 1],:);
one = A{[2 1],:}
[a,b,c,d] = A{[2 1],:};
order = [a b c d]
grid = size(B)
row = size({A{[2 1],:}})
% 试错：[a,b,c,d,e] = A{:};
%% 【08】实参、拼接和重新装入
C = {[1 4],[3 2]};
joined = [C{:}]
pick = max(C{:})
peak = max([C{:}])
packed = {C{2:-1:1}};
first = packed{1}
%% 【09】没有值和一个空值
C = {[],0,[2 3]};
none = {C{[]}};
singleBox = {C{1}};
kept = {C{:}};
flat = [C{:}]
counts = [numel(none) numel(singleBox)]
inside = isempty(singleBox{1})
sizes = [size(kept);size(flat)]
%% 【10】复制记录再改一个字段
S = struct();
S.id = 11;
S.unit = "mV";
S.v = [0 5];
T = S;
T.v(2) = 9;
before = S.v
after = T.v
sizes = [size(S);size(S.v)]
%% 【11】字段名来自变量
S = struct('id',11,'v',[]);
key = "v";
exists = isfield(S,key)
blank = isempty(S.(key))
S.(key) = [0 5];
S.note = "test";
T = rmfield(S,'note');
flags = [isfield(S,'note') ...
    isfield(T,'note')]
x = T.(key)(2)
%% 【12】第二条记录还缺什么
S = struct('id',11,'v',[0 5]);
S(2).id = 22;
has = isfield(S,'v')
blank = isempty(S(2).v)
S(2).v = [0 4 4];
S(1).meta.unit = "mV";
x = S(2).v(3)
u = S(1).meta.unit
other = isempty(S(2).meta)
%% 【13】一条向量字段还是两条记录
A = struct('id',[11 22]);
B = struct('id',{11,22});
shapes = [size(A);size(B)]
same = isequal(A.id,[B.id])
counts = [numel(A.id) numel(B(1).id)]
%% 【14】逐条分配和整份复制
A = {11,22};
V = {[0 5],[0 4 4]};
S = struct('id',A,'v',V);
T = struct('id',[11 22],'v',V);
good = [S.id]
wrong = [T.id]
second = T(2).id
% 试错：struct('id',A,'v',V.')
%% 【15】空记录、空字段和元胞字段
V = {[0 5],[0 4 4]};
E = struct('v',{});
F = struct('v',{[]});
S = struct('v',{V});
shapes = [size(E);size(F);size(S)]
flags = [isfield(E,'v') isempty(F.v)]
inner = size(S.v)
x = S.v{2}(3)
%% 【16】先选记录还是先取字段
A = struct('id',{11,22}, ...
    'v',{[0 5],[0 4 4]});
ids = [A.id]
V = {A.v};
joined = [A.v]
[a,b] = A.v;
x = A(2).v(1)
last = V{2}(end)
% 试错：A.v(1)
%% 【17】补零会多报峰吗
v = [0 -1];
padded = [v 0];
original = find(v == max(v))
extra = find(padded == max(padded))
W = [true true false];
valid = find(W & ...
    padded == max(padded(W)))
%% 【18】把各路的帧号和读数放在一起
F = {[21 31],[21 31 38]};
V = {[0 5],[0 4 4]};
S = struct('id',{11,22}, ...
    'unit',{"mV","mA"},'f',F,'v',V);
S = S([2 1]);
ids = [S.id]
k = find(ids == 22);
u = S(k).unit
v = S(k).v;
peak = max(v)
frames = S(k).f(v == peak)
%% 【19】只换读数能查出错吗
S = struct('id',{11,22}, ...
    'unit',{"mV","mA"}, ...
    'f',{[21 31],[21 31]}, ...
    'v',{[0 5],[4 0]});
T = S;
T(1).v = S(2).v;
T(2).v = S(1).v;
fits = numel(T(1).v) == numel(T(1).f)
a = S(1).v; b = T(1).v;
right = S(1).f(a == max(a))
wrong = T(1).f(b == max(b))
%% 【20】按号查询，先清除旧报告
S = struct('id',{11,22}, ...
    'unit',{"mV","mA"},'f', ...
    {[21 31],[21 31 38]}, ...
    'v',{[0 5],[0 4 4]});
target = 22;
k = find([S.id] == target);
hit = []; m = []; u = "";
if isscalar(k) && ~isempty(S(k).v)
    v = S(k).v; u = S(k).unit;
    m = max(v); hit = S(k).f(v == m);
end
unit = u, count = numel(hit)
result = [m hit]
%% 【21】R1 第三格去了哪里
C = {7,[0 2],9};
C(2) = {[]};
a = C{3}
C(2) = [];
b = C{2}
dims = size(C)
%% 【22】R2 一份记录里的两批数据
V = {[3 0],[6 2]};
A = struct('id',4,'v',V);
B = struct('id',4,'v',{V});
sizes = [size(A);size(B)]
bad = [A.id]
good = B.id
last = B.v{2}(end)
%% 【23】P1 哪一批没有读数
C = {[2 0],[],[7 3 5]};
n = [numel(C{1}) numel(C{2}) ...
    numel(C{3})]
flat = [C{:}]
second = flat(n(1)+1:n(1)+n(2))
third = flat(sum(n(1:2))+1:end)
%% 【24】P2 按编号交付峰帧
S = struct('id',{13,6}, ...
    'unit',{"mV","mA"},'f', ...
    {[9 5 7],[]},'v',{[2 0 2],[]});
S = S([2 1]); target = 13; u = "";
k = find([S.id]==target); m=[]; hit=[];
if isscalar(k)
    u = S(k).unit; v = S(k).v;
    if ~isempty(v)
        m = max(v); hit = S(k).f(v==m);
    end
end
unit = u, peaks = [m hit]
counts = [numel(S) numel(k) numel(hit)]
