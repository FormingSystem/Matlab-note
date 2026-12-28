% 第 7 章　分别检查原始文件、导入后的类型与缺失时刻。
% SPDX-License-Identifier: Apache-2.0
folder = fileparts(mfilename('fullpath'));
plan = (0:4)';
names = ["blank.csv" "lost.csv" "fault.csv"];
states = zeros(3,numel(plan));
for k = 1:numel(names)
    T = readtable(fullfile(folder,names(k)));
    assert(isequal(T.Properties.VariableNames,{'time_s','code'}))
    t = T.time_s;
    c = T.code;
    assert(isa(t,'double') && isa(c,'double'))
    assert(all(ismember(t,plan)) && all(diff(t)>0))
    absent = setdiff(plan,t);
    blank = t(isnan(c));
    fault = t(c==-1);
    good = isfinite(c) & c==fix(c) & c>=1 & c<=7;
    assert(all(good | isnan(c) | c==-1))
    assert(isequal([t(good) c(good)],[0 1;1 3;3 5;4 7]))
    fprintf('%s rows=%d type=%s blank=%s absent=%s fault=%s\n', ...
        names(k),height(T),class(c),showTimes(blank),showTimes(absent),showTimes(fault))
    % 每一行对应一份文件，每一列对应一个计划时刻。
    states(k,t(good)+1) = 1;
    states(k,blank+1) = 2;
    states(k,absent+1) = 3;
    states(k,fault+1) = 4;
end
assert(isequal(states,[1 1 2 1 1;1 1 3 1 1;1 1 4 1 1]))
% 写出前有一个点不在线上，文件往返仍能成功。
A = [0 1;1 3;2 5];
A(2,2) = 4;
trialFile = [tempname '.csv'];
writematrix(A,trialFile)
B = readmatrix(trialFile);
residue = B(:,2) - (2*B(:,1)+1);
assert(isequal(A,B) && isequal(residue,[0;1;0]))
fprintf('same = %d, residual = %s\n',isequal(A,B),mat2str(residue))
% 已知的故障报告只满足第二项，未知值两项都不满足。
c = [NaN;-1;2.5;7];
normal = isfinite(c) & (c==fix(c)) & (c>=1) & (c<=7);
known = normal | (c==-1);
assert(isequal([normal known],logical([0 0;0 1;0 0;1 1])))
fprintf('[normal known] = %s\n',mat2str(double([normal known])))
% 将第 3 秒改为有效的零读数。第 4 秒仍然缺帧。
ms = [0;1000;2000;3000;5000];
raw = [1;4;3;-1;7];
newT = table(ms/1000,raw,'VariableNames',{'time_s','code'});
newT.code(newT.time_s==3) = 1;
[fixed,nowBad,stillMissing] = clean_frames(newT);
assert(isequal(fixed.current_mA,[0;1.5;1;0;3]) && isempty(nowBad) && stillMissing==4)
fprintf('mA = %s, fault = %s, absent = %g\n', ...
    mat2str(fixed.current_mA),showTimes(nowBad),stillMissing)
first_s = 1;
report = sprintf('first = %.2f s',first_s);
assert(strcmp(report,'first = 1.00 s'))
disp(report)

% 以原始字段、整行和故障码区分三种空缺。文字使黑白打印也能读懂。
F = figure('Name','同一秒的三种记录','Color','w');
ax = axes(F);
labels = ["有效" "空字段" "缺帧" "故障码"];
colors = [0.03 0.41 0.42;0.64 0.29 0.02;0.32 0.35 0.43;0.66 0.15 0.23];
hold(ax,'on')
for r = 1:3
    for s = 1:numel(plan)
        state = states(r,s);
        color = colors(state,:);
        rectangle(ax,'Position',[s-1.425 r-0.34 0.85 0.68], ...
            'FaceColor',0.9+0.1*color,'EdgeColor',color,'LineWidth',2,'Curvature',0.09)
        text(ax,s-1,r,labels(state),'HorizontalAlignment','center','FontSize',21, ...
            'FontWeight','bold','Color',color);
    end
end
set(ax,'XLim',[-0.5 4.5],'YLim',[0.5 3.5],'YDir','reverse', ...
    'YTick',1:3,'YTickLabel',names,'XTick',plan,'FontSize',21, ...
    'TickLength',[0 0],'XColor',[0.13 0.19 0.25],'YColor',[0.13 0.19 0.25], ...
    'Position',[0.18 0.18 0.76 0.65])
xlabel(ax,'计划时刻（s）','FontSize',21)
title(ax,'同样剩下四个有效值，第 2 秒发生了什么？', ...
    'Units','normalized','Position',[0.5 1.08 0],'FontSize',24)
hold(ax,'off')

function out = showTimes(t)
% 空列不显示成一个时刻，便于区分没有事件与第 0 秒的事件。
if isempty(t)
    out = '[]';
else
    out = mat2str(t.');
end
end
