function charge_curves
% 第 3 章 3.7　理想电容从 0 V 开始充电。只需基础 MATLAB。
% 在图窗中比较两条曲线，并把同一幅图保存到本章 assets 目录。

V = 3.3;                     % 阶跃后的电源电压，V
R = 1e3;                     % 串联电阻，Ω
C1 = 10e-6;                  % 电容量，F
C2 = 20e-6;
model = @(s,T) V.*(1-exp(-s./T));

% 横轴用毫秒，传给公式的两个时间量都用秒。
ms = 0:0.1:100;
t = ms.*1e-3;
v1 = model(t,R*C1);
v2 = model(t,R*C2);

% 同在 10 ms 读一次。第二只电容再等 10 ms，电压能赶上第一次读数吗？
a = model(10e-3,R*C1);
b = model(10e-3,R*C2);
c = model(20e-3,R*C2);
assert(abs(a-c) < 1e-12 && b < a)

F = figure('Name','电容充电','Color','w','Units','normalized', ...
    'Position',[0.05 0.1 0.9 0.8]);
ax = axes(F);
hold(ax,'on')
ink = [0.11 0.18 0.26];
teal = [0.00 0.39 0.45];
orange = [0.76 0.28 0.06];
guide = [0.34 0.40 0.48];
set(ax,'XAxisLocation','origin','YAxisLocation','origin','Box','off', ...
    'XLim',[0 105],'YLim',[0 3.82],'XTick',10:10:100,'YTick',0.5:0.5:3, ...
    'XColor',ink,'YColor',ink,'FontSize',20,'LineWidth',1.4, ...
    'TickLength',[0.006 0.006],'TickDir','out')

% 竖线按时刻找读数，横线把相等的电压连起来。
plot(ax,[0 100],[V V],'--','Color',guide,'LineWidth',1.6)
plot(ax,[10 10],[0 a],':','Color',guide,'LineWidth',2.0)
plot(ax,[20 20],[0 c],':','Color',guide,'LineWidth',2.0)
plot(ax,[10 32],[a a],':','Color',guide,'LineWidth',2.0)
plot(ax,[10 32],[b b],':','Color',guide,'LineWidth',2.0)
plot(ax,ms,v1,'Color',teal,'LineWidth',3.4)
plot(ax,ms,v2,'Color',orange,'LineWidth',3.4)
plot(ax,10,a,'o','Color',teal,'MarkerSize',12,'MarkerFaceColor','w','LineWidth',3)
plot(ax,[10 20],[b c],'o','Color',orange,'MarkerSize',12,'MarkerFaceColor','w','LineWidth',3)

text(ax,54,V+0.17,sprintf('电源电压  %g V',V),'Color',guide,'FontSize',20)
text(ax,11,2.95,sprintf('%g μF',C1*1e6),'Color',teal,'FontWeight','bold','FontSize',22)
text(ax,53,2.75,sprintf('%g μF',C2*1e6),'Color',orange,'FontWeight','bold','FontSize',22)
text(ax,33,a,sprintf('%.4f V',a),'Color',ink,'FontSize',22)
text(ax,33,b,sprintf('%.4f V',b),'Color',ink,'FontSize',22)

% 正向箭头与轴名都用数据坐标定位，原点只写一个零。
plot(ax,ax.XLim(2),0,'>','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
plot(ax,0,ax.YLim(2),'^','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
text(ax,-1,-0.14,'0','HorizontalAlignment','right','Color',ink,'FontSize',20)
text(ax,106.5,0,'t (ms)','Color',ink,'FontSize',22)
text(ax,2,ax.YLim(2),'v_C (V)','Color',ink,'FontSize',22)
title(ax,sprintf('串联电阻为 %g kΩ 时的电容充电曲线',R/1e3),'Units','normalized', ...
    'Position',[0.5 1.06 0],'Color',ink,'FontSize',25)
ax.Position = [0.075 0.11 0.825 0.75];
hold(ax,'off')

% 16 × 9 英寸，每英寸 120 像素。
out = fullfile(fileparts(mfilename('fullpath')),'..','assets','rc_curves.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width == 1920 && info.Height == 1080)
end
