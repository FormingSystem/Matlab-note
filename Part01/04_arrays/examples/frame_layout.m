function frame_layout
% 第 4 章　追踪一帧的两个数在重排前后的位置。
% 基础 MATLAB。保留图窗，将配图写入本章的 assets 目录。
% SPDX-License-Identifier: Apache-2.0

% 已解码的完整记录。每帧先送时刻（秒），再送码值。
raw = [0 1 1 3 2 -1 3 5 5 7];
pairs = reshape(raw,2,[]);
D = pairs.';
wrong = reshape(raw,[],2);

% 同步重排原位置号。用它区分数值碰巧相同的项。
pos = 1:numel(raw);
pairPos = reshape(pos,2,[]);
rowPos = pairPos.';
wrongPos = reshape(pos,[],2);
assert(isequal(raw(pairPos),pairs) && isequal(raw(rowPos),D))
assert(isequal(raw(wrongPos),wrong) && isequal(reshape(D.',1,[]),raw))
frame = 3;
k = 2*frame-1;
assert(isequal(D(frame,:),raw(k:k+1)) && isequal(D(frame,:),[2 -1]))
assert(isequal(pairPos(:,frame),[k;k+1]) && isequal(rowPos(frame,:),[k k+1]))
assert(wrongPos(5,1)==k && wrongPos(1,2)==k+1 && isequal(wrong(1,:),[0 -1]))
fprintf('raw(%d:%d) = %s\n',k,k+1,mat2str(raw(k:k+1)))
fprintf('pairs(:,%d) = %s\n',frame,mat2str(pairs(:,frame)))
fprintf('D(%d,:) = %s\n',frame,mat2str(D(frame,:)))
fprintf('wrong(5,1) = %d, wrong(1,2) = %d\n',wrong(5,1),wrong(1,2))

% 圆圈始终标出原位置号，方格右边才是原值。
F = figure('Name','把交错的时刻和码配成一帧','Color','w', ...
    'Units','normalized','Position',[0.04 0.08 0.92 0.84]);
ax = axes(F,'Position',[0 0 1 1],'XLim',[0 1920],'YLim',[0 1080], ...
    'YDir','reverse','Visible','off');
hold(ax,'on')
ink = [0.11 0.18 0.26];
blue = [0.02 0.34 0.68];
orange = [0.72 0.25 0.04];
slate = [0.29 0.37 0.46];
rule = [0.77 0.82 0.88];
label(530,64,sprintf('第 %d 帧的时刻和码，去了哪里？',frame),28,ink)
label(1465,64,'圆圈内是原位置号，右边是值',21,slate)
label(87,178,'raw',25,ink)
for i = pos
    x = 234+162*(i-1)+18*floor((i-1)/2);
    cellValue(x,178,154,90,i)
end
plot(ax,[52 1868],[258 258],'Color',rule,'LineWidth',1.5)
plot(ax,[1378 1378],[290 1025],'Color',rule,'LineWidth',1.5)

% 左图按列填，每列的两个数来自同一帧。
label(435,317,'先按两行填，每列一帧',23,ink)
label(435,387,'pairs = reshape(raw,2,[])',22,blue)
label(71,553,'秒',21,slate)
label(71,732,'码',21,slate)
for c = 1:size(pairs,2)
    x = 193+140*(c-1);
    label(x,462,sprintf('帧 %d',c),19,slate)
    cellValue(x,553,132,100,pairPos(1,c))
    cellValue(x,732,132,100,pairPos(2,c))
    plot(ax,[x x],[614 661],'Color',slate,'LineWidth',2)
    plot(ax,x,661,'v','MarkerSize',10,'Color',slate,'MarkerFaceColor',slate)
end
label(435,871,sprintf('原第 %d、%d 项同在第 %d 列',k,k+1,frame),21,ink)
label(435,978,sprintf('pairs(:,%d) = %s',frame,mat2str(pairs(:,frame))),22,blue)

% 对照两张尺寸相同的表。两种底色追踪的是同一对原位置。
label(889,600,'转置',19,blue)
plot(ax,[844 933],[642 642],'Color',blue,'LineWidth',3)
plot(ax,933,642,'>','MarkerSize',15,'Color',blue,'MarkerFaceColor',blue)
label(1144,317,'再转成每行一帧',23,ink)
label(1144,387,'D = pairs.''',23,blue)
label(1634,317,'直接指定两列',23,ink)
label(1634,387,'wrong = reshape(raw,[],2)',21,orange)
for c = 1:size(D,2)
    x = 1050+186*(c-1);
    heading = {'秒','码'};
    label(x,457,heading{c},20,slate)
    label(x+490,457,sprintf('第 %d 列',c),20,slate)
    for r = 1:size(D,1)
        y = 531+84*(r-1);
        cellValue(x,y,176,76,rowPos(r,c))
        cellValue(x+490,y,176,76,wrongPos(r,c))
    end
end
label(1144,978,sprintf('第 %d 行是 %s',frame,mat2str(D(frame,:))),21,ink)
label(1634,978,sprintf('码 %d 错配给了 %d 秒',wrong(1,2),wrong(1,1)),21,orange)
hold(ax,'off')

out = fullfile(fileparts(mfilename('fullpath')),'..','assets','frame_layout.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width==1920 && info.Height==1080)

    function label(x,y,s,sz,color)
        text(ax,x,y,s,'Color',color,'FontSize',sz,'Interpreter','none', ...
            'HorizontalAlignment','center','VerticalAlignment','middle')
    end

    function cellValue(x,y,w,h,idx)
        background = [0.94 0.96 0.98];
        edge = 'none';
        badge = slate;
        if idx==k
            background = [0.88 0.94 1];
            edge = blue;
            badge = blue;
        elseif idx==k+1
            background = [1 0.93 0.84];
            edge = orange;
            badge = orange;
        end
        rectangle(ax,'Position',[x-w/2 y-h/2 w h],'FaceColor',background, ...
            'EdgeColor',edge,'LineWidth',1.8)
        rectangle(ax,'Position',[x-w/2+9 y-26 52 52],'Curvature',[1 1], ...
            'FaceColor',badge,'EdgeColor','none')
        label(x-w/2+35,y,sprintf('%d',idx),17,[1 1 1])
        label(x+30,y,sprintf('%d',raw(idx)),23,ink)
    end
end
