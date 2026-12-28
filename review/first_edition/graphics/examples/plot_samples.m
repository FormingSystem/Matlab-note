% 五帧记录与电流估计。数据为教学构造，秒和毫安是本例约定。
% SPDX-License-Identifier: Apache-2.0
t = [0;1;2;3;5];
c = [1;3;-1;5;7];
ok = c ~= -1;
tv = t(ok);
im = 0.5*(c(ok)-1);
step_s = (0:5)';
est = interp1(tv,im,step_s,'linear');

% 上图保留故障帧。下图只在有效时刻叠加实心点。
F = figure('Name','实收码与电流估计','Color','w');
L = tiledlayout(F,2,1,'TileSpacing','compact');
top = nexttile(L);
plot(top,t,c,'ko','MarkerSize',11)
hold(top,'on')
plot(top,t(~ok),c(~ok),'rx','MarkerSize',10,'LineWidth',2)
hold(top,'off')
ylabel(top,'原始码')
title(top,'五帧原始记录')
grid(top,'on')
legend(top,'收到的帧','故障码','Location','northwest')

bottom = nexttile(L);
lineEst = plot(bottom,step_s,est,'--','Color',[0.84 0.34 0.08],'LineWidth',2);
hold(bottom,'on')
samples = scatter(bottom,tv,im,90,[0.02 0.39 0.46],'filled');
hold(bottom,'off')
xlabel(bottom,'采样时刻 (s)')
ylabel(bottom,'电流 (mA)')
ylim(bottom,[-0.2 3.2])
legend(bottom,[lineEst samples],{'线性估计','有效码换算'},'Location','northwest')
grid(bottom,'on')
set([top bottom],'XLim',[-0.25 5.25],'XTick',0:5,'FontSize',18)
linkaxes([top bottom],'x')
