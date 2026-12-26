% 基础 MATLAB R2026b，两个 5×1 的 double 列按原始帧次序配对。
% SPDX-License-Identifier: Apache-2.0
t = [0; 1; 2; 3; 5];    % 采样时刻，单位为秒
c = [1; 3; -1; 5; 7];   % 原始码，−1 为故障标记
D = [t c];

% 每帧做一次判断。整行取出，时刻和原始码一起保留。
ok = (c ~= -1)
valid = D(ok,:)
fault = D(~ok,:)

% 原始帧画空心圆，有效帧叠加号，故障帧叠叉号。点间不连线。
figure
plot(t,c,'ko','MarkerSize',12)
hold on
plot(valid(:,1),valid(:,2),'b+','MarkerSize',8,'LineWidth',1.5)
plot(fault(:,1),fault(:,2),'rx','MarkerSize',8,'LineWidth',1.5)
hold off
% 给这批数据的首尾标记留出空白，换数据时同步检查显示范围。
xlim([-0.5 5.5])
ylim([-2 8])
xlabel('采样时刻 (s)')
ylabel('原始码')
legend('原始帧','有效帧','故障帧','Location','northwest')
grid on
set(gca,'FontSize',13)    % 选学，放大当前坐标轴的字号
