% 第 1 章　工作区里的值取决于哪些语句真正执行过。
% SPDX-License-Identifier: Apache-2.0
command_history
assert(base == 5 && n == 4 && y == 8)

disp('【1.3】用文件位置区分两个同名脚本')
n = 5; y = 2*n
assert(y == 10)
run(fullfile('two','count_slots.m'))
assert(n == 4 && y == 8)
run(fullfile('three','count_slots.m'))
assert(n == 4 && y == 12)
run(fullfile('two','count_slots.m'))
assert(n == 4 && y == 8)

disp('【1.4】从第一行重建输入，再比较两个节')
sample_log
assert(isequal(last,[5 7]))
double_count
assert(y==8)
n = 5; y = 2*n
assert(y==10)
double_count
assert(y==8)
clear n
try
    y = 2*n;
    error('desktop:MissingError','应当因为缺少输入而停下')
catch E
    disp(E.identifier)
    assert(strcmp(E.identifier,'MATLAB:UndefinedFunction') && y == 8)
end
disp('【1.5】变量和文字')
check_size
assert(isequal(byValue,[5 2]) && isequal(ans,[1 1]))
size('DD')
assert(isequal(ans,[1 2]))
disp('【编程练习】改变工作区与改变文件')
triple_count
assert(n == 4 && y == 12)
n = 6; y = 3*n
assert(y == 18)
triple_count
assert(n == 4 && y == 12)
sample_log
assert(isequal(last,[5 7]))
t(end) = 8; D = [t c]; last = D(end,:)
assert(isequal(last,[8 7]))
clear t c D last
sample_eight
assert(isequal(last,[8 7]) && isequal(size(D),[5 2]))

disp('【编程练习】两路读数与追加的记录')
inspect_frames
assert(isequal(dims,[3 3]) && count == 3 && fields == 3)
assert(isequal(tail,[3 8 4]))
% 在内存中只改原清单的输入。四行三列能查出原程序里行列写反的问题。
sourceText = fileread('inspect_frames.m');
extraRow = strrep(sourceText,'3 8 4];','3 8 4; 5 7 9];');
assert(~strcmp(extraRow,sourceText))
fprintf('%s',evalc(extraRow))
assert(isequal(dims,[4 3]) && count == 4 && fields == 3)
assert(isequal(tail,[5 7 9]))
disp('P01_LAB_OK')
