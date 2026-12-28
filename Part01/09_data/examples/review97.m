%% 【01】 温度相同，编号不同
tag = ["08";"11";"03"];
temp_C = [25;19;25];
T = table(temp_C,tag);
rows = find(T.temp_C == 25);
for k = rows.'
    fprintf('%d %s %d\n',k,T.tag(k),T.temp_C(k))
end
i = find(T.tag == "03");
disp([i T.temp_C(i)])

%% 【02】 R1 读回的结构体
rec.gain = 4;
p = [tempname '.mat'];
save(p,'rec')
rec.gain = 9;
S = load(p,'rec');
S.rec.gain = 6;
U = load(p,'rec');
disp([rec.gain S.rec.gain U.rec.gain])
delete(p)

%% 【03】 R2 同温度的两帧
tag = ["09";"02";"07"];
temp_C = [18;18;9];
T = table(temp_C,tag);
hit = T.temp_C == 18;
A = T(hit,"temp_C");
B = T{hit,"temp_C"};
C = T.tag(hit);
fprintf('%s %d %d\n',class(A),size(A))
fprintf('%s %d %d\n',class(B),size(B))
fprintf('%s %s\n',C(1),C(2))

%% 【04】 R3 时间窗的右端
t = milliseconds([5;0;4]);
row = (1:3).';
T = timetable(t,row);
T = sortrows(T);
a = milliseconds(0);
b = milliseconds(5);
A = T(timerange(a,b),:);
B = T(timerange(a,b,'closed'),:);
disp([A.row milliseconds(A.t)])
fprintf('---\n')
disp([B.row milliseconds(B.t)])

%% 【05】 R4 输出文本与原值
t = [1;2];
x = [7.99;8.01];
M = [t x];
f = '%.0f:%.1f\n';
fprintf(f,M)
fprintf('---\n')
s = sprintf(f,M.');
fprintf('%s',s)
disp((x >= 8).')

%% 【06】 D1 补零能找回编号吗
p = 'codes97.csv';
o = detectImportOptions(p);
o.VariableNamesLine = 1;
o.VariableUnitsLine = 2;
o.DataLines = [3 Inf];
o = setvartype(o,'tag','double');
A = readtable(p,o);
fprintf('%03d %03d\n',A.tag)
o = setvartype(o,'tag','string');
B = readtable(p,o);
fprintf('%s %s\n',B.tag(1),B.tag(2))

%% 【07】 D2 行数与计划编号
want = ["A";"B";"C"];
due = [0;10;20];
tag = ["C";"A";"X"];
ms = [23;0;10];
disp(numel(tag) == numel(want))
for j = 1:numel(want)
    r = find(tag == want(j));
    pair = [NaN NaN];
    if isscalar(r)
        pair = [r ms(r)-due(j)];
    end
    disp([numel(r) pair])
end

%% 【08】 D3 另一列的零
A = [2;NaN;8];
B = [4;0;9];
T = table(A,B);
U = rmmissing(T);
disp(U.B.')
disp(T.B.')
[z,f] = fillmissing(A,'linear');
disp([z(2) f(2)])

%% 【09】 D4 覆盖与重复表头
id = [6;7;8];
x = [4;9;4];
T = table(id,x);
p = [tempname '.csv'];
writetable(T(1:2,:),p)
writetable(T(3,:),p)
fprintf('rows = %d\n',height(readtable(p)))
fprintf('---\n')
q = [tempname '.csv'];
writetable(T(1:2,:),q)
fprintf('%s%s',fileread(q),fileread(p))
delete(q)
delete(p)

%% 【10】 D4 核对文件中的非空行
id = [6;7;8];
x = [4;9;4];
T = table(id,x);
p = [tempname '.csv'];
writetable(T(1:2,:),p)
writetable(T(3,:),p,'WriteMode','append', ...
    'WriteVariableNames',false)
fprintf('%s',fileread(p))
s = readlines(p,'EmptyLineRule','skip');
ref = ["id,x";"6,4";"7,9";"8,4"];
disp([isequal(s,ref) isequal(T,readtable(p))])
delete(p)

%% 【11】 P1 按编号查温度
tag = ["A";"C";"B";"C"];
temp_C = [22;16;22;19];
T = table(temp_C,tag);
ask = ["B";"A";"Z";"C"];
for j = 1:numel(ask)
    r = find(T.tag == ask(j));
    out = [NaN NaN];
    if isscalar(r)
        out = [r T.temp_C(r)];
    end
    disp([numel(r) out])
end

%% 【12】 P2 按列名读电压原文
p = 'probe97.csv';
o = detectImportOptions(p);
o = setvartype(o,["id" "raw_V"],'string');
o = setvartype(o,"ms",'double');
T = readtable(p,o);
for i = 1:height(T)
    fprintf('%s %d %s\n', ...
        T.id(i),T.ms(i),T.raw_V(i))
end

%% 【13】 P2 填补后回到原行
p = 'probe97.csv';
o = detectImportOptions(p);
o = setvartype(o,["id" "raw_V"],'string');
o = setvartype(o,"ms",'double');
T = readtable(p,o);
x = str2double(T.raw_V);
assert(isequal(isnan(x),T.raw_V == "NA"))
[t,k] = sort(T.ms);
assert(all(diff(t)>0))
[z,f] = fillmissing(x(k),'linear', ...
    'SamplePoints',t,'EndValues','none');
est = NaN(size(x)); used = false(size(x));
est(k(f)) = z(f);
used(k(f)) = true;
disp([(1:height(T)).' x est used])

%% 【14】 P3 写出原文和换算规则
id = ["01";"02"];
raw = ["02";"2"];
rule.VperCode = 0.25;
V = str2double(raw)*rule.VperCode;
T = table(id,raw,V);
b = tempname;
c = [b '.csv'];
m = [b '.mat'];
writetable(T,c)
save(m,'T','rule')
fprintf('%s',fileread(c))
disp([isfile(c) isfile(m)])
delete(c)
delete(m)

%% 【15】 P3 对照写前记录
[T,rule,c,m] = pair97();
o = detectImportOptions(c);
o = setvartype(o,[1 2],'string');
U = readtable(c,o);
S = load(m,'T','rule');
v = str2double(S.T.raw)*S.rule.VperCode;
disp([isequal(U,T) isequal(S.T,T) ...
    isequal(rule,S.rule) isequal(v,T.V)])
U.raw(1) = "2";
z = str2double(U.raw)*rule.VperCode;
disp([isequal(z,T.V) isequal(U.raw,T.raw)])
delete(c)
delete(m)

%% 【16】 P4 对齐三份记录
A = [0 5;1 -1;2 6];
B = [0 5;2 6];
C = [0 5;1 5;2 6];
logs = {A,B,C};
code = NaN(3,3);
for j = 1:3
    R = logs{j};
    code(R(:,1)+1,j) = R(:,2);
end
fprintf('%d %d %d\n',~isnan(code).')
fprintf('---\n')
disp(code)

%% 【17】 P4 只按实收有效帧判断
code = [5 5 5 5;-1 NaN 5 4;6 6 6 6];
t = (0:2).';
ok = code >= 1 & code <= 7;
hi = ok & 0.5*code >= 2.5;
first = NaN(1,4);
for j = 1:4
    w = hi(1:2,j) & hi(2:3,j);
    k = find(w,1);
    if ~isempty(k)
        first(j) = t(k+1);
    end
end
disp(first)

%% 【18】 P4 内部判断的两种可能
t = (0:2).';
for mid = [4 5]
    x = 0.5*[5;mid;6];
    hi = x >= 2.5;
    w = hi(1:2) & hi(2:3);
    k = find(w,1);
    first = NaN;
    if ~isempty(k)
        first = t(k+1);
    end
    disp([mid w.' first])
end
