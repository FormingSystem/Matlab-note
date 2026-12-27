function reduction_map
% 第 4 章　对照同一张贡献表的两种求和方向。
% 运行后保留图窗，并导出本章的 assets/reduction_map.png。
% SPDX-License-Identifier: Apache-2.0

% 清单 4.8 的读数和权重。每行一帧，甲、乙两路的单位都是 mV。
U = [1 0;2 1];
w = [0.25;0.75];
parts = U .* w.';
byChannel = sum(parts,1);
byFrame = sum(parts,2);
assert(isequal(parts,[0.25 0;0.50 0.75]))
assert(isequal(byChannel,[0.75 0.75]))
assert(isequal(byFrame,[0.25;1.25],U*w))
disp('parts (mV)')
disp(parts)
disp('sum(parts,1)')
disp(byChannel)
disp('sum(parts,2)')
disp(byFrame)

F = figure('Name','沿哪一维求和','Color','w', ...
    'Units','normalized','Position',[0.04 0.08 0.92 0.84]);
ax = axes(F,'Position',[0 0 1 1],'XLim',[0 1920],'YLim',[0 1080], ...
    'YDir','reverse','Visible','off');
hold(ax,'on')
ink = [0.08 0.16 0.26];
slate = [0.26 0.34 0.44];
rule = [0.76 0.81 0.86];
blue = [0.02 0.29 0.56];
ochre = [0.64 0.22 0.02];
white = [1 1 1];

drawText(76,78,'同一张贡献表，沿哪一维求和？',31,ink,'left')
drawText(1840,80,'每行一帧，每列一路　单位 mV',22,slate,'right')
plot(ax,[80 1840],[146 146],'Color',rule,'LineWidth',1.6)
plot(ax,[960 960],[191 928],'Color',rule,'LineWidth',1.4)
drawText(80,224,'sum(parts,1)',30,blue,'left')
drawText(876,224,'每路一个和',24,ink,'right')
drawText(1040,224,'sum(parts,2)',30,ochre,'left')
drawText(1840,224,'每帧一个和',24,ink,'right')

% 左图固定列号，在同一列中相加。两个和仍按甲、乙排列。
channel = {'甲路','乙路'};
leftX = [420 730];
leftY = [408 588];
for j = 1:2
    x = leftX(j);
    drawText(x,315,channel{j},22,slate)
    block(x,498,272,292,[0.92 0.96 1])
    for i = 1:2
        drawText(x,leftY(i),sprintf('%.2f',parts(i,j)),30,ink)
    end
    drawText(x,498,'+',28,blue)
    arrow(x,650,x,706,blue)
    block(x,771,272,112,blue)
    drawText(x,771,sprintf('%.2f',byChannel(j)),31,white)
end

% 右图固定行号，在同一行中相加。两个和仍按帧的先后排列。
rightX = [1280 1500];
rightY = [476 694];
for j = 1:2
    drawText(rightX(j),344,channel{j},22,slate)
end
drawText(1759,344,'合成值',22,slate)
for i = 1:2
    y = rightY(i);
    frame = sprintf('第 %d 帧',i);
    drawText(177,leftY(i),frame,22,slate)
    drawText(1080,y,frame,22,slate)
    block(1390,y,402,174,[1 0.95 0.88])
    for j = 1:2
        drawText(rightX(j),y,sprintf('%.2f',parts(i,j)),30,ink)
    end
    drawText(1390,y,'+',28,ochre)
    arrow(1596,y,1659,y,ochre)
    block(1759,y,182,174,ochre)
    drawText(1759,y,sprintf('%.2f',byFrame(i)),31,white)
end

drawText(480,907,'行号变化，两行合成一行，结果为 1×2',22,blue)
drawText(1440,907,'列号变化，两列合成一列，结果为 2×1',22,ochre)
plot(ax,[80 1840],[966 966],'Color',rule,'LineWidth',1.6)
drawText(80,1019,sprintf('甲路两帧相加　%.2f + %.2f = %.2f mV', ...
    parts(1,1),parts(2,1),byChannel(1)),22,ink,'left')
drawText(1040,1019,sprintf('第 2 帧两路相加　%.2f + %.2f = %.2f mV', ...
    parts(2,1),parts(2,2),byFrame(2)),22,ink,'left')
hold(ax,'off')

out = fullfile(fileparts(mfilename('fullpath')),'..','assets','reduction_map.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width==1920 && info.Height==1080)

    function block(cx,cy,width,height,color)
        rectangle(ax,'Position',[cx-width/2 cy-height/2 width height], ...
            'FaceColor',color,'EdgeColor','none')
    end

    function drawText(cx,cy,value,sz,color,alignment)
        if nargin<6
            alignment = 'center';
        end
        text(ax,cx,cy,value,'Color',color,'FontName','Microsoft YaHei', ...
            'FontSize',sz,'Interpreter','none','HorizontalAlignment',alignment, ...
            'VerticalAlignment','middle')
    end

    function arrow(x0,y0,x1,y1,color)
        tip = [x1 y1];
        direction = tip - [x0 y0];
        direction = direction / norm(direction);
        normal = [-direction(2) direction(1)];
        base = tip - 24*direction;
        plot(ax,[x0 base(1)],[y0 base(2)],'Color',color,'LineWidth',3.6)
        triangle = [tip;base+14*normal;base-14*normal];
        patch(ax,triangle(:,1),triangle(:,2),color,'EdgeColor','none')
    end
end
