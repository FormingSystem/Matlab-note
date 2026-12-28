% 第 3 章应用选读　显示限幅。位移和温度均为教学构造值。
format short
format compact

disp('【越界标志为何漏报】')
p = [-1 2 5];
show = @(x) min(max(x,-1),3);
y = show(p)
late = (y < -1) | (y > 3)
rawFlag = (p < -1) | (p > 3)
assert(isequal(y,[-1 2 3]) && ~any(late) && isequal(rawFlag,[false false true]))

disp('【用端点区分误报和越界】')
p = [-1 2 3];
y = show(p)
byEdge = (y <= -1) | (y >= 3)
rawFlag = (p < -1) | (p > 3)
assert(isequal(y,p) && isequal(byEdge,[true false true]) && ~any(rawFlag))

disp('【原码换算与独立判断】')
code = [0;2;6;8;12];
temp = 5.*code-10
alarm = temp > 35
size(temp)
assert(isequal(temp,[-10;0;20;30;50]) && isequal(alarm,logical([0;0;0;0;1])))

disp('【同一列温度在两档的显示】')
showTemp = @(x,L,H) min(max(x,L),H);
narrow = showTemp(temp,0,30)
wide = showTemp(temp,-20,60)
fromNarrow = showTemp(narrow,-20,60)
assert(isequal(wide,temp) && isequal(narrow,[0;0;20;30;30]) && isequal(fromNarrow,narrow))

disp('【显示改写和告警逐项比较】')
modified = narrow ~= temp
wrongAlarm = narrow > 35
alarm
assert(isequal(modified,logical([1;0;0;0;1])) && ~any(wrongAlarm) && isequal(alarm,logical([0;0;0;0;1])))

disp('【复验　把最后一个码值从 12 换成 9】')
code = [0;2;6;8;9];
temp = 5.*code-10;
narrow = showTemp(temp,0,30);
wide = showTemp(temp,-20,60);
alarm = temp > 35;
[temp narrow wide alarm]
assert(isequal(wide,[-10;0;20;30;35]) && ~any(alarm))
disp('DISPLAY_CHECKS_OK')
