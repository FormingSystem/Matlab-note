% 基础 MATLAB R2026b。两个 4×1 double 列分别给出时刻（秒）和参考电流（安培）。
% SPDX-License-Identifier: Apache-2.0
tv = [0;1;3;5];
iRef = [0;1;2;3];

% 只用两侧的参考点在 2 秒处插值，红叉表示推算值。
tGap = 2;
rate = (iRef(3) - iRef(2)) / (tv(3) - tv(2));
iGap = iRef(2) + rate * (tGap - tv(2));
figure
area(tv,iRef,'FaceColor',[0.25 0.65 0.80],'FaceAlpha',0.35,'EdgeColor','none')
hold on
plot(tv,iRef,'-o','LineWidth',1.8,'MarkerSize',8)
plot(tGap,iGap,'rx','MarkerSize',13,'LineWidth',2)
hold off
xlim([-0.25 5.25])
ylim([-0.2 3.4])
xlabel('时间 (s)')
ylabel('参考电流 (A)')
legend('电荷估计对应的面积','参考点与连线','2 秒处的插值','Location','northwest')
grid on
