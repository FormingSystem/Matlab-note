function [valid,out] = recover_log()
% 每次生成独立的临时输出目录。源 CSV 和串口日志均只读。
% SPDX-License-Identifier: Apache-2.0
folder = fileparts(mfilename('fullpath'));
T = readtable(fullfile(folder,'frames.csv'));
[valid,bad_s,missing_s] = clean_frames(T);
S = readmatrix(fullfile(folder,'serial.txt'),'Delimiter',';','NumHeaderLines',0);
assert(isequal(size(S),size(T)) && isequal([S(:,1)/1000 S(:,2)],T{:,:}), ...
    '串口记录和原表的时间或码值不一致')

% 创建新工作簿，再按工作表名称核对数据。
out = tempname;
mkdir(out)
book = fullfile(out,'records.xlsx');
writetable(T,book,'Sheet','Raw')
fromExcel = readtable(book,'Sheet','Raw');
assert(isequal(fromExcel,T),'重读 Excel 与原表不符')

% 用表头承载单位，另存故障时刻和缺帧时刻。
csv = fullfile(out,'valid.csv');
writetable(valid,csv)
back = readtable(csv);
assert(isequal(back,valid),'重读后的表头、行序或数据不符')
issues = table([bad_s;missing_s], ...
    [repmat("invalid",numel(bad_s),1);repmat("missing",numel(missing_s),1)], ...
    'VariableNames',{'time_s','reason'});
writetable(issues,fullfile(out,'issues.csv'))
fprintf('原表 %d 行，有效 %d 行，无效 %d 行，缺帧 %d 个。\n', ...
    height(T),height(valid),numel(bad_s),numel(missing_s))
fprintf('重读一致。输出目录 %s\n',out)
end
