function [first_s,out,F] = alarm_handoff(middleCode)
% 比较三份采样记录的首次报警时刻，每次在新目录中保存数据和图形。
% middleCode 为丙在第 1 秒的有效码（整数 1 至 7），省略时取 5。
% first_s 依次给出甲、乙、丙的首次报警时刻（秒），NaN 表示未报警。
% SPDX-License-Identifier: Apache-2.0
if nargin == 0
    middleCode = 5;
end
validateattributes(middleCode,{'numeric'},{'scalar','real','integer','>=',1,'<=',7})
out = tempname;
mkdir(out)
time_s = (0:2)';
code = [5;-1;6];
raw = table(time_s,code);
fixed = raw;
fixed.code(2) = middleCode;
csv = fullfile(out,'raw.csv');
book = fullfile(out,'missing.xlsx');
changed = fullfile(out,'changed.csv');
writetable(raw,csv)
writetable(raw([1 3],:),book,'Sheet','Raw')
writetable(fixed,changed)
a = readtable(csv);
b = readtable(book,'Sheet','Raw');
c = readtable(changed);
assert(isequal(raw,a) && isequal(raw([1 3],:),b) && isequal(fixed,c))

F = figure('Name','三份日志的报警判定','Color','w');
tiles = tiledlayout(F,1,3,'TileSpacing','compact');
% 三幅图共用纵轴范围，为门限附近和边缘的数据点留出空白。
middle_mA = 0.5*fixed.code(2);
limits = [min(2,middle_mA-0.5) max(3.5,middle_mA+0.5)];
first_s = [check_one(a,tiles,'甲  故障帧',limits), ...
           check_one(b,tiles,'乙  缺帧',limits), ...
           check_one(c,tiles,'丙  有效帧',limits)];
F.PaperUnits = 'inches';
F.PaperPosition = [0 0 16 9];
F.PaperSize = [16 9];
png = fullfile(out,'alarms.png');
print(F,png,'-dpng','-r120')
info = imfinfo(png);
assert(isequal([info.Width info.Height],[1920 1080]))
disp(out)
end

function first = check_one(T,tiles,name,limits)
% 三个输入由上面的函数构造，只处理 0、1、2 秒，按时序排列。
t = T.time_s;
c = T.code;
assert(all(ismember(t,0:2)) && all(diff(t)>0))
bad = t(c==-1);
missing = setdiff((0:2)',t);
ok = c~=-1;
tv = t(ok);
im = 0.5*c(ok);
first = NaN;
for k = 2:numel(tv)
    if tv(k)-tv(k-1)==1 && im(k-1)>=2.5 && im(k)>=2.5
        first = tv(k);
        break
    end
end
fprintf('%s  故障秒 %s  缺失秒 %s\n',name,show_times(bad),show_times(missing))
ax = nexttile(tiles);
plot(ax,tv,im,'o','MarkerSize',12,'MarkerFaceColor',[0 0.43 0.43], ...
    'MarkerEdgeColor','w')
hold(ax,'on')
yline(ax,2.5,'--','Color',[0.42 0.48 0.52],'LineWidth',1.5);
if isnan(first)
    verdict = '未报警';
else
    plot(ax,first,im(tv==first),'o','MarkerSize',22, ...
        'Color',[0.8 0.29 0.08],'LineWidth',3)
    verdict = sprintf('首报 %g s',first);
end
hold(ax,'off')
set(ax,'XLim',[-0.25 2.25],'XTick',0:2,'YLim',limits, ...
    'YTick',limits(1):0.5:limits(2),'FontSize',17)
xlabel(ax,'时刻 (s)')
ylabel(ax,'电流 (mA)')
title(ax,{name,verdict},'FontSize',19)
grid(ax,'on')
end

function result = show_times(times)
if isempty(times)
    result = '无';
else
    result = mat2str(times.');
end
end
