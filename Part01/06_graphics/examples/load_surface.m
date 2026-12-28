% 电压取 V，电阻取 kΩ，电阻消耗的功率取 mW。
% SPDX-License-Identifier: Apache-2.0
R = 1:0.05:4;
U = 0:0.05:4;
[RR,UU] = meshgrid(R,U);
P = UU.^2 ./ RR;
F = figure('Name','电阻功率随电阻和电压的变化','Color','w');
L = tiledlayout(F,1,2,'Padding','compact','TileSpacing','compact');
ax3 = nexttile(L);
surf(ax3,RR,UU,P,'EdgeColor','none');
view(ax3,36,28)
grid(ax3,'on')
xlabel(ax3,'电阻 (kΩ)')
ylabel(ax3,'电压 (V)')
zlabel(ax3,'功率 (mW)')
title(ax3,'固定电压，增大电阻')
clim(ax3,[0 16])
hold(ax3,'on')
% 红点与曲面重合，按添加顺序绘制，避免标记的一半被曲面挡住。
ax3.SortMethod = 'childorder';
plot3(ax3,2,3,4.5,'wo','MarkerSize',12,'MarkerFaceColor',[0.82 0.20 0.05])
hold(ax3,'off')

ax2 = nexttile(L);
contourf(ax2,RR,UU,P,[0 1 2 3 4.5 6 8 12 16],'ShowText','on','LabelSpacing',500)
clim(ax2,[0 16])
hold(ax2,'on')
plot(ax2,2,3,'wo','MarkerSize',12,'MarkerFaceColor',[0.82 0.20 0.05])
text(ax2,2.12,2.97,'4.5 mW','Color','w','FontSize',16,'FontWeight','bold')
hold(ax2,'off')
xlabel(ax2,'电阻 (kΩ)')
ylabel(ax2,'电压 (V)')
title(ax2,'沿等高线找相同功率')
cb = colorbar(ax2);
cb.FontSize = 16;
cb.Label.String = '功率 (mW)';
set([ax3 ax2],'FontSize',18)
set(ax3,'XLim',[1 4],'YLim',[0 4],'ZLim',[0 16])
