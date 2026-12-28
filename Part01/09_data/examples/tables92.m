%% 【01】 选出两帧
tag = ["0098";"0100";"0101"];
V = [3;0;NaN];
T = table(tag,V);
U = T([3 2],:);
disp(size(U))
disp(U)

%% 【02】 三个读数有几行
tag = ["0098" "0100" "0101"];
V = [3 0 NaN];
R = table(tag,V);
disp([size(R) size(R.V)])
tag = tag(:); V = V(:);
T = table(tag,V);
disp([height(T) width(T) size(T.V)])

%% 【03】 建表时指定变量名
id = ["0098";"0100";"0101"];
x = [3;0;NaN];
T = table(id,x,'VariableNames',["tag","V"]);
disp(T.Properties.VariableNames{1})
disp(T.tag(2))
disp(T.V(2))

%% 【04】 行数不等
tag = ["0098";"0100";"0101"];
V = [3 0 NaN];
disp([size(tag,1) size(V,1)])
try
    T = table(tag,V);
catch err
    disp(err.identifier)
end

%% 【05】 同一变量的三种读法
tag = ["0098";"0100";"0101"];
V = [3;0;NaN];
T = table(tag,V);
P = T(:,2);
Q = T{:,2};
R = T.V;
disp(class(P))
disp(class(Q))
disp(class(R))
disp([P.V Q R])

%% 【06】 同样加一，保留了什么
V = [3;0;NaN];
T = table(V);
P = T(:,"V") + 1;
Q = T{:,"V"} + 1;
disp(class(P))
disp(class(Q))
disp([P.V Q])

%% 【07】 变量名来自哪里
tag = ["0098";"0100";"0101"];
V = [3;0;NaN];
T = table(tag,V);
key = "V";
U = T(:,["V","tag"]);
disp(U.Properties.VariableNames{1})
disp(U.tag(1))
disp([T.(key)(1) U.(key)(1) U{1,1}])

%% 【08】 少写一个下标
V = [3;0;NaN];
T = table(V);
try
    p = T(2);
catch err
    disp(err.identifier)
end
disp(T{2,1})

%% 【09】 先选行，再改顺序
tag = ["0041";"0042";"0043";"0044";"0045"];
ms = [0;2;3;6;8];
A = [2;NaN;8;5;9];
B = [5;7;0;NaN;4];
T = table(tag,ms,A,B);
keep = isfinite(T.A) & T.A > 5;
U = T(keep,["tag","A"]);
disp(U.tag(1))
disp(U.A.')
disp(T{[5 3],["B","A"]})

%% 【10】 没有选中任何一行
A = [2;NaN;8;5;9];
B = [5;7;0;NaN;4];
T = table(A,B);
rows = T.A > 9;
P = T(rows,:);
Q = T{rows,:};
disp(class(P))
disp(class(Q))
disp([size(P) size(Q)])

%% 【11】 行名与编号
tag = ["0041";"0042";"0043"];
A = [2;NaN;8];
T = table(tag,A);
T.Properties.RowNames = ["p";"q";"r"];
U = T([3 1],:);
disp(U.Properties.RowNames{1})
disp(U.tag(1))
v = T.A;
disp([T{"r","A"} U{1,"A"} T.A("r",:) v(3,:)])
try
    disp(v("r",:))
catch err
    code = 'unableToUseTypeAsIndex';
    disp(endsWith(err.identifier,code))
end

%% 【12】 一个变量里的两列
ms = [0;2;3];
I = [2 5;NaN 7;8 0];
T = table(ms,I);
U = T([3 1],"I");
X = T{[3 1],["I","ms"]};
disp([size(T) size(T.I)])
disp([size(U) size(X)])
disp(X)

%% 【13】 拼接成功也要查类型
tag = ["0042";"0043"];
A = [NaN;8];
T = table(tag,A);
X = T{:,:};
disp(class(X))
disp(X(2,2))
disp(ismissing(X(1,2)))
disp(class(T.A))

%% 【14】 两个变量不能合成一个数组
A = [8;5];
note = {'ok';'test'};
T = table(A,note);
U = T(:,["A","note"]);
disp(class(U))
try
    X = T{:,:};
catch err
    code = 'ExtractDataIncompatibleTypeError';
    disp(endsWith(err.identifier,code))
end
disp(T.note{1})

%% 【15】 改一个值与替换整个变量
A = uint8([2;7;8]);
T = table(A);
T{2,"A"} = 7.6;
disp(class(T.A))
disp(T.A(2))
T.A = [2;7.6;8];
disp(class(T.A))
disp(T.A(2))

%% 【16】 两个变量的顺序对调
T = table([2;8],[5;0],'VariableNames',["A","B"]);
U = table(7,3,'VariableNames',["B","A"]);
T(1,:) = U;
disp(T{1,:})
T(1,:) = U(:,["A","B"]);
disp(T{1,:})

%% 【17】 增加与删除
A = [2;8]; B = [5;0];
T = table(A,B);
T(end+1,:) = {5,4};
T.sumAB = T.A + T.B;
disp(T{:,:})
T(1,:) = [];
T(:,"B") = [];
disp(T{:,:})

%% 【18】 副本中的位置变了
tag = ["0041";"0042";"0043"];
A = [2;NaN;8];
T = table(tag,A);
U = T([2 3],:);
key = "0043";
i = find(U.tag == key);
j = find(T.tag == key);
assert(isscalar(i) && isscalar(j))
U.A(i) = 6;
disp([i j U.A(i) T.A(j)])
T.A(j) = U.A(i);
disp(T.A.')

%% 【19】 例 9.2 分别查两路首笔
tag = ["0041";"0042";"0043";"0044";"0045"];
ms = [0;2;3;6;8];
A = [2;NaN;8;5;9];
B = [5;7;0;NaN;4];
T = table(tag,ms,A,B);
for key = ["A" "B"]
    y = T.(key);
    k = find(isfinite(y) & y > 5,1);
    if ~isempty(k)
        disp(key + " " + T.tag(k))
        disp([T.ms(k) y(k)])
    else
        disp(key + " none")
    end
end

%% 【20】 找到最早一帧的所有通道
tag = ["0041";"0042";"0043";"0044";"0045"];
ms = [0;2;3;6;8];
A = [2;NaN;8;5;9];
B = [5;7;0;NaN;4];
T = table(tag,ms,A,B);
names = ["A","B"];
Y = T{:,names};
hit = isfinite(Y) & Y > 5;
k = find(any(hit,2),1);
if ~isempty(k)
    disp(T.tag(k))
    disp(names(hit(k,:)))
else
    disp("none")
end

%% 【21】 并列和无命中
tag = ["0041";"0042";"0043"];
A = [Inf;7;8]; B = [5;7;0];
T = table(tag,A,B);
Y = T{:,["A","B"]};
for limit = [5 8]
    hit = isfinite(Y) & Y > limit;
    k = find(any(hit,2),1);
    if isempty(k)
        disp("none")
    else
        disp(T.tag(k))
        disp(find(hit(k,:)))
    end
end

%% 【22】 同一条记录的两个尺寸
id = ["X";"Y";"Z"];
V = [1 3;2 4;5 6];
T = table(id,V);
P = T(2,"V");
Q = T{2,"V"};
disp([size(P) size(Q)])
disp(Q)

%% 【23】 调换顺序后再取数
ms = [0;2;5]; A = [0;7;4];
T = table(ms,A);
for order = [1 2;2 1]
    U = T(:,order);
    old = U{:,2};
    good = U.A;
    disp([old(2) good(2)])
end

%% 【24】 选取有效的两次测量
id = ["K8";"K2";"K5";"K1"];
V = [3;0;NaN;5]; I = [2;7;1;4];
T = table(id,V,I);
keep = isfinite(T.V) & isfinite(T.I);
U = T(keep & T.I >= 4,["id","V","I"]);
U.mW = U.V .* U.I;
disp(U.id(1))
disp(U.id(2))
disp(U{:,["V","I","mW"]})
