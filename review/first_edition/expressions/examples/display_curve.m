function display_curve
% 第 3 章应用选读　比较电子尺的原始位移和显示值。只需基础 MATLAB。
% 两个坐标都以 mm 为单位。图窗保留，另存一份到本章的 assets 目录。

displayPos = @(u) min(max(u,-2),4);
u = [-5 -2 4 7];                % 图中两端和限幅的两个转折点
y = displayPos(u);
test = [-3 -2 0 4 6];           % 书中的五个测试值
shown = displayPos(test);
assert(isequal(shown,[-2 -2 0 4 4]))

F = figure('Name','电子尺的显示限幅','Color','w', ...
    'Units','normalized','Position',[0.05 0.1 0.9 0.8]);
ax = axes(F);
hold(ax,'on')
ink = [0.11 0.18 0.26];
blue = [0.02 0.34 0.68];
gray = [0.39 0.43 0.49];
guide = [0.38 0.53 0.67];
set(ax,'XAxisLocation','origin','YAxisLocation','origin','Box','off', ...
    'XLim',[-5.35 7.55],'YLim',[-5.4 7.65], ...
    'XTick',[-5:-1 1:7],'YTick',[-5:-1 1:7], ...
    'XColor',ink,'YColor',ink,'FontSize',20,'LineWidth',1.4, ...
    'TickLength',[0.006 0.006],'TickDir','both')

% 灰色虚线只画超出显示范围的两段。蓝色点线用于读数，负半轴留空避开刻度数字。
raw = plot(ax,u(1:2),u(1:2),'--','Color',gray,'LineWidth',2.2);
plot(ax,u(3:4),u(3:4),'--','Color',gray,'LineWidth',2.2)
pair = [1 2 4 5];
for k = pair
    start = 0;
    if shown(k) < 0
        start = -0.94;
    end
    plot(ax,[test(k) test(k)],[start shown(k)],':','Color',guide,'LineWidth',1.8)
end
plot(ax,[-2 -0.58],[-2 -2],':','Color',guide,'LineWidth',1.8)
plot(ax,[0 4],[4 4],':','Color',guide,'LineWidth',1.8)

% 两个转折点也在显示曲线上，用实心圆标出两组读数，原点留给轴线。
curve = plot(ax,u,y,'Color',blue,'LineWidth',3.6);
plot(ax,test(pair),shown(pair),'o','Color',blue,'MarkerFaceColor',blue,'MarkerSize',13)
text(ax,-5,-1.18,'下限  −2 mm','Color',blue,'FontSize',21)
text(ax,5.35,4.85,'上限  4 mm','Color',blue,'FontSize',21)
text(ax,1.38,2.64,'y = u','Color',blue,'FontSize',22)

% 两轴共用一个零，正方向的箭头和轴名都按数据坐标定位。
plot(ax,ax.XLim(2),0,'>','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
plot(ax,0,ax.YLim(2),'^','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
text(ax,0.14,-0.5,'0','Color',ink,'FontSize',20)
text(ax,7.76,0,'原始位移 u (mm)','Color',ink,'FontSize',21)
text(ax,0.22,ax.YLim(2),'显示值 y (mm)','Color',ink,'FontSize',21)
legend(ax,[curve raw],{'限幅后的显示值','未限幅时的延长线'}, ...
    'Location','northwest','Box','off','FontSize',21,'TextColor',ink)
ax.Position = [0.05 0.065 0.772 0.78];
center = (0.5-ax.Position(1))/ax.Position(3);
title(ax,'电子尺的原始位移和显示值','Units','normalized', ...
    'Position',[center 1.065 0],'Color',ink,'FontSize',25)
hold(ax,'off')

% 16 × 9 英寸，每英寸 120 像素。
out = fullfile(fileparts(mfilename('fullpath')),'..','assets','display_curve.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width == 1920 && info.Height == 1080)
end
