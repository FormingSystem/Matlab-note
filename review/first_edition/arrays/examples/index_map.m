function index_map
% 第 4 章　对照标定表中的二维下标、线性下标和按列取出的值。
% 基础 MATLAB。保留图窗，另将示意图写入本章的 assets 目录。
% SPDX-License-Identifier: Apache-2.0

A = [1 3; 2 6; 3 7];             % 第一列是码，第二列是电压（mV）。
values = A(:);
assert(isequal(values,[1;2;3;3;6;7]))
assert(A(5) == A(2,2) && A(5) == 6)

% 外层选列，内层从上往下数。逐项用 MATLAB 的两种下标及 A(:) 交叉检查。
row = zeros(size(values));
col = zeros(size(values));
k = 0;
for c = 1:size(A,2)
    for r = 1:size(A,1)
        k = k+1;
        row(k) = r;
        col(k) = c;
        assert(A(k) == A(r,c) && A(k) == values(k))
        fprintf('A(%d) = A(%d,%d) = %g\n',k,r,c,values(k))
    end
end
assert(k == numel(A) && isequal([row(5) col(5)],[2 2]))
fprintf('A(:) = %s\n',mat2str(values))

F = figure('Name','按列读取标定表','Color','w', ...
    'Units','normalized','Position',[0.04 0.08 0.92 0.84]);
% 用纸面坐标排版，原点在左上角。两列由列标题和位置号共同标明。
ax = axes(F,'Position',[0 0 1 1],'XLim',[0 1920],'YLim',[0 1080], ...
    'YDir','reverse','Visible','off');
hold(ax,'on')
ink = [0.11 0.18 0.26];
blue = [0.02 0.34 0.68];
orange = [0.72 0.25 0.04];
colors = [blue;orange];
fill = [0.93 0.96 1; 1 0.95 0.90];
label = @(x,y,s,sz,color) text(ax,x,y,s,'Color',color,'FontSize',sz, ...
    'Interpreter','none','HorizontalAlignment','center','VerticalAlignment','middle');
label(960,70,'按列读取 A 时，两个 3 哪一个在前？',27,ink);
label(280,181,'第 1 列　码',23,blue);
label(852,181,'第 2 列　电压（mV）',23,orange);
label(1300,181,'位置号',21,ink);
label(1510,181,'A(:)',23,ink);
label(1735,181,'原来的量',21,ink);

% 左侧保留矩阵的行列。右侧按 k 的顺序排列同一批元素，方括号只圈住值。
left = [60 632];
top = [310 540 770];
for k = 1:numel(A)
    r = row(k);
    c = col(k);
    x = left(c);
    y = top(r);
    color = colors(c,:);
    rectangle(ax,'Position',[x y-65 440 130],'FaceColor',fill(c,:),'EdgeColor','none')
    rectangle(ax,'Position',[x+21 y-38 76 76],'Curvature',[1 1], ...
        'FaceColor',color,'EdgeColor','none')
    label(x+59,y,sprintf('%d',k),23,[1 1 1]);
    label(x+265,y,sprintf('A(%d,%d) = %g',r,c,A(r,c)),24,ink);

    z = 265+110*(k-1);
    label(1300,z,sprintf('%d',k),23,color);
    label(1510,z,sprintf('%g',values(k)),26,ink);
    if c == 1
        meaning = sprintf('码 %g',values(k));
    else
        meaning = sprintf('%g mV',values(k));
    end
    label(1735,z,meaning,22,color);
    if k == 5
        rectangle(ax,'Position',[x y-65 440 130],'EdgeColor',color,'LineWidth',2.4)
        rectangle(ax,'Position',[1200 z-46 660 92],'EdgeColor',color,'LineWidth',2.4)
    end
end
plot(ax,[1463 1437 1437 1463],[222 222 858 858],'Color',ink,'LineWidth',1.8)
plot(ax,[1557 1583 1583 1557],[222 222 858 858],'Color',ink,'LineWidth',1.8)

% 第 3 项读完后沿着中间的箭头回到第二列顶端。
for c = 1:2
    x = left(c)+59;
    for r = 1:2
        y = top(r+1)-90;
        plot(ax,[x x],[top(r)+75 y],'Color',colors(c,:),'LineWidth',2.5)
        plot(ax,x,y,'v','MarkerSize',14,'Color',colors(c,:),'MarkerFaceColor',colors(c,:))
    end
end
plot(ax,[510 566 566 605],[770 770 310 310],'Color',ink,'LineWidth',2.4)
plot(ax,605,310,'>','MarkerSize',14,'Color',ink,'MarkerFaceColor',ink)
text(ax,566,540,'换列','HorizontalAlignment','center','FontSize',20, ...
    'BackgroundColor','w','Color',ink)

label(565,968,'A(5) = A(2,2) = 6',25,orange);
label(1485,968,'第 3 项是码 3，第 4 项是 3 mV。',21,ink);
hold(ax,'off')

out = fullfile(fileparts(mfilename('fullpath')),'..','assets','index_map.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width == 1920 && info.Height == 1080)
end
