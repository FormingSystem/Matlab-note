% 综合实验　比较一次增量与连续两次增量的首次达标时刻。
% SPDX-License-Identifier: Apache-2.0
% 先复验清单 A。甲的故障帧还在记录中，不能算为缺帧。
dataA = [0 5;1 -1;2 6];
tv = dataA(dataA(:,2)~=-1,1);
wrong_s = setdiff((0:2)',tv);
assert(isempty(setdiff((0:2)',dataA(:,1))) && wrong_s==1)
% 丙的三次比较分别采用原规则、只收紧后点、只收紧前点。
times = (0:2)';
im = 0.5*[5;5;6];
before = im(1:end-1);
after = im(2:end);
hits = [before>=2.5 & after>=2.5, before>=2.5 & after>2.5, before>2.5 & after>=2.5];
firstByRule = nan(1,3);
for col = 1:3
    pair = find(hits(:,col),1);
    if ~isempty(pair)
        firstByRule(col) = times(pair+1);
    end
end
assert(isequaln(firstByRule,[1 2 NaN]))
im = 0.5*[4;5;6];
pair = find(im(1:end-1)>=2.5 & im(2:end)>=2.5,1);
assert(times(pair+1)==2)
fprintf('wrong_s = %g, thresholds (s) = %s, [4 5 6] (s) = %g\n', ...
    wrong_s,mat2str(firstByRule),times(pair+1))

% 第二组规则只检查相邻增量。
raw = [0 1;1 -1;2 3;3 5;4 7];  % 第一列为秒，第二列为码
[one,t,i,hit] = firstRise(raw,1);
two = firstRise(raw,2);
assert(one==3 && two==4)
assert(isequal(hit,[false;true;true]))
fprintf('t (s) = %s, i (mA) = %s\n',mat2str(t.'),mat2str(i.'))
fprintf('dt (s) = %s, di (mA) = %s\n',mat2str(diff(t).'),mat2str(diff(i).'))
fprintf('hit = %s, first (s) = [%g %g]\n',mat2str(double(hit.')),one,two)

% 分别去掉故障记录、末点，再改变一个读数。
lost = raw([1 3 4 5],:);
short = raw(1:4,:);
changed = raw;
changed(4,2) = 4;
assert(firstRise(lost,2)==4)
assert(firstRise(short,1)==3 && isnan(firstRise(short,2)))
assert(firstRise(changed,1)==4 && isnan(firstRise(changed,2)))
fprintf('lost    (s) = [%g %g]\n',firstRise(lost,1),firstRise(lost,2))
fprintf('short   (s) = [%g %g]\n',firstRise(short,1),firstRise(short,2))
fprintf('changed (s) = [%g %g]\n',firstRise(changed,1),firstRise(changed,2))

% 先命中一次，再出现故障，然后才重新累积。只有一个有效点也不报警。
reset = [0 1;1 3;2 -1;3 5;4 7];
assert(firstRise(reset,1)==1 && isnan(firstRise(reset,2)))
assert(isnan(firstRise([0 -1;1 3],1)) && isnan(firstRise([0 -1],1)))
fprintf('reset   (s) = [%g %g]\n',firstRise(reset,1),firstRise(reset,2))

% 章末题改变第 3 秒的码，保留全部计数，核对首次报警。
exercise = [(0:4)' [1;3;5;7;7]];
[firstEx,~,~,hitEx] = firstRise(exercise,2);
counts = zeros(size(hitEx));
runLength = 0;
for j = 1:numel(hitEx)
    if hitEx(j)
        runLength = runLength+1;
    else
        runLength = 0;
    end
    counts(j) = runLength;
end
assert(firstEx==2 && isequal(counts,[1;2;3;0]))
fprintf('exercise hit = %s, counts = %s, first (s) = %g\n', ...
    mat2str(double(hitEx)),mat2str(counts),firstEx)

% 即使最后再次命中，仍然保留第一次的时刻。
twice = [(0:3)' [1;3;3;5]];
[early,~,~,twiceHit] = firstRise(twice,1);
assert(early==1 && isequal(twiceHit,[true;false;true]))
saved = NaN;
overwritten = NaN;
runLength = 0;
for j = 1:numel(twiceHit)
    if twiceHit(j)
        runLength = runLength+1;
    else
        runLength = 0;
    end
    if runLength==1
        overwritten = twice(j+1,1);
        if isnan(saved)
            saved = twice(j+1,1);
        end
    end
end
assert(saved==early && overwritten==3)
fprintf('first = %g s, overwritten = %g s\n',saved,overwritten)

% 绘制工程时序图。灰色竖带强调故障秒，不在间断处连接。
F = figure('Name','相邻增量与连续次数','Color','w');
ax = axes(F);
hold(ax,'on')
ink = [0.11 0.18 0.25];
blue = [0.03 0.36 0.52];
orange = [0.74 0.26 0.04];
patch(ax,[0.75 1.25 1.25 0.75],[0 0 4.25 4.25],[0.93 0.94 0.96],'EdgeColor','none')
text(ax,1,2.7,'故障','FontSize',20,'HorizontalAlignment','center','Color',ink)
text(ax,1,2.32,'无读数','FontSize',18,'HorizontalAlignment','center','Color',ink)
for k = find(hit).'
    pair = k:k+1;
    plot(ax,t(pair),i(pair),'-','Color',blue,'LineWidth',3)
    text(ax,mean(t(pair))-0.08,mean(i(pair))+0.34,'+1 mA','Color',blue, ...
        'HorizontalAlignment','right','FontSize',19);
end
plot(ax,t,i,'o','MarkerFaceColor',blue,'Color',blue,'MarkerSize',13)
plot(ax,[one two],i(ismember(t,[one two])),'o','Color',orange,'LineWidth',2.5,'MarkerSize',24)
text(ax,one+0.12,i(t==one)-0.26,'第 1 次','Color',orange,'FontSize',20)
text(ax,two+0.12,i(t==two)-0.26,'第 2 次','Color',orange,'FontSize',20)
set(ax,'XLim',[-0.2 4.87],'YLim',[0 4.25],'XTick',0:4,'YTick',0:0.5:4, ...
    'FontSize',20,'GridAlpha',0.14,'Box','on','Position',[0.12 0.15 0.82 0.71])
grid(ax,'on')
xlabel(ax,'采样时刻（s）')
ylabel(ax,'有效电流（mA）')
title(ax,'从第 2 秒重新起算，连续两次增量达标需要三个点','FontSize',23)
hold(ax,'off')

function [first,t,i,hit] = firstRise(raw,need)
% 只处理本例按时序排列、码值为 -1 或 1 至 7 的输入。
assert(size(raw,2)==2 && all(ismember(raw(:,1),0:4)) && all(diff(raw(:,1))>0))
assert(all(ismember(raw(:,2),[-1 1:7])) && isscalar(need) && ismember(need,[1 2]))
ok = raw(:,2)~=-1;
t = raw(ok,1);
i = 0.5*raw(ok,2);
hit = (diff(t)==1) & (diff(i)>=1);
first = NaN;
streak = 0;
for j = 1:numel(hit)
    if hit(j)
        streak = streak+1;
    else
        streak = 0;
    end
    if streak==need
        first = t(j+1);
        break
    end
end
end
