function [valid,out] = logic_columns
% 复算电子尺的五个码值。用 [valid,out] = logic_columns 查看有效标志和新图路径。
% SPDX-License-Identifier: Apache-2.0
x = [-1 0 2.5 255 256];
inRange = (x >= 0) & (x <= 255);
whole = x == fix(x);
valid = inRange & whole;
assert(islogical(valid) && isequal(valid,logical([0 1 0 1 0])))
assert(inRange(3) && ~whole(3) && ~inRange(5) && whole(5))

% 每个码值和对应的三个判断占一列，第二列与第三列对照阅读。
ink = [0.09 0.19 0.29];
grey = [0.32 0.42 0.50];
teal = [0.00 0.37 0.40];
rust = [0.69 0.21 0.05];
F = figure('Visible','off','Color','w','Units','pixels','Position',[50 50 1280 720]);
finish = onCleanup(@() close(F));
ax = axes(F,'Position',[0 0 1 1],'XLim',[0 1920],'YLim',[0 1080],'Visible','off');
hold(ax,'on')
style = {'FontName','Microsoft YaHei','Interpreter','none','HorizontalAlignment','center'};
text(ax,960,988,'为什么 0 是有效码值，2.5 却无效？',style{:}, ...
    'Color',ink,'FontWeight','bold','FontSize',32)
text(ax,960,889,'沿同一列向下读。第一行是输入值，下面三行用 1 表示真，用 0 表示假。', ...
    style{:},'Color',grey,'FontSize',23)

rowY = [735 580 425 270];
colX = 1080 + 170*(0:4);
for k = [2 3]
    tint = [0.87 0.96 0.95];
    if k == 3
        tint = [1.00 0.94 0.89];
    end
    rectangle(ax,'Position',[colX(k)-80 193 160 619],'FaceColor',tint,'EdgeColor','none')
end
for y = [812 657 348 193]
    plot(ax,[76 1844],[y y],'Color',grey,'LineWidth',1.4)
end
labels = {'输入值','在范围内','是整数','有效'};
code = {'x','inRange = (x >= 0) & (x <= 255)','whole = x == fix(x)','valid = inRange & whole'};
values = {x,inRange,whole,valid};
for r = 1:4
    text(ax,86,rowY(r),labels{r},'FontName','Microsoft YaHei','Color',ink, ...
        'FontWeight','bold','FontSize',24)
    text(ax,300,rowY(r),code{r},'FontName','Consolas','Color',ink, ...
        'Interpreter','none','FontSize',22)
    for k = 1:numel(x)
        color = ink;
        if k == 2
            color = teal;
        elseif k == 3
            color = rust;
        end
        text(ax,colX(k),rowY(r),sprintf('%g',values{r}(k)),style{:}, ...
            'Color',color,'FontSize',27,'FontWeight','bold')
    end
end
text(ax,960,86,'0 同时满足两个条件。2.5 也在范围内，但它和去掉小数部分后的 2 不相等。', ...
    style{:},'Color',ink,'FontSize',23,'FontWeight','bold')

% 导出到临时文件，保留教材原图。函数退出时只关闭本次图窗。
out = [tempname '.png'];
F.PaperUnits = 'inches';
F.PaperPosition = [0 0 16 9];
F.PaperSize = [16 9];
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(isequal([info.Width info.Height],[1920 1080]))
end
