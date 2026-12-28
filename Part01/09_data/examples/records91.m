%% 【01】 按编号找回第 42 帧
d = struct();
d.tag = ["0041" "0042" "0043" "0044" "0045"];
d.ms = [0 2 3 6 8];
d.A = [2 NaN 8 5 9];
d.B = [5 7 0 NaN 4];
k = find(d.tag == "0042");
disp(size(d))
disp([k d.ms(k) d.A(k) d.B(k)])

%% 【02】 编号的类型与尺寸
a = '0042'; b = "0042"; c = 0042;
disp(class(a))
disp(class(b))
disp(class(c))
disp([size(a) size(b)])
disp(c)

%% 【03】 先数命中条数
tag = ["0042" "0043" "0042"];
for key = ["0041" "0043" "0042"]
    k = find(tag == key);
    disp(numel(k))
    if numel(k) == 1
        disp(tag(k))
    end
end

%% 【04】 每个元素保存一帧
r = struct('tag',{'0041','0042','0043'});
r(1).A = 2; r(2).A = NaN; r(3).A = 8;
r(1) = [];
k = find(strcmp({r.tag},'0042'));
disp([numel(k) k isnan(r(k).A)])
r(1) = [];
disp(r(k).tag)
k = find(strcmp({r.tag},'0042'));
if isscalar(k)
    r(k).A = 0;
end
disp([numel(k) r(1).A])

%% 【05】 查清文件里有哪些变量
f = [tempname '.mat'];
x = [2 NaN 8]; unit = "mA";
save(f,'x')
w = whos('-file',f);
disp(w.name)
disp(w.class)
disp(w.size)
disp(unit)
delete(f)

%% 【06】 字段不在文件顶层
f = [tempname '.mat'];
d = struct('tag',"0042",'A',NaN);
n = 1;
save(f,'d','n')
w = whos('-file',f);
disp([numel(w) any(strcmp({w.name},'d'))])
disp(any(strcmp({w.name},'tag')))
disp(any(strcmp({w.name},'n')))
delete(f)

%% 【07】 有输出的选择读取
f = [tempname '.mat'];
x = 8; y = 7;
save(f,'x','y')
x = 0;
S = load(f,'x');
disp([x S.x isfield(S,'y')])
S.x = 6;
T = load(f);
disp([x S.x T.x T.y])
delete(f)

%% 【08】 直接读到当前工作区
f = [tempname '.mat'];
x = 8; y = 7;
save(f,'x','y')
x = 0; y = 1;
load(f,'x')
disp([x y])
load(f)
disp([x y])
delete(f)

%% 【09】 旧值不能证明读到了新数据
f = [tempname '.mat'];
x = 8; y = 7;
save(f,'x')
S = load(f);
disp([y isfield(S,'y')])
if isfield(S,'y')
    y = S.y;
else
    disp("no y")
end
delete(f)

%% 【10】 再保存一次
f = [tempname '.mat'];
x = 8; y = 7;
save(f,'x','y')
x = 6;
save(f,'x')
S = load(f);
disp([S.x isfield(S,'y') y])
delete(f)

%% 【11】 追加与同名替换
f = [tempname '.mat'];
x = [2 8]; y = 7;
save(f,'x','y')
x = 6; z = 4;
save(f,'x','z','-append')
S = load(f);
disp([numel(S.x) S.x S.y S.z])
delete(f)

%% 【12】 同名结构体换掉了哪些字段
f = [tempname '.mat'];
d = struct('A',8,'B',7); n = 1;
save(f,'d','n')
d = struct('A',6);
save(f,'d','-append')
S = load(f);
disp([S.d.A isfield(S.d,'B') S.n])
delete(f)

%% 【13】 整体保存与拆开一层
f = [tempname '.mat'];
d = struct('tag',"0042");
d.ch.A = 8;
save(f,'d')
S = load(f);
save(f,'-struct','d')
T = load(f);
disp([S.d.ch.A T.ch.A])
disp([isfield(T,'d') isfield(T,'A')])
delete(f)

%% 【14】 只提升指定字段
f = [tempname '.mat'];
d = struct('tag',"0042",'A',8);
A = 2; n = 1;
save(f,'A','n')
save(f,'-struct','d','A','-append')
S = load(f);
disp([A d.A S.A S.n isfield(S,'tag')])
delete(f)

%% 【15】 例 9.1 复核一次采样
f = [tempname '.mat'];
d = struct();
d.tag = ["0041" "0042" "0043" "0044" "0045"];
d.ms = [0 2 3 6 8];
d.A = [2 NaN 8 5 9]; d.B = [5 7 0 NaN 4];
save(f,'d')
S = load(f,'d');
assert(isstring(S.d.tag) && isequaln(S.d,d))
k = find(S.d.tag == "0042");
assert(isscalar(k))
disp(S.d.tag(k))
disp([S.d.ms(k) S.d.A(k) S.d.B(k)])
disp(S.d.B(S.d.tag == "0043"))
delete(f)

%% 【16】 两次保存都能通过回读检查
f = [tempname '.mat'];
d = struct('tag',{'0042','0043'});
d(1).A = NaN; d(2).A = 8;
for pass = 1:2
    save(f,'d')
    S = load(f);
    assert(isequaln(S.d,d))
    k = find(strcmp({S.d.tag},'0042'));
    disp(numel(k))
    d(1) = [];
end
delete(f)

%% 【17】 只核对修改项
f = [tempname '.mat'];
a = 4; b = 5;
save(f,'a','b')
a = 9;
save(f,'a')
S = load(f);
disp([S.a isfield(S,'b')])
delete(f)

%% 【18】 改错后检查保留项
f = [tempname '.mat'];
a = 4; b = 5;
save(f,'a','b')
a = 9;
save(f,'a','-append')
S = load(f);
disp([S.a S.b])
delete(f)

%% 【19】 换一组通道记录
f = [tempname '.mat'];
r = struct('tag',{'0098','0100','0101'});
r(1).V = 3; r(2).V = 0; r(3).V = NaN;
save(f,'r')
S = load(f);
k = find(strcmp({S.r.tag},'0100'));
assert(isscalar(k))
assert(ischar(S.r(k).tag))
assert(isequal(size(S.r(k).tag),[1 4]))
assert(isa(S.r(k).V,'double') && S.r(k).V == 0)
disp(S.r(k).tag)
disp([k S.r(k).V])
disp(nnz(strcmp({S.r.tag},'0099')))
delete(f)
