% 第 1 章 1.1–1.2　按实拍中的顺序重放已执行的语句。
% SPDX-License-Identifier: Apache-2.0
% 请在练习会话运行。disp 打印输入提示，assert 检查数值。
% 按方向键选取命令、观察面板的步骤见正文，脚本只复算结果。
disp('【1.1　找回温差公式，保留新的外壳读数】')
disp('>> temp = 80')
temp = 80
disp('>> room = 20')
room = 20
disp('>> delta = temp - room')
delta = temp - room
assert(delta == 60)
disp('>> temp = 50')
temp = 50
assert(temp == 50 && room == 20 && delta == 60)
disp('>> delta = temp - room')
delta = temp - room
assert(temp == 50 && room == 20 && delta == 30)

disp('【1.1　两次执行相同的加法】')
disp('>> 1 + 2')
1 + 2
assert(ans == 3)
disp('>> ans + 1')
ans + 1
assert(ans == 4)
disp('>> ans + 1')
ans + 1
assert(ans == 5)
disp('【1.1　临时结果和固定起点】')
disp('>> base = ans;')
base = ans;
disp('>> 10 + 10')
10 + 10
assert(ans == 20 && base == 5)
disp('>> ans + 1')
ans + 1
assert(ans == 21 && base == 5)
disp('>> base + 1')
base + 1
assert(ans == 6 && base == 5)
disp('>> base + 1')
base + 1
assert(ans == 6 && base == 5)

disp('【1.2　分行输入，清屏后先查询再复算】')
disp('>> n = 4;')
n = 4;
disp('>> y = 2*n')
y = 2*n
disp('>> n = 5;')
n = 5;
disp('>> clc')
% 单独捕获清屏命令的输出，保留前面的实验记录。
evalc('clc');
assert(n == 5 && y == 8)
disp('>> y')
y
disp('>> y = 2*n')
y = 2*n
assert(y == 10)

disp('【1.2　先移除结果，再移除输入】')
disp('>> clear y')
clear y
assert(n == 5 && ~exist('y','var'))
disp('>> y')
try
    y
    error('desktop:MissingError','查询应当失败')
catch E
    assert(strcmp(E.identifier,'MATLAB:UndefinedFunction'))
    disp(E.message)
end
disp('>> y = 2*n')
y = 2*n
assert(y == 10)
disp('>> clear n')
clear n
disp('>> y')
y
assert(y == 10 && ~exist('n','var'))
disp('>> y = 2*n')
try
    y = 2*n
    error('desktop:MissingError','计算应当失败')
catch E
    assert(strcmp(E.identifier,'MATLAB:UndefinedFunction'))
    disp(E.message)
end
disp('>> y')
y
assert(y == 10)

disp('【1.2　同一行中的两条语句一同重做】')
disp('>> n = 4; y = 2*n')
n = 4; y = 2*n
disp('>> n = 5;')
n = 5;
assert(n == 5 && y == 8)
disp('>> n = 4; y = 2*n')
n = 4; y = 2*n
assert(n == 4 && y == 8)
