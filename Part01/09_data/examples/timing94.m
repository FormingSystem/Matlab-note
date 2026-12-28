%% 【01】 五个时刻与四段间隔
ms = [0;2;3;6;8];
t = milliseconds(ms);
gap = diff(t);
disp(class(t))
disp(milliseconds(gap).')
disp(milliseconds(t(3)-t(2)))

%% 【02】 交换输入类型
a = milliseconds(2);
b = seconds(2);
c = duration(0,0,0,2);
disp([milliseconds(a) milliseconds(b)])
disp(seconds(a))
disp(class(seconds(a)))
disp(a == c)

%% 【03】 从触发时刻跨过午夜
start = datetime(2026,4,1,23,59,59);
t = start + milliseconds([998;1000;1003]);
t.Format = 'dd HH:mm:ss.SSS';
disp(t)
disp(milliseconds(t(3)-t(1)))
disp(milliseconds(diff(t)).')

%% 【04】 一个月和三十天
d = datetime([2023;2024],2,1);
span = calendarDuration(0,1,0);
u = d + calmonths(1);
v = d + days(30);
disp(class(span))
disp(all(u == d + span))
disp([days(u-d) days(v-d)])

%% 【05】 解析与显示各用一种格式
s = ["03/04/2026 09:05:00.001"
     "03/04/2026 09:05:00.006"];
f = 'dd/MM/yyyy HH:mm:ss.SSS';
t = datetime(s,'InputFormat',f);
t.Format = 'yyyy-MM-dd HH:mm:ss';
disp(t)
t.Format = 'HH:mm:ss.SSS';
disp(t)
disp([t(1)==t(2) milliseconds(t(2)-t(1))])

%% 【06】 同一瞬间的两个钟面
a = datetime(2026,4,1,20,0,0);
a.Format = 'MM-dd HH:mm';
a.TimeZone = 'UTC';
b = a;
b.TimeZone = 'Asia/Shanghai';
disp(a)
disp(b)
disp(a == b)
disp(hours(b-a))

%% 【07】 同一钟面按两个来源解释
d = datetime(2026,4,1,20,0,0);
a = d;
b = d;
a.TimeZone = 'UTC';
b.TimeZone = 'Asia/Shanghai';
disp(isempty(d.TimeZone))
disp(a == b)
disp(hours(a-b))

%% 【08】 空时刻参加比较
t = [datetime(2026,4,1);NaT];
disp(isnat(t).')
disp(t(2) == t(2))
disp(t(2) > t(1))
disp(ismissing(t(2)-t(1)))

%% 【09】 行时间占几列
t = milliseconds([0;2;3]);
V = [8;5;9];
TT = timetable(t,V);
disp(size(TT))
disp(TT.Properties.DimensionNames{1})
disp(milliseconds(TT.Properties.RowTimes(2)))
disp(TT.V(2))

%% 【10】 从表指定行时间
id = ["A";"B";"C"];
tick = milliseconds([0;2;3]);
T = table(id,tick);
TT = table2timetable(T,'RowTimes','tick');
disp([width(T) width(TT)])
disp(TT.Properties.DimensionNames{1})
disp(TT.id(2))
disp(milliseconds(TT.tick(2)))

%% 【11】 下标、行时间和三种取法
t = milliseconds([0;2;3]);
V = [8;5;9];
TT = timetable(t,V);
S = TT(2,"V");
x = TT{2,"V"};
y = TT.V;
disp(class(S))
disp(class(x))
disp([x y(2) height(S) numel(y)])
disp(TT{milliseconds(3),"V"})

%% 【12】 右边界归谁
t = milliseconds([0;1;1;3;5]);
row = (1:5).';
TT = timetable(t,row);
a = milliseconds(1);
b = milliseconds(3);
L = timerange(a,b);
C = timerange(a,b,'closed');
disp(TT{L,"row"}.')
disp(TT{C,"row"}.')

%% 【13】 原序中的倒退与重时
ms = [4;0;4;6];
step = diff(ms);
disp(step.')
disp(find(step < 0).')
disp(any(step == 0))
disp(numel(unique(ms)) == numel(ms))

%% 【14】 按行时间排序再回查
t = milliseconds([4;0;4;6]);
row = (1:4).';
V = [41;7;42;8];
TT = timetable(t,row,V);
[S,k] = sortrows(TT);
u = milliseconds(S.t);
disp([u S.row S.V])
disp([isequal(k,S.row) isequal(S.V,TT.V(k))])

%% 【15】 保留无效时刻的行号
ms = [4;NaN;0;4;Inf];
ok = isfinite(ms);
row = find(ok);
[v,j] = sort(ms(ok));
k = row(j);
pair = find(diff(v) == 0);
disp(find(~ok).')
disp(k.')
disp([k(pair) k(pair+1)])
disp(any(diff(ms(ok)) < 0))

%% 【16】 同一编号出现两次
tag = ["B";"A";"B"];
ms = [0;2;4];
disp(all(diff(ms) > 0))
disp(numel(unique(tag)) == numel(tag))
disp(find(tag == "B").')

%% 【17】 由计划找实收原行
plan = ["A";"B";"C"];
tag = ["B";"A";"X"];
[hit,k] = ismember(plan,tag);
extra = ~ismember(tag,plan);
disp([hit k])
disp(find(extra).')
disp(k(hit).')

%% 【18】 重号只撤回有歧义的配对
plan = ["A";"B";"C"];
due = [0;5;10];
tag = ["B";"A";"B";"X"];
ms = [4;1;6;10];
[hit,k] = ismember(plan,tag);
same = tag == plan.';
count = sum(same,1).';
use = hit & (count == 1);
j = find(use);
r = k(use);
disp([count k])
disp([j r ms(r)-due(j)])

%% 【19】 配对后再查时间是否有效
plan = ["A";"B";"C"];
due = [0;5;10];
tag = ["B";"C";"A"];
ms = [NaN;12;0];
[hit,k] = ismember(plan,tag);
one = sum(tag == plan.',1).' == 1;
j = find(hit & one);
r = k(j);
good = isfinite(ms(r));
disp(r(~good).')
j = j(good);
r = r(good);
e = ms(r)-due(j);
disp([j r e abs(e)<=1])

%% 【20】 五个编号是否都能对上
plan = ["0041";"0042";"0043";"0044";"0045"];
tag = ["0041";"0042";"0043";"0044";"0045"];
ms = [0;2;3;6;8];
[hit,k] = ismember(plan,tag);
n = sum(tag == plan.',1).';
extra = ~ismember(tag,plan);
cover = all(n == 1) && ~any(extra);
ordered = all(isfinite(ms)) && all(diff(ms)>0);
disp([hit k n])
disp([cover ordered])

%% 【21】 提前一毫秒是否合格
plan = ["0041";"0042";"0043";"0044";"0045"];
due = (0:2:8).';
tag = ["0041";"0042";"0043";"0044";"0045"];
ms = [0;2;3;6;8];
[hit,k] = ismember(plan,tag);
n = sum(tag == plan.',1).';
assert(all(hit & (n==1)) && numel(tag)==5)
assert(all(isfinite(ms)))
e = ms(k)-due;
disp([k due ms(k) e])
disp([all(abs(e)<=1) all(abs(e)<=0)])

%% 【22】 等间隔也可能少了首帧或尾帧
plan = ["A";"B";"C";"D"];
due = (0:2:6).';
a = ["B";"C";"D"];
b = ["A";"B";"C"];
ma = [2;4;6];
mb = [0;2;4];
disp([diff(ma) diff(mb)])
da = due(~ismember(plan,a));
db = due(~ismember(plan,b));
disp([da db])
disp(all(diff(zeros(0,1)) > 0))

%% 【23】 相邻时间窗
t = seconds([0;1;2;2;3;4]);
row = (1:6).';
TT = timetable(t,row);
a = seconds(0);
b = seconds(2);
c = seconds(4);
disp(TT{timerange(a,b),"row"}.')
disp(TT{timerange(b,c),"row"}.')
disp(TT{timerange(a,b,'closed'),"row"}.')
disp(TT{timerange(b,c,'closed'),"row"}.')

%% 【24】 先排序再检查
ms = [0;6;3];
V = [2;9;5];
[v,k] = sort(ms);
disp(all(diff(v)>0))
disp(all(diff(ms)>0))
disp([v k V(k)])

%% 【25】 三次触发
plan = ["K1";"K2";"K3"];
due = [10;20;30];
tag = ["K2";"K1";"K3"];
ms = [19;10;32];
[hit,k] = ismember(plan,tag);
n = sum(tag == plan.',1).';
cover = all(hit & (n==1)) && numel(tag)==3;
assert(cover && all(isfinite(ms)))
e = ms(k)-due;
inside = abs(e) <= 1;
disp([k e inside])
disp([all(diff(ms)>0) cover all(inside)])
disp(tag(k(~inside)))
