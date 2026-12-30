%% 【01】 Z16　两次读数与一次回推
t = -20:0.1:55;
T = 23+24*exp(log(0.5)*t/20);
fig = figure;
ax = axes(fig);
plot(ax,t,T,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
plot(ax,[t(1) t(end)],[23 23],'k--','LineWidth',2)
plot(ax,[0 20],[47 35],'ko','MarkerFaceColor','k','MarkerSize',10)
plot(ax,-20,71,'kd','MarkerFaceColor','#FFBE33','MarkerSize',13)
style301(ax,'13:40 前后的外壳温度（横轴为分钟）','t','T (°C)', ...
    [-24 60],[-5 86],-20:10:50,[10 23 35 47 60 71 80])
legend(ax,{'温度模型','环境温度','记录','关机时刻'},'Location','northeast','FontSize',18)
fprintf('Z16   first = %.1f C   last = %.2f C\n',T(1),T(end))

%% 【02】 Z20　三种连续复利系数
t = 0:0.01:2;
r = [0.04;0.06;0.08];
A = 3000*exp(r*t);
fig = figure;
ax = axes(fig);
plot(ax,t,A(1,:),'-','Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,t,A(2,:),'--','Color','#BC450F','LineWidth',3)
plot(ax,t,A(3,:),':','Color','#00674D','LineWidth',4)
style301(ax,'本息（元）与时间（年）','t','A', ...
    [-0.2 2.25],[-200 3900],0:0.5:2,[1000 2000 3000 3500])
ax.Position = [0.071 0.11 0.36 0.72];
leg = legend(ax,{'4%','6%','8%'},'Location','southeast','FontSize',18);
leg.Position(2) = ax.Position(2)+0.19;
ax = axes(fig);
I = A-3000;
plot(ax,t,I(1,:),'-','Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,t,I(2,:),'--','Color','#BC450F','LineWidth',3)
plot(ax,t,I(3,:),':','Color','#00674D','LineWidth',4)
style301(ax,'利息（元）与时间（年）','t','I', ...
    [-0.2 2.25],[-30 610],0:0.5:2,100:100:500)
ax.Position = [0.571 0.11 0.36 0.72];
leg = legend(ax,{'4%','6%','8%'},'Location','northwest','FontSize',18);
leg.Position(1) = ax.Position(1)+0.05;
fprintf('Z20   at two years = %.2f   %.2f   %.2f\n',A(:,end))
