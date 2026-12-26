% 绪论例 1　等时间间隔的降温模型。温度为摄氏度，时间为分钟。
% SPDX-License-Identifier: Apache-2.0
time_min = [0 10 20 30];
observed_C = [80 50 35 29];  % 教学构造的四次读数
room_C = 20;

% 只用前两次读数确定每十分钟的温差比。后两次留作检验。
excess_C = observed_C(1) - room_C;
if excess_C == 0
    error('cooling:NoContrast','初温等于室温，无法从这两次读数估计温差比。')
end
ratio = (observed_C(2) - room_C) / excess_C;
steps = time_min / 10;
predicted_C = room_C + excess_C * ratio.^steps;
error_C = observed_C - predicted_C;

% 每一行是同一次观测及其对应的预测，四列的含义见变量名。
results = table(time_min.',observed_C.',predicted_C.',error_C.', ...
    'VariableNames',{'time_min','observed_C','predicted_C','error_C'});
disp(results)

% 曲线只画相隔十分钟的模型值，虚线用于比较相邻点。
F = figure('Name','温度随时间的变化','Color','w');
ax = axes(F);
model = plot(ax,time_min,predicted_C,'o--','Color',[0 0.4 0.46], ...
    'LineWidth',2.8,'MarkerSize',15,'MarkerFaceColor','w');
hold(ax,'on')
seen = plot(ax,time_min,observed_C,'o','MarkerSize',8, ...
    'MarkerFaceColor',[0.81 0.29 0.08],'MarkerEdgeColor',[0.81 0.29 0.08]);
ambient = yline(ax,room_C,':','Color',[0.30 0.36 0.40],'LineWidth',2);
hold(ax,'off')
set(ax,'FontSize',18,'XTick',time_min,'XLim',[-2 37], ...
    'YLim',[14 90],'YTick',20:10:80,'Box','off')
xlabel(ax,'时间（分钟）')
ylabel(ax,'温度（°C）')
title(ax,'每隔十分钟，物体与环境的温差还剩多少？','FontSize',21)
legend(ax,[seen model ambient],{'模拟读数','模型预测','环境温度'}, ...
    'Location','northeast','FontSize',17,'Box','off')
grid(ax,'on')
ax.GridAlpha = 0.10;
% 从本次数据生成标注，改变读数后，表、点和标签一起更新。
for k = 1:numel(time_min)
    if observed_C(k) == predicted_C(k)
        text(ax,time_min(k)+0.6,observed_C(k)+3, ...
            sprintf('%g °C',observed_C(k)),'FontSize',18)
    else
        gap = sign(error_C(k))*3;
        text(ax,time_min(k)+0.9,observed_C(k)+gap, ...
            sprintf('%g °C',observed_C(k)),'Color',seen.MarkerFaceColor,'FontSize',18)
        text(ax,time_min(k)+0.9,predicted_C(k)-gap, ...
            sprintf('%g °C',predicted_C(k)),'Color',model.Color,'FontSize',18)
    end
end
text(ax,1,room_C+3.5,sprintf('室温 %g °C',room_C), ...
    'Color',[0.30 0.36 0.40],'FontSize',16)
