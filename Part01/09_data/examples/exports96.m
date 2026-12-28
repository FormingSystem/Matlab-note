%% 【01】 先看一帧的三个字段
tag = '0042';
a = 'NA';
b = 7;
est = 6;
fprintf('%s A=%s\n',tag,a)
fprintf('B=%d mA\n',b)
fprintf('A_est=%d mA\n',est)

%% 【02】 给同一个数换四种外观
x = 7.846;
fprintf('*%5.2f*\n',x)
fprintf('*%-5.2f*\n',x)
fprintf('*%+06.2f*\n',x)
fprintf('*%3.2f*\n',x)
fprintf('%.3f\n',x)

%% 【03】 小数位与有效数字
x = 12.346;
fprintf('%.2f\n',x)
fprintf('%.3g\n',x)
fprintf('%.2e\n',x)
fprintf('%03d %d%%\n',3,75)

%% 【04】 文字先留在变量里
label = '50%';
u = sprintf('%.1f V',2.5);
s = sprintf("%s: %s",label,u);
disp(class(u))
disp(class(s))
fprintf('%s\n',s)

%% 【05】 显示到门限会怎样
x = 4.996;
s = sprintf('%.2f',x);
y = str2double(s);
fprintf('%.3f %s\n',x,s)
disp([x >= 5 y >= 5])

%% 【06】 矩阵里的下一项
M = [1 10;2 20;3 30];
fprintf('%d,%d\n',M)

%% 【07】 两列分别传入会怎样
t = [1;2;3];
a = [10;20;30];
fmt = '%d,%d\n';
fprintf(fmt,t,a)
fprintf('---\n')
fprintf(fmt,[t a].')

%% 【08】 最后一个字段没有数
fmt = 'X=%d Y=%d\n';
fprintf(fmt,[1 2 3])
fprintf('END\n')

%% 【09】 字符串和数字按同一行取
tag = ["0041";"0042";"0043"];
a = ["2";"NA";"8"];
b = [5;7;0];
for k = 1:numel(tag)
    fprintf('%s,%s,%d\n',tag(k),a(k),b(k))
end

%% 【10】 打开一个不存在的文件
p = [tempname '.txt'];
[id,msg] = fopen(p,'r');
disp([id ~isempty(msg)])

%% 【11】 把一行写进新文件
p = [tempname '.txt'];
[id,msg] = fopen(p,'w','n','UTF-8');
assert(id >= 0,'%s',msg)
try
    n = fprintf(id,'%s,%d\n','0042',7);
catch err
    fclose(id);
    rethrow(err)
end
status = fclose(id);
assert(status == 0)
disp([n status])
fprintf('%s',fileread(p))
delete(p)

%% 【12】 字符数和字节数
p = [tempname '.txt'];
[id,msg] = fopen(p,'w','n','UTF-8');
assert(id >= 0,'%s',msg)
guard = onCleanup(@() fclose(id));
s = '甲,7';
n = fprintf(id,'%s',s);
clear guard
r = fileread(p,'Encoding','UTF-8');
disp([numel(s) n strcmp(s,r)])
delete(p)

%% 【13】 追加后再以写模式打开
p = [tempname '.txt'];
mode = 'waw';
for k = 1:3
    [id,msg] = fopen(p,mode(k));
    assert(id >= 0,'%s',msg)
    guard = onCleanup(@() fclose(id));
    fprintf(id,'%c',char('A'+k-1));
    clear guard
    disp(fileread(p))
end
delete(p)

%% 【14】 表头从哪里来
tag = ["0041";"0042"];
ms = [0;2];
T = table(tag,ms);
p = [tempname '.csv'];
writetable(T,p,'Encoding','UTF-8')
fprintf('%s',fileread(p))
delete(p)

%% 【15】 分隔符、行名与引号
T = table(["A;1";"B"],[2;3], ...
    'VariableNames',{'tag','V'});
T.Properties.RowNames = {'R1','R2'};
p = [tempname '.csv'];
writetable(T,p,'Delimiter',';', ...
    'WriteRowNames',true,'QuoteStrings',true)
fprintf('%s',fileread(p))
delete(p)

%% 【16】 第二批只追加数据
ms = [0;1;3];
V = [2;4;8];
T = table(ms,V);
p = [tempname '.csv'];
writetable(T(1,:),p)
writetable(T(2:end,:),p,'WriteMode','append', ...
    'WriteVariableNames',false)
fprintf('%s',fileread(p))
delete(p)

%% 【17】 编号相同还是读法相同
tag = ["0042";"42"];
ms = [0;1];
p = [tempname '.csv'];
writetable(table(tag,ms),p)
fprintf('%s',fileread(p))
U = readtable(p);
o = detectImportOptions(p);
o = setvartype(o,'tag','string');
V = readtable(p,o);
disp(class(U.tag))
disp(class(V.tag))
disp([U.tag(1)==U.tag(2) V.tag(1)==V.tag(2)])
delete(p)

%% 【18】 一格原文，两种读法
ms = [0;2;3];
A = ["2";"NA";"0"];
p = [tempname '.csv'];
writetable(table(ms,A),p)
fprintf('%s',fileread(p))
o = detectImportOptions(p);
o = setvartype(o,'A','string');
U = readtable(p,o);
o = setvartype(o,'A','double');
o = setvaropts(o,'A','TreatAsMissing','NA');
V = readtable(p,o);
disp(U.A(2))
disp([isnan(V.A(2)) V.A(3)])
delete(p)

%% 【19】 哪一格来自估计
T = five96();
for k = 1:height(T)
    fprintf('%s %s %s %g %d\n',T.tag(k), ...
        T.A_mA(k),T.B_mA(k),T.est_mA(k),T.used(k))
end

%% 【20】 同一批次写出两份文件
[T,rule] = five96();
base = tempname;
c = [base '.csv'];
m = [base '.mat'];
writetable(T,c,'Encoding','UTF-8')
save(m,'T','rule')
fprintf('%s',fileread(c))
fprintf('%d %d\n',isfile(c),isfile(m))
delete(c)
delete(m)

%% 【21】 按列读回并核对整表
T = five96();
p = [tempname '.csv'];
writetable(T,p,'Encoding','UTF-8')
o = detectImportOptions(p,'Encoding','UTF-8');
o = setvartype(o,[1 3 4],'string');
o = setvartype(o,[2 5 6],'double');
U = readtable(p,o);
fprintf('%s %s %s %g\n',U.tag(2),U.A_mA(2), ...
    U.B_mA(2),U.est_mA(2))
names = T.Properties.VariableNames;
head = isequal(names,U.Properties.VariableNames);
disp([head isequal(T.tag,U.tag) isequaln(T,U)])
delete(p)

%% 【22】 从 MAT 文件重新计算
[T,rule] = five96();
p = [tempname '.mat'];
save(p,'T','rule')
S = load(p,'T','rule');
U = S.T;
a = str2double(U.A_mA);
[z,f] = fillmissing(a,S.rule.method, ...
    'SamplePoints',U.ms,'EndValues',S.rule.ends);
e = NaN(size(a));
e(f) = z(f);
disp(e(f))
disp([isequaln(T,U) isequal(double(f),U.used) ...
    isequaln(e,U.est_mA) isequal(rule,S.rule)])
delete(p)

%% 【23】 把估计冒充实测
T = five96();
W = T;
W.A_mA(2) = "6";
p = [tempname '.csv'];
writetable(W,p)
o = detectImportOptions(p);
o = setvartype(o,[1 3 4],'string');
U = readtable(p,o);
disp([isequal(U.tag,T.tag) ...
    isequal(U.A_mA,T.A_mA) ...
    isequaln(U.est_mA,T.est_mA) ...
    isequal(U.used,T.used)])
delete(p)

%% 【24】 写几位小数才够
ref = 2.3456;
tol = 0.0005;
for d = 2:3
    s = sprintf('%.*f',d,ref);
    v = str2double(s);
    err = abs(v-ref);
    ok = isfinite(v) && err <= tol;
    fprintf('%s %.4f %d\n',s,err,ok)
end
ref = 0.0625;
s = sprintf('%.3f',ref);
v = str2double(s);
err = abs(v-ref);
fprintf('%s %.4f %d\n',s,err,err <= tol)
fprintf('%.17g\n%.17g\n',err,tol)

%% 【25】 宽度与精度
x = 3.5;
fprintf('*%6.2f*\n',x)
fprintf('*%3.2f*\n',12.5)
fprintf('%.3f\n',x)

%% 【26】 错配的时间与读数
ms = [0;2];
a = [6;9];
f = '%d:%d\n';
fprintf(f,[ms a])
fprintf('---\n')
fprintf(f,[ms a].')

%% 【27】 温度记录的回读
tag = ["008";"009"];
raw_C = ["23.125";"0.0"];
T = table(tag,raw_C);
p = [tempname '.csv'];
writetable(T,p)
fprintf('%s',fileread(p))
o = detectImportOptions(p);
o = setvartype(o,[1 2],'string');
U = readtable(p,o);
y = str2double(U.raw_C);
ok = all(abs(y-[23.125;0]) <= 0.001);
disp([isequal(U.raw_C,raw_C) ...
    isequal(U.tag,tag) ok])
delete(p)
