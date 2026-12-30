%% 【01】同一脚本，两个工作区
n = 5;
read_pairs
fprintf('outside: %d %d\n',n,y)
a = pair_trial(9);
fprintf('return: %d\n',a)
fprintf('outside: %d %d\n',n,y)
n = 7;
fprintf('before: %d %d\n',n,y)
read_pairs
fprintf('after: %d %d\n',n,y)

%% 【02】多文件程序只运行入口
root = fullfile(pwd,'slot_project');
entry = fullfile(root,'start_slots.m');
dirs = genpath(fullfile(root,'src'));
disp(isempty(which('slot_total')))
old = addpath(dirs);
pick = which('slot_total');
disp(pick(numel(root)+2:end))
try
    run(entry)
catch err
    path(old); rethrow(err)
end
path(old)
fprintf('n = %d, y = %d\n',n,y)
disp(isempty(which('slot_total')))

%% 【03】私有函数可以从哪里调用
src = fullfile(pwd,'slot_project','src');
old = addpath(fullfile(src,'metrics'));
disp(isempty(which('slots_from_rows')))
disp(slot_total(5))
fprintf('%d ',slot_total(0:5))
fprintf('\n%g\n',slot_total(1.5))
try
    slots_from_rows(5,2)
catch err
    disp(err.identifier)
end
path(old)

%% 【04】一个函数入口调用整个组件
before = path;
for n = [0 5 1.5 6 3]
    try
        z = count_records13(n);
        fprintf('%g -> %d\n',n,z)
    catch err
        fprintf('%g -> %s\n',n,err.identifier)
    end
end
disp(strcmp(before,path))

%% 【05】入口找到了，里面的函数找不到
root = fullfile(pwd,'slot_project');
src = fullfile(root,'src');
entry = fullfile(root,'start_slots.m');
n = 4; y = 8;
old = addpath(src);
disp(isempty(which('slot_total')))
try
    run(entry)
catch err
    disp(err.identifier)
end
path(old)
fprintf('n = %d, y = %d\n',n,y)

%% 【06】按指定次序运行两个脚本
format compact
root = fullfile(pwd,'batches');
hits = dir(fullfile(root,'**','count_slots.m'));
hits = hits(~[hits.isdir]); assert(~isempty(hits))
files = fullfile({hits.folder},{hits.name});
order = {'two','three'};
plan = fullfile(root,order,'count_slots.m');
assert(all(ismember(plan,files)))
totals = [];
for k = 1:numel(plan)
    clear y
    run(plan{k})
    totals(k) = y;
end
fprintf('two=%d three=%d\n',totals(1:2))
