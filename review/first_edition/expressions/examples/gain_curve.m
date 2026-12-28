function gain_curve
% 第 3 章应用选读　电压比不变时，比较两组纯电阻的平均功率。
% 只需基础 MATLAB。保留图窗，另存一份到本章的 assets 目录。

V1 = 0.2;                       % 第 1 组的电压有效值，V
R1 = 100;                       % 第 1 组的电阻，Ω
V2 = 0.4;                       % 第 2 组的电压有效值，V
R2 = 100:800;                   % 第 2 组的电阻，Ω，始终为正
P1 = V1^2/R1;                   % 参考功率，W
voltage_dB = 20*log10(V2/V1);
powerAt = @(R) 10*log10((V2^2./R)./P1);
power_dB = powerAt(R2);

% 用四组已知功率比复核曲线上的读数。
test = [100 200 400 800];
shown = powerAt(test);
assert(all(abs(shown-10*log10([4 2 1 0.5])) < 1e-12))
assert(abs(shown(1)-voltage_dB) < 1e-12)

F = figure('Name','电压级差与功率级差','Color','w', ...
    'Units','normalized','Position',[0.05 0.1 0.9 0.8]);
ax = axes(F);
hold(ax,'on')
ink = [0.11 0.18 0.26];
blue = [0.02 0.34 0.68];
orange = [0.75 0.25 0.04];
guide = [0.46 0.53 0.62];
set(ax,'Box','off','XLim',[62 840],'YLim',[-4.5 7.55], ...
    'XTick',100:100:800,'YTick',-3:6,'TickDir','out', ...
    'XColor',ink,'YColor',ink,'FontSize',20,'LineWidth',1.4, ...
    'TickLength',[0.006 0.006])

% 横轴只展示所比较的电阻区间。灰色横线是 0 dB，竖点线引向四个电阻刻度。
plot(ax,[ax.XLim(1) 800],[0 0],'-','Color',guide,'LineWidth',1.5)
for k = 1:numel(test)
    plot(ax,[test(k) test(k)],[ax.YLim(1) shown(k)],':','Color',guide,'LineWidth',1.7)
end
plot(ax,[100 800],[voltage_dB voltage_dB],'Color',blue,'LineWidth',3.4)
plot(ax,R2,power_dB,'Color',orange,'LineWidth',3.4)
plot(ax,test,shown,'o','Color',orange,'MarkerFaceColor','w','MarkerSize',12,'LineWidth',3)

% 两条线共用第一个点。所有读数都取自图中的计算结果。
text(ax,100,6.65,sprintf('%+.4f dB',shown(1)),'Color',orange,'FontSize',21)
text(ax,800,6.65,sprintf('电压级差  %+.4f dB',voltage_dB), ...
    'Color',blue,'FontSize',21,'HorizontalAlignment','right')
text(ax,156,5.04,'功率级差','Color',orange,'FontSize',21)
text(ax,215,3.31,sprintf('%+.4f dB',shown(2)),'Color',orange,'FontSize',21)
text(ax,410,0.61,sprintf('%g dB（功率相等）',shown(3)),'Color',orange,'FontSize',21)
text(ax,783,-3.58,sprintf('%.4f dB',shown(4)), ...
    'Color',orange,'FontSize',21,'HorizontalAlignment','right')
text(ax,230,-1.58,sprintf('第一组   %g V，%g Ω',V1,R1),'Color',ink,'FontSize',20)
text(ax,230,-2.49,sprintf('第二组   %g V，R_2',V2),'Color',ink,'FontSize',20)

% 正向箭头和横排轴名置于各轴的末端。
plot(ax,ax.XLim(2),ax.YLim(1),'>','Color',ink,'MarkerFaceColor',ink, ...
    'MarkerSize',13,'Clipping','off')
plot(ax,ax.XLim(1),ax.YLim(2),'^','Color',ink,'MarkerFaceColor',ink, ...
    'MarkerSize',13,'Clipping','off')
text(ax,852,ax.YLim(1),'R_2 (Ω)','Color',ink,'FontSize',22)
text(ax,79,ax.YLim(2),'级差 (dB)','Color',ink,'FontSize',22)
ax.Position = [0.072 0.105 0.835 0.748];
title(ax,'电压有效值之比为 2 时，功率级差怎样随电阻变化？', ...
    'Units','normalized','Position',[0.5 1.063 0],'Color',ink,'FontSize',24)
hold(ax,'off')

% 16 × 9 英寸，每英寸 120 像素。
out = fullfile(fileparts(mfilename('fullpath')),'..','assets','gain_curve.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width == 1920 && info.Height == 1080)
end
