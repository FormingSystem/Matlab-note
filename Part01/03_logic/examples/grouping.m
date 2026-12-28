%% 【01】去掉比较两侧的括号
v = [2 3];
marked = (v >= 0) & (v < 3)
plain = v >= 0 & v < 3

%% 【02】非的操作数
a = ~1 + 1
b = ~(1 + 1)
typeA = class(a)
typeB = class(b)

%% 【03】否定范围与同级比较
x = [79 80];
wrong = ~x >= 80
below = ~(x >= 80)
left = 2 == 1 < 1
right = 2 == (1 < 1)

%% 【04】先分组，再看右项
plain = false && true | true
grouped = (false && true) | true
v = [];
skipped = false && true | (v(1) > 0)

%% 【05】哪种请求需要许可
manual = true; timed = false; permit = false;
oneMode = manual || timed && permit
bothModes = (manual || timed) && permit

%% 【06】区间的四种端点
x = [-1 0 1 2 3 4];
closed = (x >= 0) & (x <= 3)
openEnds = (x > 0) & (x < 3)
leftClosed = (x >= 0) & (x < 3)
rightClosed = (x > 0) & (x <= 3)

%% 【07】例 3.7　为什么 256 会通过
x = 256;
first = 0 <= x
chained = 0 <= x <= 255
inside = (0 <= x) && (x <= 255)

%% 【08】例 3.7　检查原值是否为整数
towardZero = fix([-2.5 2.5])
x = [-1 0 2.5 255 256 NaN];
inRange = (x >= 0) & (x <= 255)
whole = x == fix(x)
valid = inRange & whole

%% 【09】例 3.7　未通过和已知越界
x = [-1 0 2.5 255 256 NaN];
inRange = (x >= 0) & (x <= 255);
notInRange = ~inRange
outside = (x < 0) | (x > 255)
missing = isnan(x)
rejected = ~(inRange & (x == fix(x)))
