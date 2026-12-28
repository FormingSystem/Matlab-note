function pair_grid
% 第 4 章　把三笔观测与三笔预测的全部差值排成一张表。
% 只用基础 MATLAB。运行后保留图窗，并导出本章的 assets/pair_grid.png。
% SPDX-License-Identifier: Apache-2.0

% 两组电压均以 mV 表示，记录顺序相同。
observed = [3;6;7];
y = [3 5 7];
grid = observed - y;
paired = observed - y.';
row = 2;
col = 3;
assert(isequal(grid,[0 -2 -4;3 1 -1;4 2 0]))
assert(isequal(diag(grid),paired,[0;1;0]))
assert(grid(row,col)==observed(row)-y(col))
disp('observed - y')
disp(grid)
disp("observed - y.'")
disp(paired)

F = figure('Name','观测和预测的配对','Color','w', ...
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
drawText(76,81,'九个差值中，哪三个是逐笔残差？',31,ink,'left')
drawText(1838,81,'observed - y',27,blue,'right')
plot(ax,[80 1840],[150 150],'Color',rule,'LineWidth',1.6)

% 列号随预测值向右走，行号随观测值向下走。
x = 488 + (0:numel(y)-1)*282;
z = 448 + (0:numel(observed)-1)*194;
drawText(196,251,'差值',22,slate)
drawText(196,308,'单位 mV',21,slate)
for j = 1:numel(y)
    drawText(x(j),251,sprintf('第 %d 笔预测',j),21,slate)
    drawText(x(j),308,sprintf('%d mV',y(j)),24,ink)
end
for i = 1:numel(observed)
    drawText(196,z(i)-28,sprintf('第 %d 笔观测',i),21,slate)
    drawText(196,z(i)+29,sprintf('%d mV',observed(i)),24,ink)
    for j = 1:numel(y)
        % 同一笔用深底白字，指定的跨笔比较用浅底和实线框。
        bg = [0.94 0.96 0.98];
        fg = ink;
        edge = 'none';
        if i==j
            bg = blue;
            fg = white;
        elseif i==row && j==col
            bg = [1 0.94 0.83];
            fg = ochre;
            edge = ochre;
        end
        rectangle(ax,'Position',[x(j)-135 z(i)-91 270 182], ...
            'FaceColor',bg,'EdgeColor',edge,'LineWidth',2.4)
        drawText(x(j),z(i),strrep(num2str(grid(i,j)),'-','−'),36,fg)
    end
end

% 数值和式子都取自表中对应的记录，框线和底色可辅助辨认。
plot(ax,[1254 1254],[207 930],'Color',rule,'LineWidth',1.4)
drawText(1327,249,'同一笔的差值',26,blue,'left')
drawText(1327,329,'主对角线上的三个数',21,slate,'left')
drawText(1327,410,"observed - y.'",25,ink,'left')
drawText(1327,485,[mat2str(paired) '  mV'],26,blue,'left')
plot(ax,[1327 1840],[554 554],'Color',rule,'LineWidth',1.4)
drawText(1327,631,'不同笔的差值',26,ochre,'left')
drawText(1327,711,sprintf('第 %d 行，第 %d 列',row,col),21,slate,'left')
drawText(1327,792,sprintf('observed(%d) - y(%d)',row,col),23,ink,'left')
calc = sprintf('%d − %d = %d mV',observed(row),y(col),grid(row,col));
drawText(1327,867,strrep(calc,'-','−'),26,ochre,'left')
plot(ax,[80 1840],[963 963],'Color',rule,'LineWidth',1.6)
drawText(76,1018,'两组数据按同一顺序记录时，行号与列号相等才表示同一笔。',22,ink,'left')
hold(ax,'off')

out = fullfile(fileparts(mfilename('fullpath')),'..','assets','pair_grid.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width==1920 && info.Height==1080)

    function drawText(cx,cy,value,sz,color,alignment)
        if nargin<6
            alignment = 'center';
        end
        text(ax,cx,cy,value,'Color',color,'FontName','Microsoft YaHei', ...
            'FontSize',sz,'Interpreter','none','HorizontalAlignment',alignment, ...
            'VerticalAlignment','middle')
    end
end
